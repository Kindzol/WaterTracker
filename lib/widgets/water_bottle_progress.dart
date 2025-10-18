import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WaterBottleProgress extends StatelessWidget {
  final double currentWater;
  final double dailyGoal;
  final double progress;
  final AnimationController animationController;

  const WaterBottleProgress({
    Key? key,
    required this.currentWater,
    required this.dailyGoal,
    required this.progress,
    required this.animationController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Daily Goal: ${dailyGoal.toInt()} ml',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          SizedBox(height: 20),
          // Water bottle visualization
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Bottle outline
              Container(
                width: 120,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue[300]!, width: 3),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                ),
              ),
              // Water fill
              AnimatedBuilder(
                animation: animationController,
                builder: (context, child) {
                  return Container(
                    width: 114,
                    height: 194 * progress,
                    margin: EdgeInsets.only(bottom: 3),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.blue[700]!,
                          Colors.blue[400]!,
                        ],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(37),
                        bottomRight: Radius.circular(37),
                        topLeft: Radius.circular(progress > 0.95 ? 7 : 0),
                        topRight: Radius.circular(progress > 0.95 ? 7 : 0),
                      ),
                    ),
                  );
                },
              ),
              // Value label
              Positioned(
                top: 80,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${currentWater.toInt()} ml',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.blue[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.blue[100],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0 ml',
                style: GoogleFonts.poppins(color: Colors.blue[600]),
              ),
              Text(
                '${dailyGoal.toInt()} ml',
                style: GoogleFonts.poppins(color: Colors.blue[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}