import 'package:flutter/material.dart';
import '../models/water_entry.dart';
import '../widgets/water_bottle_progress.dart';
import '../widgets/quick_add_buttons.dart';
import '../widgets/day_summary.dart';

class HomeScreen extends StatefulWidget {
  final double currentWater;
  final double dailyGoal;
  final List<WaterEntry> history;
  final Function(double) onAddWater;
  final VoidCallback onReset;

  const HomeScreen({
    Key? key,
    required this.currentWater,
    required this.dailyGoal,
    required this.history,
    required this.onAddWater,
    required this.onReset,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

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
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add Water'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount (ml)',
                  border: OutlineInputBorder(),
                  suffixText: 'ml',
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [100, 250, 500].map((amount) {
                  return ElevatedButton(
                    onPressed: () {
                      controller.text = amount.toString();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[100],
                      foregroundColor: Colors.blue[800],
                      shape: CircleBorder(),
                      padding: EdgeInsets.all(15),
                    ),
                    child: Text('$amount'),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  double amount = double.tryParse(controller.text) ?? 0.0;
                  if (amount > 0) {
                    widget.onAddWater(amount);
                    Navigator.of(context).pop();
                  }
                }
              },
              child: Text('Add'),
            ),
          ],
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
      appBar: AppBar(
        title: Text('Add Water'),
        backgroundColor: Colors.blue[700],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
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
