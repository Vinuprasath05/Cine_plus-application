import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../services/firebase_service.dart';
import '../models/booking.dart';
import 'my_booking_screen.dart';
import 'favorite_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const red = Color(0xFFE50914);
  static const cardColor = Color(0xFF1C1C27);

  final service = FirebaseService();

  late final bookings = service.getMyBookings();
  late final favorites = service.getFavorites();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Customer';
    final email = user?.email ?? 'Not available';
    final joined = user?.metadata.creationTime?.toLocal();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          // Customer profile
          Card(
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: red,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'C',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    email,
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'CINEPLUS MEMBER',
                    style: TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'My Cinema Activity',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          // Booking and favorite statistics
          StreamBuilder<List<Booking>>(
            stream: bookings,
            builder: (context, snapshot) {
              final records = snapshot.data ?? [];

              final past = records.where(
                (b) => b.status == 'Confirmed' &&
                    b.showtime.isBefore(DateTime.now()),
              ).length;

              return Row(
                children: [
                  activityCard(
                    Icons.confirmation_number,
                    snapshot.hasData
                        ? '${records.length}'
                        : '--',
                    'Bookings',
                  ),

                  const SizedBox(width: 8),

                  StreamBuilder<List<String>>(
                    stream: favorites,
                    builder: (context, snapshot) {
                      return activityCard(
                        Icons.favorite,
                        snapshot.hasData
                            ? '${snapshot.data!.length}'
                            : '--',
                        'Favorites',
                      );
                    },
                  ),

                  const SizedBox(width: 8),

                  activityCard(
                    Icons.history,
                    snapshot.hasData ? '$past' : '--',
                    'Past Shows',
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 25),

          // Account information
          const Text(
            'Account Information',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          profileTile(
            Icons.calendar_month,
            'Member Since',
            joined == null
                ? 'Not available'
                : '${joined.day}/${joined.month}/${joined.year}',
          ),

          profileTile(
            Icons.confirmation_number_outlined,
            'My Bookings',
            'View and manage your bookings',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MyBookingScreen(),
              ),
            ),
          ),

          profileTile(
            Icons.favorite_border,
            'My Favorites',
            'View your favorite movies',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FavoriteScreen(),
              ),
            ),
          ),

          profileTile(
            Icons.cloud_off,
            'Offline Support',
            'Cached bookings, tickets and favorites',
          ),

          profileTile(
            Icons.info_outline,
            'About CinePlus',
            'Your ultimate cinema experience',
          ),

          const SizedBox(height: 20),

          // Logout
          ElevatedButton.icon(
            onPressed: () async {
              final auth = context.read<AuthController>();
              final navigator = Navigator.of(context);

              await auth.logout();

              if (FirebaseAuth.instance.currentUser == null &&
                  navigator.mounted) {
                navigator.popUntil((route) => route.isFirst);
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'CinePlus • Version 1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  // Activity card
  Widget activityCard(
    IconData icon,
    String count,
    String title,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 5,
        ),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: red, size: 28),

            const SizedBox(height: 10),

            Text(
              count,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Profile information card
  Widget profileTile(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Card(
      color: cardColor,
      child: ListTile(
        leading: Icon(icon, color: red),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: onTap == null
            ? null
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}