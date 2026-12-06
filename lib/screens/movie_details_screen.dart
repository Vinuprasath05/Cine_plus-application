import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/showtime.dart';
import '../controllers/showtime_controller.dart';
import '../controllers/movie_controller.dart';
import 'seat_selection_screen.dart';

class MovieDetailsScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailsScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ShowtimeController(movie),
        ),
        ChangeNotifierProvider(
          create: (_) => MovieController(),
        ),
      ],
      child: const MovieDetailsView(),
    );
  }
}

class MovieDetailsView extends StatelessWidget {
  const MovieDetailsView({super.key});

  static const red = Color(0xFFE50914);
  static const cardColor = Color(0xFF1C1C27);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ShowtimeController>();
    final movie = c.movie;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Movie Details'),
        actions: [FavoriteButton(movieId: movie.id)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Image.asset(movie.image, height: 300, fit: BoxFit.contain),
          heading(movie.title),
          Text('${movie.language} | ${movie.genre}'),
          Text(movie.duration),
          const Divider(),

          // Date selection
          heading('Select Date'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: Text(
                '${c.selectedDate.day}/${c.selectedDate.month}/${c.selectedDate.year}',
              ),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: () => selectDate(context, c),
            ),
          ),

          // Cinema selection
          heading('Select a Cinema'),
          Row(
            children: ShowtimeController.screens.map((s) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Center(child: Text(s.id)),
                  selected: c.selectedCinemaId == s.id,
                  selectedColor: red,
                  showCheckmark: true,
                  checkmarkColor: Colors.white,
                  onSelected: (_) => c.selectCinema(s.id),
                ),
              ),
            )).toList(),
          ),

          const SizedBox(height: 10),

          Card(
            color: cardColor,
            child: ListTile(
              leading: const Icon(Icons.theaters, color: Colors.amber),
              title: Text(c.selectedCinema.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.selectedCinema.description),
                  priceText(
                    'LKR ${c.cinemaPrice.toStringAsFixed(0)} per ticket',
                  ),
                ],
              ),
            ),
          ),

          // Showtime selection
          heading('Select a Showtime'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: c.availableShowtimes
                .map((show) => timeSlot(context, c, show)).toList(),
          ),

          const SizedBox(height: 10),
          Text(
            c.availableShowtimes.any((s) => s.isAvailable)
                ? 'Please select an available showtime.'
                : 'Please select another cinema or date.',
            style: const TextStyle(color: Colors.grey),
          ),

          const Divider(),

          // Ticket quantity
          Row(
            children: [
              const Expanded(child: Text('Number of Tickets')),
              IconButton(
                onPressed: c.quantity > 1 ? c.decreaseQuantity : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('${c.quantity}'),
              IconButton(
                onPressed: c.quantity < 10 ? c.increaseQuantity : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),

          priceRow('Price per ticket', c.ticketPrice),
          priceRow('Total Amount', c.totalPrice),

          const Text(
            'Payment Method: Pay at Cinema',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          // Seat selection
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 50),
            ),
            onPressed: c.selectedShowtime?.isAvailable == true
                ? () {
                    if (!c.selectedShowtime!.isAvailable) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SeatSelectionScreen(
                          movie: movie,
                          showtime: c.selectedShowtime!,
                          quantity: c.quantity,
                        ),
                      ),
                    );
                  }
                : null,
            child: Text(
              'Select ${c.quantity} ${c.quantity == 1 ? "Seat" : "Seats"}',
            ),
          ),
        ],
      ),
    );
  }

  // Date picker
  Future<void> selectDate(
      BuildContext context, ShowtimeController c) async {
    final today = DateUtils.dateOnly(DateTime.now());

    final date = await showDatePicker(
      context: context,
      initialDate: c.selectedDate.isBefore(today)
          ? today : c.selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 7)),
    );

    if (date != null && context.mounted) c.changeDate(date);
  }

  // Showtime card
  Widget timeSlot(
      BuildContext context, ShowtimeController c, Showtime show) {
    final available = show.isAvailable;
    final selected = available && c.selectedShowtime?.id == show.id;
    final color = available ? Colors.greenAccent : Colors.redAccent;

    return InkWell(
      onTap: available ? () => c.selectShowtime(show) : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 140,
        height: 75,
        decoration: BoxDecoration(
          color: selected ? red : cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  available ? Icons.access_time : Icons.lock_outline,
                  color: color, size: 17,
                ),
                const SizedBox(width: 5),
                Text(TimeOfDay.fromDateTime(show.startTime).format(context)),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              available ? 'Available' : 'Booking Closed',
              style: TextStyle(color: color, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget heading(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(text, style: const TextStyle(
      fontSize: 20, fontWeight: FontWeight.bold,
    )),
  );

  Widget priceText(String text) => Text(
    text, style: const TextStyle(
      color: Colors.amber, fontWeight: FontWeight.bold,
    ),
  );

  Widget priceRow(String label, double price) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: priceText('LKR ${price.toStringAsFixed(0)}'),
  );
}

// Favorite heart button
class FavoriteButton extends StatefulWidget {
  final String movieId;

  const FavoriteButton({super.key, required this.movieId});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late final controller = context.read<MovieController>();
  late final favorites = controller.getFavorites();
  bool saving = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: favorites,
      builder: (context, snapshot) {
        final saved = snapshot.data?.contains(widget.movieId) ?? false;

        return IconButton(
          icon: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            color: saved ? Colors.red : Colors.grey,
          ),
          tooltip: saved ? 'Remove Favorite' : 'Add Favorite',
          onPressed: saving || !snapshot.hasData || snapshot.hasError
              ? null
              : () async {
                  setState(() => saving = true);
                  try {
                    if (saved) {
                      await controller.removeFavorite(widget.movieId);
                    } else {
                      await controller.addFavorite(widget.movieId);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Unable to update Favorites'),
                        ),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => saving = false);
                  }
                },
        );
      },
    );
  }
}