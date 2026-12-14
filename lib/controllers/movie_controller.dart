import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/firebase_service.dart';

class MovieController extends ChangeNotifier {
  final service = FirebaseService();

  String selectedLanguage = 'All';
  String searchQuery = '';

  final List<Movie> movies = const [
    // Tamil Movies
    Movie(
      id: 'M001', title: 'OM - Chapter 1',
      language: 'Tamil', genre: 'Action',
      image: 'assets/images/tamil/om_poster.jpg',
      duration: '2h 30m', ticketPrice: 1000,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M002', title: 'Scene',
      language: 'Tamil', genre: 'Drama',
      image: 'assets/images/tamil/scene.jpg',
      duration: '2h 40m', ticketPrice: 900,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M003', title: 'Jailer 2',
      language: 'Tamil', genre: 'Action',
      image: 'assets/images/tamil/jailer2.jpg',
      duration: '2h 45m', ticketPrice: 1500,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M011', title: 'Ramayana',
      language: 'Tamil', genre: 'Epic',
      image: 'assets/images/tamil/ramayana.png',
      duration: '3h ', ticketPrice: 1400,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M012', title: 'Sathyavan Savithiri',
      language: 'Tamil', genre: 'Drama',
      image: 'assets/images/tamil/sathyavan_savithiri.jpg',
      duration: '2h 20m', ticketPrice: 900,
      screen: '', showtimes: [],
    ),

    // English Movies
    Movie(
      id: 'M005', title: 'The Angry Birds Movie 3',
      language: 'English', genre: 'Animation',
      image: 'assets/images/upcoming/angrybirds3.jpg',
      duration: '1h 40m', ticketPrice: 1200,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M007', title: 'Jumanji: Open World',
      language: 'English', genre: 'Adventure',
      image: 'assets/images/upcoming/jumanji_open_world.jpg',
      duration: '2h 10m', ticketPrice: 1300,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M015', title: 'Focker In-Law',
      language: 'English', genre: 'Comedy',
      image: 'assets/images/english/focker.jpg',
      duration: '1h 50m', ticketPrice: 1200,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M016', title: 'Godzilla Minus Zero',
      language: 'English', genre: 'Science Fiction',
      image: 'assets/images/english/godzilla.jpg',
      duration: '2h 15m', ticketPrice: 1500,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M017',
      title: 'The Hunger Games: Sunrise on the Reaping',
      language: 'English', genre: 'Adventure',
      image: 'assets/images/english/hungergames.jpg',
      duration: '2h 30m', ticketPrice: 1400,
      screen: '', showtimes: [],
    ),

    // Sinhala Movies
    Movie(
      id: 'M014', title: 'Moon Hunt',
      language: 'Sinhala', genre: 'Drama',
      image: 'assets/images/sinhala/moon_hunt.jpg',
      duration: '2h 15m', ticketPrice: 800,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M018', title: 'Ranga',
      language: 'Sinhala', genre: 'Family',
      image: 'assets/images/sinhala/ranga.jpg',
      duration: '2h 10m', ticketPrice: 900,
      screen: '', showtimes: [],
    ),
    Movie(
      id: 'M019', title: 'Eka Gei Sokari',
      language: 'Sinhala', genre: 'Drama',
      image: 'assets/images/sinhala/eka_gei_sokari.jpg',
      duration: '2h 20m', ticketPrice: 1000,
      screen: '', showtimes: [],
    ),

    // Coming Soon Movies
    Movie(
      id: 'M004', title: 'Avengers: Doomsday',
      language: 'English', genre: 'Action',
      image: 'assets/images/upcoming/avengers.jpg',
      duration: 'TBA', ticketPrice: 0,
      screen: '', showtimes: [], isUpcoming: true,
    ),
    Movie(
      id: 'M006', title: 'Dune: Part Three',
      language: 'English', genre: 'Science Fiction',
      image: 'assets/images/upcoming/dune.jpg',
      duration: 'TBA', ticketPrice: 0,
      screen: '', showtimes: [], isUpcoming: true,
    ),
    Movie(
      id: 'M008', title: 'Hello Kadhal',
      language: 'Tamil', genre: 'Romance',
      image: 'assets/images/upcoming/hello_kadhal.jpg',
      duration: 'TBA', ticketPrice: 0,
      screen: '', showtimes: [], isUpcoming: true,
    ),
    Movie(
      id: 'M009', title: 'Makkal Kavalan',
      language: 'Tamil', genre: 'Action',
      image: 'assets/images/upcoming/makkal_kavalan.jpg',
      duration: 'TBA', ticketPrice: 0,
      screen: '', showtimes: [], isUpcoming: true,
    ),
    Movie(
      id: 'M010', title: 'Train',
      language: 'Tamil', genre: 'Thriller',
      image: 'assets/images/upcoming/train.jpg',
      duration: 'TBA', ticketPrice: 0,
      screen: '', showtimes: [], isUpcoming: true,
    ),
  ];

  // Language filter
  void filterLanguage(String language) {
    selectedLanguage = language;
    notifyListeners();
  }

  // Search movies
  void searchMovies(String query) {
    searchQuery = query;
    notifyListeners();
  }

  // Filtered movies
  List<Movie> get filteredMovies => movies.where((movie) {
    return (selectedLanguage == 'All' ||
            movie.language == selectedLanguage) &&
        movie.title.toLowerCase()
            .contains(searchQuery.trim().toLowerCase());
  }).toList();

  // Now Showing
  List<Movie> get nowShowing =>
      filteredMovies.where((m) => !m.isUpcoming).toList();

  // Coming Soon
  List<Movie> get upcomingMovies =>
      filteredMovies.where((m) => m.isUpcoming).toList();

  // Favorites - Online and offline
late final Stream<QuerySnapshot> favoriteSnapshots =
    service.getFavoriteSnapshots();

Stream<List<String>> getFavorites() =>
    favoriteSnapshots.map(
      (snapshot) => snapshot.docs.map((doc) => doc.id).toList(),
    );

Future<void> addFavorite(String movieId) =>
    service.addFavorite(movieId);

Future<void> removeFavorite(String movieId) =>
    service.removeFavorite(movieId);
}