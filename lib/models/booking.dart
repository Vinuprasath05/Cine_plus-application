import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id, userId, movieId, movieTitle, showtimeId, cinemaName;
  final DateTime showtime;
  final DateTime? createdAt;
  final List<String> seats;
  final double totalPrice;
  final String status, paymentStatus;

  const Booking({
    required this.id,
    required this.userId,
    required this.movieId,
    required this.movieTitle,
    required this.showtimeId,
    required this.cinemaName,
    required this.showtime,
    required this.seats,
    required this.totalPrice,
    this.createdAt,
    this.status = 'Confirmed',
    this.paymentStatus = 'Pending',
  });

  int get quantity => seats.length;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'movieId': movieId,
    'movieTitle': movieTitle,
    'showtimeId': showtimeId,
    'cinemaName': cinemaName,
    'showtime': showtime.toIso8601String(),
    'seats': seats,
    'quantity': quantity,
    'totalPrice': totalPrice,
    'status': status,
    'paymentStatus': paymentStatus,
    'paymentMethod': 'Pay at Cinema',
    'createdAt': createdAt == null
        ? FieldValue.serverTimestamp()
        : Timestamp.fromDate(createdAt!),
  };

  factory Booking.fromMap(String id, Map<String, dynamic> data) =>
      Booking(
        id: id,
        userId: data['userId'],
        movieId: data['movieId'],
        movieTitle: data['movieTitle'],
        showtimeId: data['showtimeId'],
        cinemaName: data['cinemaName'],
        showtime: DateTime.parse(data['showtime']),
        seats: List<String>.from(data['seats']),
        totalPrice: (data['totalPrice'] as num).toDouble(),
        status: data['status'],
        paymentStatus: data['paymentStatus'],
        createdAt: data['createdAt'] is Timestamp
            ? (data['createdAt'] as Timestamp).toDate()
            : null,
      );
}