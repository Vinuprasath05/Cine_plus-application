import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/cinema_screen.dart';
import '../models/showtime.dart';

class ShowtimeController extends ChangeNotifier {
  final Movie movie;

  ShowtimeController(this.movie) {
    selectBestCinema();
  }

  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());
  String selectedCinemaId = 'S1';
  Showtime? selectedShowtime;
  int quantity = 1;

  // Cinema configuration
  static const screens = [
    CinemaScreen(
      id: 'S1',
      name: 'Standard Cinema',
      description: 'Digital Surround Sound',
      rows: 10,
      columns: 10,
      additionalCharge: 0,
    ),
    CinemaScreen(
      id: 'S2',
      name: 'Dolby Atmos',
      description: 'Immersive Dolby Atmos Sound',
      rows: 8,
      columns: 10,
      additionalCharge: 500,
    ),
    CinemaScreen(
      id: 'S3',
      name: 'Premium Big Screen',
      description: 'Premium Large Screen Experience',
      rows: 10,
      columns: 11,
      additionalCharge: 1000,
    ),
  ];

  // Existing movies
  static const movieIds = [
    'M001', 'M002', 'M007', 'M003',
    'M014', 'M011', 'M012', 'M005',
  ];

  // All now showing movies
  static const newMovieIds = [
    'M001', // OM
    'M002', // Scene
    'M007', // Jumanji
    'M003', // Jailer 2
    'M014', // Moon Hunt
    'M011', // Ramayana
    'M012', // Sathyavan Savithiri
    'M005', // Angry Birds 3
    'M015', // Focker In-Law
    'M016', // Godzilla Minus Zero
    'M017', // Hunger Games
    'M018', // Ranga
    'M019', // Sinhala movie
  ];

  // Existing Saturday schedule
  static const saturdaySchedule = [
    ['M001', 'M003', 'M007'],
    ['M002', 'M003', 'M007'],
    ['M014', 'M003', 'M007'],
    ['M012', 'M005', 'M011'],
  ];

  // Existing Sunday schedule
  static const sundaySchedule = [
    ['M002', 'M005', 'M011'],
    ['M001', 'M005', 'M011'],
    ['M014', 'M005', 'M011'],
    ['M012', 'M007', 'M003'],
  ];

  // New schedule starting date
  bool get useNewSchedule =>
      !selectedDate.isBefore(DateTime(2026, 12, 12));

  bool get isWeekend =>
      selectedDate.weekday == DateTime.saturday ||
      selectedDate.weekday == DateTime.sunday;

  // Screening times
  List<TimeOfDay> get times => isWeekend
      ? const [
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 12, minute: 30),
          TimeOfDay(hour: 16, minute: 0),
          TimeOfDay(hour: 19, minute: 30),
        ]
      : const [
          TimeOfDay(hour: 10, minute: 0),
          TimeOfDay(hour: 14, minute: 30),
          TimeOfDay(hour: 19, minute: 0),
        ];

  CinemaScreen get selectedCinema =>
      screens.firstWhere((s) => s.id == selectedCinemaId);

  // Generate screening dates and times
  List<DateTime> get dailyTimeSlots => times.map((time) {
        return DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          time.hour,
          time.minute,
        );
      }).toList();

  // Generate daily movie schedule
  List<Showtime> get dailyShowtimes {
    final List<Showtime> result = [];

    if (movie.isUpcoming) return result;

    final day = DateTime.utc(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    ).difference(DateTime.utc(2026, 1, 1)).inDays;

    final slots = dailyTimeSlots;

    for (int t = 0; t < slots.length; t++) {
      for (int s = 0; s < screens.length; s++) {
        String movieId;

        if (useNewSchedule) {
          movieId = newMovieIds[
              (t * screens.length + s + day) %
                  newMovieIds.length];
        } else if (selectedDate.weekday ==
            DateTime.saturday) {
          movieId = saturdaySchedule[t][s];
        } else if (selectedDate.weekday ==
            DateTime.sunday) {
          movieId = sundaySchedule[t][s];
        } else {
          movieId = movieIds[
              (t * screens.length + s + day) %
                  movieIds.length];
        }

        if (movieId != movie.id) continue;

        final screen = screens[s];
        final start = slots[t];

        result.add(
          Showtime(
            id: '${screen.id}_${start.millisecondsSinceEpoch}',
            movieId: movie.id,
            screen: screen,
            startTime: start,
            basePrice: movie.ticketPrice,
          ),
        );
      }
    }

    return result;
  }

  // Automatically select best cinema
  void selectBestCinema() {
    final shows = dailyShowtimes
        .where((show) => show.isAvailable)
        .toList();

    if (shows.isEmpty) {
      if (dailyShowtimes.isNotEmpty) {
        selectedCinemaId = dailyShowtimes.first.screen.id;
      }
      return;
    }

    int highestCount = 0;

    for (final screen in screens) {
      final count = shows
          .where((show) => show.screen.id == screen.id)
          .length;

      if (count > highestCount) {
        highestCount = count;
        selectedCinemaId = screen.id;
      }
    }
  }

  // Available screenings
  List<Showtime> get availableShowtimes =>
      dailyShowtimes.where(
        (show) => show.screen.id == selectedCinemaId,
      ).toList();

  Showtime? getShowtime(DateTime time) {
    for (final show in availableShowtimes) {
      if (show.startTime == time) return show;
    }
    return null;
  }

  void selectCinema(String id) {
    selectedCinemaId = id;
    selectedShowtime = null;
    notifyListeners();
  }

  void changeDate(DateTime date) {
    selectedDate = DateUtils.dateOnly(date);
    selectedShowtime = null;
    selectBestCinema();
    notifyListeners();
  }

  void selectShowtime(Showtime show) {
    if (!show.isAvailable ||
        show.screen.id != selectedCinemaId ||
        getShowtime(show.startTime)?.id != show.id) {
      return;
    }

    selectedShowtime = show;
    notifyListeners();
  }

  void increaseQuantity() {
    if (quantity < 10) {
      quantity++;
      notifyListeners();
    }
  }

  void decreaseQuantity() {
    if (quantity > 1) {
      quantity--;
      notifyListeners();
    }
  }

  double get cinemaPrice =>
      selectedCinema.getPrice(
        movie.ticketPrice,
        selectedDate,
      );

  double get ticketPrice =>
      selectedShowtime?.ticketPrice ?? 0;

  double get totalPrice => ticketPrice * quantity;
}