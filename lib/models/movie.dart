class Movie {
  final String id;
  final String title;
  final String language;
  final String image;
  final String genre;
  final String duration;
  final String screen;
  final double ticketPrice;
  final List<String> showtimes;
  final bool isUpcoming;

  const Movie({
    required this.id,
    required this.title,
    required this.language,
    required this.image,
    required this.genre,
    required this.duration,
    required this.screen,
    required this.ticketPrice,
    required this.showtimes,
    this.isUpcoming = false,
  });
}