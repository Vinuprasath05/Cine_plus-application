class CinemaScreen {
  final String id;
  final String name;
  final String description;
  final int rows;
  final int columns;
  final double additionalCharge;

  const CinemaScreen({
    required this.id,
    required this.name,
    required this.description,
    required this.rows,
    required this.columns,
    required this.additionalCharge,
  });

  // Calculate seating capacity
  int get capacity => rows * columns;

  // Calculate ticket price
  double getPrice(double basePrice, DateTime date) {
    final isWeekend =
        date.weekday == DateTime.saturday ||
        date.weekday == DateTime.sunday;

    return basePrice + additionalCharge +
        (isWeekend ? 200 : 0);
  }
}