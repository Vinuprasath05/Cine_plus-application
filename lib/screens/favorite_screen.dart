import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/movie_controller.dart';
import '../widgets/sync_status_widget.dart';
import 'movie_details_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovieController(),
      child: const FavoriteView(),
    );
  }
}

class FavoriteView extends StatefulWidget {
  const FavoriteView({super.key});

  @override
  State<FavoriteView> createState() => _FavoriteViewState();
}

class _FavoriteViewState extends State<FavoriteView> {
  late final controller = context.read<MovieController>();
  late final favorites = controller.favoriteSnapshots;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: StreamBuilder<QuerySnapshot>(
        stream: favorites,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load favorites'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          final ids = data.docs.map((doc) => doc.id).toSet();
          final saved = controller.movies
              .where((m) => ids.contains(m.id)).toList();

          return Column(children: [
            SyncStatusWidget(
              isFromCache: data.metadata.isFromCache,
              hasPendingWrites: data.metadata.hasPendingWrites,
            ),

            Expanded(
              child: saved.isEmpty
                ? const Center(child: Text('No favorite movies yet'))
                : ListView(
                    padding: const EdgeInsets.all(15),
                    children: saved.map((m) => Card(
                      color: const Color(0xFF1C1C27),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          Image.asset(m.image, width: 90,
                              height: 140, fit: BoxFit.contain),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.title, style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                                Text('${m.language} | ${m.genre}'),
                                Text(m.duration),
                                const SizedBox(height: 8),
                                Text(
                                  m.isUpcoming ? 'Coming Soon'
                                      : 'LKR ${m.ticketPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(color: Colors.amber),
                                ),

                                if (!m.isUpcoming)
                                  ElevatedButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) =>
                                          MovieDetailsScreen(movie: m)),
                                    ),
                                    child: const Text('Book Now'),
                                  ),
                              ],
                            ),
                          ),

                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            onPressed: () {
                              controller.removeFavorite(m.id)
                                  .catchError((error) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content:
                                      Text('Unable to remove favorite')),
                                );
                              });
                            },
                          ),
                        ]),
                      ),
                    )).toList(),
                  ),
            ),
          ]);
        },
      ),
    );
  }
}