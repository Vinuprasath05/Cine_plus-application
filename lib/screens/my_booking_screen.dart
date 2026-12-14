import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';
import '../services/firebase_service.dart';
import '../widgets/sync_status_widget.dart';
import 'digital_ticket_screen.dart';
import 'edit_booking_screen.dart';

class MyBookingScreen extends StatefulWidget {
  const MyBookingScreen({super.key});

  @override
  State<MyBookingScreen> createState() => _MyBookingScreenState();
}

class _MyBookingScreenState extends State<MyBookingScreen> {
  final service = FirebaseService();
  final red = const Color(0xFFE50914);
  String category = 'Upcoming';
  bool processing = false;
  late final bookings = service.getBookingSnapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: Column(children: [
        const Text('Manage your cinema reservations',
            style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 15),
        Wrap(
          spacing: 10,
          children: ['Upcoming', 'Past', 'Cancelled'].map((item) =>
            ChoiceChip(
              label: Text(item),
              selected: category == item,
              selectedColor: red,
              onSelected: (_) => setState(() => category = item),
            )).toList(),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: bookings,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Unable to load bookings'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final data = snapshot.data!;
              final cached = data.metadata.isFromCache;

              final all = data.docs
                  .map((d) => Booking.fromMap(d.id, d.data())).toList()
                ..sort((a, b) => b.showtime.compareTo(a.showtime));

              final list = all.where((b) =>
                category == 'Cancelled'
                  ? b.status == 'Cancelled'
                  : b.status == 'Confirmed' &&
                    (b.showtime.isAfter(DateTime.now()) ==
                    (category == 'Upcoming'))).toList();

              return Column(children: [
                SyncStatusWidget(
                  isFromCache: cached,
                  hasPendingWrites: data.metadata.hasPendingWrites,
                ),
                Expanded(
                  child: list.isEmpty
                    ? Center(child: Text(
                        'No ${category.toLowerCase()} bookings available'))
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: list.map((b) =>
                            bookingCard(b, cached)).toList(),
                      ),
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }

  Widget bookingCard(Booking b, bool cached) {
    final remaining = b.showtime.difference(DateTime.now());
    final active = b.status == 'Confirmed';
    final upcoming = active && remaining > Duration.zero;
    final edit = upcoming && remaining >= const Duration(hours: 2);
    final cancel = upcoming && remaining >= const Duration(hours: 4);
    final created = b.createdAt?.toLocal();

    return Card(
      color: const Color(0xFF1C1C27),
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(b.movieTitle,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold))),
            Text(!active ? 'Cancelled' : upcoming ? 'Confirmed' : 'Past Show',
                style: TextStyle(color: !active ? Colors.redAccent :
                    upcoming ? Colors.greenAccent : Colors.grey)),
          ]),
          const SizedBox(height: 15),
          info(Icons.theaters, b.cinemaName),
          info(Icons.calendar_month, date(b.showtime)),
          info(Icons.access_time, time(b.showtime)),
          info(Icons.calendar_today, created == null
              ? 'Booked on: Not recorded'
              : 'Booked on: ${date(created)} | ${time(created)}'),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: detail('Seat Numbers', b.seats.join(', '))),
            const SizedBox(width: 10),
            Expanded(child: detail('Total Tickets', '${b.quantity}')),
          ]),
          const Divider(),
          const Text('Total Amount'),
          Text('LKR ${b.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.amber,
                  fontSize: 23, fontWeight: FontWeight.bold)),
          info(Icons.account_balance_wallet, 'Pay at Cinema'),
          const SizedBox(height: 10),

          if (active)
            ElevatedButton.icon(
              onPressed: () => open(DigitalTicketScreen(booking: b)),
              icon: const Icon(Icons.confirmation_number),
              label: const Text('View Digital Ticket'),
            ),

          if (cached)
            small('Connect to the internet to manage bookings.'),

          if (upcoming) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: edit && !processing && !cached
                    ? () => open(EditBookingScreen(booking: b)) : null,
                child: Text(edit ? 'Edit Booking' : 'Edit Closed'),
              )),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton(
                onPressed: cancel && !processing && !cached
                    ? () => manage(b, false) : null,
                child: Text(cancel ? 'Cancel Booking' : 'Cancel Closed'),
              )),
            ]),
            const SizedBox(height: 10),
            small('Edit: At least 2 hours before showtime.\n'
                'Cancel: At least 4 hours before showtime.'),
          ],

          if (b.status == 'Cancelled') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: processing || cached
                    ? null : () => manage(b, true),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Booking'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: red, foregroundColor: Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            small('Permanently remove this cancelled booking.'),
          ],
        ]),
      ),
    );
  }

  Future<void> manage(Booking b, bool deleting) async {
    if (processing) return;
    final action = deleting ? 'Delete' : 'Cancel';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$action Booking?'),
        content: Text(deleting
            ? 'This booking will be permanently deleted. This action cannot be undone.'
            : 'Your reserved seats will be released.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep Booking')),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: Text(deleting ? 'Delete' : 'Yes, Cancel',
                  style: const TextStyle(color: Colors.redAccent))),
        ],
      ),
    );

    if (confirm != true || !mounted || processing) return;
    setState(() => processing = true);

    try {
      deleting ? await service.deleteBooking(b.id)
               : await service.cancelBooking(b.id);
      if (!mounted) return;
      if (!deleting) setState(() => category = 'Cancelled');
      message(deleting ? 'Booking deleted successfully'
                       : 'Booking cancelled successfully');
    } catch (e) {
      if (mounted) {
        message(e is FirebaseException && e.code == 'unavailable'
            ? 'Please connect to the internet and try again.'
            : e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => processing = false);
    }
  }

  Widget info(IconData icon, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(icon, size: 19, color: Colors.grey),
      const SizedBox(width: 10),
      Expanded(child: Text(value)),
    ]),
  );

  Widget detail(String label, String value) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF292933),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 5),
      Text(value, style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold)),
    ]),
  );

  Widget small(String text) => Text(text,
      style: const TextStyle(color: Colors.grey, fontSize: 12));

  String date(DateTime d) => '${d.day}/${d.month}/${d.year}';
  String time(DateTime d) => TimeOfDay.fromDateTime(d).format(context);

  void open(Widget screen) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => screen));

  void message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));
}