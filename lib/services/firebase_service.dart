import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking.dart';
import '../models/movie.dart';
import '../models/showtime.dart';

class FirebaseService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  String get uid {
    final user = auth.currentUser;
    if (user == null) throw Exception('Please log in first.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get bookings =>
      db.collection('bookings');

  CollectionReference<Map<String, dynamic>> get showtimes =>
      db.collection('showtimes');

  // Get reserved seats
  Stream<List<String>> getBookedSeats(String showtimeId) {
    return showtimes.doc(showtimeId).snapshots().map(
        (doc) => List<String>.from(doc.data()?['bookedSeats'] ?? []));
  }

  // Validate seats
  bool validSeats(List<String> seats, int rows, int columns) {
    final valid = {
      for (int r = 0; r < rows; r++)
        for (int c = 1; c <= columns; c++)
          '${String.fromCharCode(65 + r)}$c'
    };

    return seats.isNotEmpty &&
        seats.length <= 10 &&
        seats.toSet().length == seats.length &&
        seats.every(valid.contains);
  }

  // CREATE - Online only
  Future<Booking> createBooking(
      Movie movie, Showtime showtime, List<String> seats) async {
    final userId = uid;
    final ref = bookings.doc();
    final showRef = showtimes.doc(showtime.id);

    if (!showtime.isAvailable) {
      throw Exception('Booking is closed.');
    }

    if (!validSeats(seats, showtime.screen.rows, showtime.screen.columns)) {
      throw Exception('Invalid seat selection.');
    }

    final booking = Booking(
      id: ref.id,
      userId: userId,
      movieId: movie.id,
      movieTitle: movie.title,
      showtimeId: showtime.id,
      cinemaName: showtime.screen.name,
      showtime: showtime.startTime,
      seats: List<String>.from(seats),
      totalPrice: showtime.ticketPrice * seats.length,
    );

    await db.runTransaction((t) async {
      final doc = await t.get(showRef);
      final booked = List<String>.from(doc.data()?['bookedSeats'] ?? []);

      if (!showtime.isAvailable) {
        throw Exception('Booking is closed.');
      }

      if (doc.exists && doc.data()?['movieId'] != movie.id) {
        throw Exception('Screening schedule conflict.');
      }

      if (booking.seats.any(booked.contains)) {
        throw Exception('Selected seats are already booked.');
      }

      t.set(showRef, {
        'movieId': movie.id,
        'cinemaName': showtime.screen.name,
        'startTime': showtime.startTime.toIso8601String(),
        'rows': showtime.screen.rows,
        'columns': showtime.screen.columns,
        'bookedSeats': [...booked, ...booking.seats],
      }, SetOptions(merge: true));

      t.set(ref, booking.toMap());
    });

    return booking;
  }

  // Booking synchronization - Online and offline
  Stream<QuerySnapshot<Map<String, dynamic>>> getBookingSnapshots() {
    return bookings
        .where('userId', isEqualTo: uid)
        .snapshots(includeMetadataChanges: true);
  }

  // READ - Online and offline
  Stream<List<Booking>> getMyBookings() {
    if (auth.currentUser == null) return Stream.value([]);

    return getBookingSnapshots().map(
        (s) => s.docs.map((d) => Booking.fromMap(d.id, d.data())).toList()
          ..sort((a, b) => b.showtime.compareTo(a.showtime)));
  }

  // UPDATE - Online only
  Future<void> updateBooking(String id, List<String> seats) =>
      _modifyBooking(id, List<String>.from(seats));

  // CANCEL - Online only
  Future<void> cancelBooking(String id) => _modifyBooking(id, null);

  Future<void> _modifyBooking(String id, List<String>? seats) async {
    final userId = uid;
    final ref = bookings.doc(id);

    await db.runTransaction((t) async {
      final doc = await t.get(ref);

      if (!doc.exists) throw Exception('Booking not found.');

      final b = Booking.fromMap(doc.id, doc.data()!);

      if (b.userId != userId) throw Exception('Access denied.');
      if (b.status != 'Confirmed') {
        throw Exception('Booking is not active.');
      }

      final remaining = b.showtime.difference(DateTime.now());

      if (seats == null && remaining < const Duration(hours: 4)) {
        throw Exception('Cancellation requires at least 4 hours before showtime.');
      }

      if (seats != null && remaining < const Duration(hours: 2)) {
        throw Exception('Editing requires at least 2 hours before showtime.');
      }

      final showRef = showtimes.doc(b.showtimeId);
      final show = await t.get(showRef);

      if (!show.exists) throw Exception('Showtime not found.');

      final data = show.data()!;
      final booked = List<String>.from(data['bookedSeats'] ?? [])
        ..removeWhere(b.seats.contains);

      if (seats == null) {
        t.update(ref, {'status': 'Cancelled'});
      } else {
        final rows = data['rows'] as int? ??
            (b.cinemaName == 'Dolby Atmos' ? 8 : 10);

        final columns = data['columns'] as int? ??
            (b.cinemaName == 'Premium Big Screen' ? 11 : 10);

        if (seats.length != b.quantity ||
            !validSeats(seats, rows, columns)) {
          throw Exception('Invalid seat selection.');
        }

        if (seats.any(booked.contains)) {
          throw Exception('Selected seats are already booked.');
        }

        booked.addAll(seats);
        t.update(ref, {'seats': seats});
      }

      t.update(showRef, {'bookedSeats': booked});
    });
  }

  // DELETE - Online only
  Future<void> deleteBooking(String id) async {
    final userId = uid;
    final ref = bookings.doc(id);

    await db.runTransaction((t) async {
      final doc = await t.get(ref);

      if (!doc.exists) throw Exception('Booking not found.');

      final data = doc.data()!;

      if (data['userId'] != userId) {
        throw Exception('Access denied.');
      }

      if (data['status'] != 'Cancelled') {
        throw Exception('Cancel the booking before deleting.');
      }

      t.delete(ref);
    });
  }

  // FAVORITES
  CollectionReference get favorites =>
      db.collection('users').doc(uid).collection('favorites');

  // Add favorite - Online and offline
  Future<void> addFavorite(String movieId) =>
      favorites.doc(movieId).set({
        'movieId': movieId,
        'createdAt': FieldValue.serverTimestamp(),
      });

  // Remove favorite - Online and offline
  Future<void> removeFavorite(String movieId) =>
      favorites.doc(movieId).delete();

  // Favorite synchronization - Online and offline
  Stream<QuerySnapshot> getFavoriteSnapshots() {
    return favorites.snapshots(includeMetadataChanges: true);
  }

  // Read favorites - Online and offline
  Stream<List<String>> getFavorites() {
    if (auth.currentUser == null) return Stream.value([]);

    return getFavoriteSnapshots().map(
        (s) => s.docs.map((d) => d.id).toList());
  }
}