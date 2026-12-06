import 'package:flutter/material.dart';
import '../models/booking.dart';

class DigitalTicketScreen extends StatelessWidget {
  final Booking booking;

  const DigitalTicketScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final date = booking.showtime;

    return Scaffold(
      appBar: AppBar(title: const Text('Digital Ticket')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.greenAccent,
            size: 60,
          ),
          const Center(
            child: Text(
              'Booking Confirmed!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: const Color(0xFF1C1C27),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  const Text(
                    'CINEPLUS',
                    style: TextStyle(
                      color: Color(0xFFE50914),
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(),
                  detail('Movie', booking.movieTitle),
                  detail('Cinema', booking.cinemaName),
                  detail('Date',
                      '${date.day}/${date.month}/${date.year}'),
                  detail('Time',
                      TimeOfDay.fromDateTime(date).format(context)),
                  detail('Seats', booking.seats.join(', ')),
                  detail('Tickets', '${booking.quantity}'),
                  detail('Total',
                      'LKR ${booking.totalPrice.toStringAsFixed(2)}'),
                  detail('Payment', 'Pay at Cinema'),
                  detail('Status', booking.status),
                  const Divider(),
                  const Text('Booking Reference'),
                  SelectableText(booking.id),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }

  Widget detail(String label, String value) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value),
    );
  }
}