import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/showtime.dart';
import '../widgets/seat_widget.dart';
import '../controllers/booking_controller.dart';
import 'digital_ticket_screen.dart';

class SeatSelectionScreen extends StatelessWidget {
  final Movie movie;
  final Showtime showtime;
  final int quantity;

  const SeatSelectionScreen({
    super.key,
    required this.movie,
    required this.showtime,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => BookingController(
      quantity: quantity, movie: movie, showtime: showtime,
    ),
    child: const SeatSelectionView(),
  );
}

class SeatSelectionView extends StatelessWidget {
  const SeatSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final cinema = c.showtime.screen;
    final date = c.showtime.startTime;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Seats')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          heading(c.movie.title, 25, bold: true),
          heading(cinema.name, 18, color: Colors.amber),
          heading('${date.day}/${date.month}/${date.year} | '
              '${TimeOfDay.fromDateTime(date).format(context)}', 14),
          gap(15),
          heading(c.quantity == 1
              ? 'Choose your preferred seat.'
              : 'Choose your ${c.quantity} preferred seats.',
              14, color: Colors.grey),
          gap(25),

          // Responsive cinema layout
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(children: [
              CustomPaint(
                size: Size(cinema.columns * 38.0 + 35, 45),
                painter: CinemaScreenPainter(),
              ),
              heading('S C R E E N', 14, color: Colors.grey),
              gap(25),

              if (!c.seatsLoaded)
                Text(c.errorMessage ?? 'Loading seats...')
              else
                for (int r = 0; r < cinema.rows; r++)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    rowLabel(r),
                    for (int col = 1; col <= cinema.columns; col++) ...[
                      SeatWidget(
                        seatNumber: '${String.fromCharCode(65 + r)}$col',
                        isSelected: c.selectedSeats.contains(
                            '${String.fromCharCode(65 + r)}$col'),
                        isBooked: c.bookedSeats.contains(
                            '${String.fromCharCode(65 + r)}$col'),
                        onTap: () {
                          final error = c.selectSeat(
                              '${String.fromCharCode(65 + r)}$col');
                          if (error != null) message(context, error);
                        },
                      ),
                      if (col == 5) const SizedBox(width: 15),
                    ],
                    rowLabel(r),
                  ]),
            ]),
          ),

          gap(25),
          Wrap(alignment: WrapAlignment.center,
            spacing: 20, runSpacing: 10, children: [
              legend(const Color(0xFF64748B), 'Available'),
              legend(const Color(0xFFE50914), 'Selected'),
              legend(Colors.orange.shade700, 'Booked'),
            ],
          ),
          gap(20),
          const Divider(),

          ListTile(
            title: Text(c.quantity == 1
                ? 'Selected Seat' : 'Selected Seats'),
            subtitle: Text('${c.selectedSeats.length}/${c.quantity} selected'),
            trailing: Text(c.selectedSeatText,
              style: const TextStyle(color: Colors.amber,
                  fontWeight: FontWeight.bold)),
          ),
          gap(15),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE50914),
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 50),
            ),
            onPressed: c.canConfirm ? () async {
              final booking = await c.confirmBooking();
              if (!context.mounted) return;

              if (booking != null) {
                Navigator.pushReplacement(context, MaterialPageRoute(
                  builder: (_) => DigitalTicketScreen(booking: booking),
                ));
              } else {
                message(context, c.errorMessage ?? 'Booking failed.');
              }
            } : null,
            child: Text(c.isLoading ? 'Confirming...' : 'Confirm Booking'),
          ),
        ],
      ),
    );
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

  Widget legend(Color color, String text) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 15, height: 15, decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 5),
        Text(text),
      ]);

  void message(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text)));
}

class CinemaScreenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(Path()
      ..moveTo(5, size.height - 5)
      ..quadraticBezierTo(size.width / 2, -25,
          size.width - 5, size.height - 5), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}