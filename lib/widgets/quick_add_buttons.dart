import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuickAddButtons extends StatelessWidget {
  final Function(double) onAddWater;

  const QuickAddButtons({Key? key, required this.onAddWater}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [250, 500, 1000].map((amount) {
          return ElevatedButton(
            onPressed: () => onAddWater(amount.toDouble()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[100],
              foregroundColor: Colors.blue[800],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            ),
            child: Text(
              '+$amount ml',
              style: GoogleFonts.poppins(),
            ),
          );
        }).toList(),
      ),
    );
  }
}