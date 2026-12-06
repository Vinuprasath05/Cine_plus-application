import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../services/firebase_service.dart';
import '../widgets/seat_widget.dart';
import 'seat_selection_screen.dart' show CinemaScreenPainter;

class EditBookingScreen extends StatefulWidget {
  final Booking booking;
  const EditBookingScreen({super.key, required this.booking});

  @override
  State<EditBookingScreen> createState() => _EditBookingScreenState();
}

class _EditBookingScreenState extends State<EditBookingScreen> {
  final service = FirebaseService();
  final red = const Color(0xFFE50914);
  Booking get b => widget.booking;

  late final selected = List<String>.from(b.seats);
  late final stream = service.getBookedSeats(b.showtimeId);
  bool saving = false;

  int get rows => b.cinemaName == 'Dolby Atmos' ? 8 : 10;
  int get columns => b.cinemaName == 'Premium Big Screen' ? 11 : 10;

  bool get canEdit => b.status == 'Confirmed' &&
      b.showtime.difference(DateTime.now()) >= const Duration(hours: 2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Booking')),
      body: StreamBuilder<List<String>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load seats'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final booked = snapshot.data!
              .where((s) => !b.seats.contains(s)).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              heading(b.movieTitle, 25, bold: true),
              gap(8),
              heading(b.cinemaName, 18, color: Colors.amber),
              gap(8),
              heading('${b.showtime.day}/${b.showtime.month}/${b.showtime.year}'
                  ' | ${TimeOfDay.fromDateTime(b.showtime).format(context)}', 14),
              gap(10),
              heading('Select ${b.quantity} seat(s)', 14, color: Colors.grey),
              gap(25),

              // Responsive cinema layout
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(children: [
                  CustomPaint(
                    size: Size(columns * 38.0 + 35, 45),
                    painter: CinemaScreenPainter(),
                  ),
                  heading('S C R E E N', 14, color: Colors.grey),
                  gap(25),

                  for (int r = 0; r < rows; r++)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      rowLabel(r),
                      for (int c = 1; c <= columns; c++) ...[
                        SeatWidget(
                          seatNumber: '${String.fromCharCode(65 + r)}$c',
                          isBooked: booked.contains(
                              '${String.fromCharCode(65 + r)}$c'),
                          isSelected: selected.contains(
                              '${String.fromCharCode(65 + r)}$c'),
                          onTap: () {
                            final seat = '${String.fromCharCode(65 + r)}$c';
                            if (!booked.contains(seat) && canEdit && !saving) {
                              selectSeat(seat);
                            }
                          },
                        ),
                        if (c == 5) const SizedBox(width: 15),
                      ],
                      rowLabel(r),
                    ]),
                ]),
              ),

              gap(25),
              Wrap(alignment: WrapAlignment.center,
                spacing: 15, runSpacing: 10, children: [
                  legend(const Color(0xFF64748B), 'Available'),
                  legend(red, 'Selected'),
                  legend(Colors.orange.shade700, 'Booked'),
                ],
              ),
              gap(25),

              Card(
                color: const Color(0xFF1C1C27),
                child: Column(children: [
                  detail('Previous Seats', b.seats.join(', ')),
                  detail('Selected Seats', selected.join(', ')),
                  detail('Total Tickets', '${b.quantity}'),
                  detail('Total Amount',
                    'LKR ${b.totalPrice.toStringAsFixed(2)}', price: true),
                ]),
              ),
              gap(15),

              if (!canEdit)
                heading('Editing closes 2 hours before showtime.',
                    14, color: Colors.redAccent),

              ElevatedButton(
                onPressed: canEdit && !saving &&
                    selected.length == b.quantity &&
                    !selected.any(booked.contains) ? saveChanges : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(saving ? 'Saving...' : 'Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  void selectSeat(String seat) => setState(() {
    if (selected.contains(seat)) {
      selected.remove(seat);
    } else if (b.quantity == 1) {
      selected..clear()..add(seat);
    } else if (selected.length < b.quantity) {
      selected.add(seat);
    }
  });

  Future<void> saveChanges() async {
    if (!canEdit || saving) return;
    setState(() => saving = true);

    try {
      await service.updateBooking(b.id, List<String>.from(selected));
      if (!mounted) return;
      message('Booking updated successfully');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget gap(double h) => SizedBox(height: h);

  Widget heading(String text, double size,
      {Color? color, bool bold = false}) =>
      Text(text, textAlign: TextAlign.center, style: TextStyle(
        fontSize: size, color: color,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      ));

  Widget rowLabel(int r) => SizedBox(width: 20,
    child: Text(String.fromCharCode(65 + r),
        textAlign: TextAlign.center));

  Widget detail(String title, String value, {bool price = false}) =>
      ListTile(title: Text(title), trailing: Text(value,
        style: price ? const TextStyle(color: Colors.amber,
            fontWeight: FontWeight.bold) : null));

  Widget legend(Color color, String text) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 15, height: 15, decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 5),
        Text(text),
      ]);

  void message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));
}