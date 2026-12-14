import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controllers/auth_controller.dart';
import '../controllers/movie_controller.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';
import 'movie_details_screen.dart';
import 'my_booking_screen.dart';
import 'favorite_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovieController(),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static const red = Color(0xFFE50914);
  static const cardColor = Color(0xFF1C1C27);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<MovieController>();
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Customer';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CINEPLUS',
          style: TextStyle(
            color: red,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthController>().logout(),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $name!',
              style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Discover Your Next Movie',
              style: TextStyle(
                fontSize: 23, fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Your ultimate cinema experience',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Search movies
            TextField(
              onChanged: controller.searchMovies,
              decoration: InputDecoration(
                hintText: 'Search movies',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Language filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Tamil', 'English', 'Sinhala']
                    .map((language) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(language),
                        selected: controller.selectedLanguage == language,
                        selectedColor: red,
                        onSelected: (_) =>
                            controller.filterLanguage(language),
                      ),
                    )).toList(),
              ),
            ),

            const SizedBox(height: 25),

            // Coming Soon
            sectionTitle('Coming Soon'),
            const SizedBox(height: 15),
            movieList(context, controller.upcomingMovies),

            const SizedBox(height: 25),

            // Now Showing
            sectionTitle('Now Showing'),
            const SizedBox(height: 15),
            movieList(context, controller.nowShowing),

            const SizedBox(height: 20),
          ],
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: cardColor,
        selectedItemColor: red,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,

        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FavoriteScreen(),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MyBookingScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // Section heading
  Widget sectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
    ),
  );

  // Movie list
  Widget movieList(BuildContext context, List<Movie> movies) {
    if (movies.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text(
          'No movies available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: movies.map((movie) => MovieCard(
          movie: movie,
          onBook: movie.isUpcoming ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MovieDetailsScreen(movie: movie),
              ),
            );
          },
        )).toList(),
      ),
    );
  }
}