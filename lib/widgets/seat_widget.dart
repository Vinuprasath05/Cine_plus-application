import 'package:flutter/material.dart';

class SeatWidget extends StatelessWidget {
  final String seatNumber;
  final bool isSelected;
  final bool isBooked;
  final VoidCallback onTap;

  const SeatWidget({
    super.key,
    required this.seatNumber,
    required this.isSelected,
    required this.isBooked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isBooked
        ? Colors.orange.shade700
        : isSelected
            ? const Color(0xFFE50914)
            : const Color(0xFF64748B);

    return GestureDetector(
      onTap: isBooked ? null : onTap,
      child: Container(
        width: 32,
        height: 36,
        margin: const EdgeInsets.all(3),
        child: Stack(
          children: [
            // Seat back
            Positioned(
              top: 0,
              left: 5,
              right: 5,
              height: 25,
              child: part(color, 7),
            ),

            // Seat cushion
            Positioned(
              bottom: 0,
              left: 5,
              right: 5,
              height: 9,
              child: part(color, 4),
            ),

            // Left armrest
            Positioned(
              left: 0,
              bottom: 0,
              width: 5,
              height: 19,
              child: part(color, 3),
            ),

            // Right armrest
            Positioned(
              right: 0,
              bottom: 0,
              width: 5,
              height: 19,
              child: part(color, 3),
            ),

            // Seat number
            Positioned(
              top: 7,
              left: 0,
              right: 0,
              child: Text(
                seatNumber,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget part(Color color, double radius) => Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}