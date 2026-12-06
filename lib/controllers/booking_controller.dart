import 'dart:async';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/showtime.dart';
import '../models/booking.dart';
import '../services/firebase_service.dart';

class BookingController extends ChangeNotifier {
  final FirebaseService service = FirebaseService();

  final int quantity;
  final Movie movie;
  final Showtime showtime;

  BookingController({
    required this.quantity,
    required this.movie,
    required this.showtime,
  }) {
    loadBookedSeats();
  }

  final List<String> selectedSeats = [];
  List<String> bookedSeats = [];

  bool isLoading = false;
  bool seatsLoaded = false;
  String? errorMessage;

  StreamSubscription<List<String>>? subscription;

  // Retrieve booked seats from Firebase
  void loadBookedSeats() {
    subscription = service.getBookedSeats(showtime.id).listen(
      (seats) {
        bookedSeats = seats;

        selectedSeats.removeWhere(bookedSeats.contains);

        seatsLoaded = true;
        errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        seatsLoaded = false;
        errorMessage = 'Unable to load booked seats.';
        notifyListeners();
      },
    );
  }

  // Select or deselect seats
  String? selectSeat(String seat) {
    if (isLoading || !seatsLoaded) return null;

    if (bookedSeats.contains(seat)) {
      return 'This seat is already booked.';
    }

    if (selectedSeats.contains(seat)) {
      selectedSeats.remove(seat);
    } else if (quantity == 1) {
      selectedSeats
        ..clear()
        ..add(seat);
    } else if (selectedSeats.length < quantity) {
      selectedSeats.add(seat);
    } else {
      return 'Deselect a seat to change your selection.';
    }

    notifyListeners();
    return null;
  }

  // Validate seat selection
  bool get canConfirm =>
      seatsLoaded &&
      selectedSeats.length == quantity &&
      showtime.isAvailable &&
      !isLoading;

  // Display selected seat numbers
  String get selectedSeatText =>
      selectedSeats.isEmpty
          ? 'None'
          : selectedSeats.join(', ');

  // Confirm and save booking
  Future<Booking?> confirmBooking() async {
    if (!canConfirm) return null;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final booking = await service.createBooking(
        movie,
        showtime,
        List<String>.from(selectedSeats),
      );

      selectedSeats.clear();

      return booking;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      isLoading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  bool _disposed = false;

  // Stop Firebase listener
  @override
  void dispose() {
    _disposed = true;
    subscription?.cancel();
    super.dispose();
  }
}