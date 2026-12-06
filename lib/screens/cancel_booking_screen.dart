import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../services/firebase_service.dart';

class CancelBookingScreen extends StatefulWidget {
  final Booking booking;

  const CancelBookingScreen({super.key, required this.booking});

  @override
  State<CancelBookingScreen> createState() =>
      _CancelBookingScreenState();
}

class _CancelBookingScreenState extends State<CancelBookingScreen> {
  bool loading = false; 

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final canCancel = b.status == 'Confirmed' &&
        b.showtime.difference(DateTime.now()) >=
            const Duration(hours: 4);

    return Scaffold(
      appBar: AppBar(title: const Text('Cancel Booking')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Colors.orange, size: 70),
          const Center(
            child: Text('Cancel your reservation?',
                style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              title: Text(b.movieTitle),
              subtitle: Text(
                '${b.cinemaName}\nSeats: ${b.seats.join(", ")}',
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Cancellation is allowed at least 4 hours '
            'before showtime. Reserved seats will be released.',
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: canCancel && !loading ? cancel : null,
            child: Text(loading ? 'Cancelling...' :
                canCancel ? 'Confirm Cancellation' : 'Cancellation Closed'),
          ),
          OutlinedButton(
            onPressed: loading ? null : () => Navigator.pop(context),
            child: const Text('Keep Booking'),
          ),
        ],
      ),
    );
  }

  Future<void> cancel() async {
    if (loading) return;
    setState(() => loading = true);

    try {
      await FirebaseService().cancelBooking(widget.booking.id);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}