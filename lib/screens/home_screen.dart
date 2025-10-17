import 'package:flutter/material.dart';
import '../models/water_entry.dart';
import '../widgets/water_bottle_progress.dart';
import '../widgets/quick_add_buttons.dart';
import '../widgets/day_summary.dart';
import '../widgets/drink_selection_dialog.dart';

class HomeScreen extends StatefulWidget {
  final double currentWater;
  final double dailyGoal;
  final List<WaterEntry> history;
  final Function(double) onAddWater;
  final Function(WaterEntry) onAddDrinkEntry;
  final VoidCallback onReset;

  const HomeScreen({
    Key? key,
    required this.currentWater,
    required this.dailyGoal,
    required this.history,
    required this.onAddWater,
    required this.onAddDrinkEntry,
    required this.onReset,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  final List<String> _dailyTips = [
    "Stay hydrated to boost your energy levels throughout the day!",
    "Drinking water helps maintain healthy skin and reduces dryness.",
    "Proper hydration improves brain function and concentration.",
    "Water aids in digestion and prevents constipation.",
    "Hydration is key for regulating body temperature.",
    "Drinking enough water can help control calories and reduce overeating.",
    "Water supports joint health and reduces the risk of injury.",
  ];

  String _getDailyTip() {
    DateTime now = DateTime.now();
    int dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    return _dailyTips[dayOfYear % _dailyTips.length];
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  _showAddWaterDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return DrinkSelectionDialog(
          onDrinkSelected: (entry) {
            widget.onAddDrinkEntry(entry);
            setState(() {
              _animationController.reset();
              _animationController.forward();
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = widget.currentWater / widget.dailyGoal;
    if (progress > 1.0) progress = 1.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Daily Health Tip Box
            Container(
              margin: EdgeInsets.all(20),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.1),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb,
                    color: Colors.blue[700],
                    size: 30,
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Health Tip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          _getDailyTip(),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Progress visualization
            WaterBottleProgress(
              currentWater: widget.currentWater,
              dailyGoal: widget.dailyGoal,
              progress: progress,
              animationController: _animationController,
            ),

            SizedBox(height: 20),

            // Quick add buttons
            QuickAddButtons(onAddWater: widget.onAddWater),

            SizedBox(height: 20),

            // Main add water button
            _buildMainAddButton(),

            SizedBox(height: 20),

            // Day summary
            DaySummary(
              currentWater: widget.currentWater,
              dailyGoal: widget.dailyGoal,
              onReset: widget.onReset,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainAddButton() {
    return Column(
      children: [
        Container(
          width: 150,
          height: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ripple animation
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Container(
                    width: 120 + (_animationController.value * 30),
                    height: 120 + (_animationController.value * 30),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                  );
                },
              ),
              // Main button
              ElevatedButton(
                onPressed: _showAddWaterDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: CircleBorder(),
                  padding: EdgeInsets.all(30),
                  elevation: 10,
                ),
                child: Icon(
                  Icons.add,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        Text(
          'ADD WATER',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
      ],
    );
  }
}
