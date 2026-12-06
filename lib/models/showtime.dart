import 'cinema_screen.dart';

class Showtime {
  final String id;
  final String movieId;
  final CinemaScreen screen;
  final DateTime startTime;
  final double basePrice;

  const Showtime({
    required this.id,
    required this.movieId,
    required this.screen,
    required this.startTime,
    required this.basePrice,
  });

  // Calculate final ticket price
  double get ticketPrice =>
      screen.getPrice(basePrice, startTime);

  // Check whether booking is available
  bool get isAvailable =>
      startTime.isAfter(DateTime.now());

  // Get cinema seating capacity
  int get capacity => screen.capacity;
}