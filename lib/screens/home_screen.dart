import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/water_entry.dart';
import '../widgets/water_bottle_progress.dart';
import '../widgets/quick_add_buttons.dart';
import '../widgets/day_summary.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  double _currentWater = 0.0;
  double _dailyGoal = 2000.0;
  List<WaterEntry> _history = [];

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _loadData();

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

  _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentWater = prefs.getDouble('currentWater') ?? 0.0;
      _dailyGoal = prefs.getDouble('dailyGoal') ?? 2000.0;

      final historyJson = prefs.getStringList('waterHistory') ?? [];
      _history =
          historyJson.map((entry) => WaterEntry.fromJson(entry)).toList();
    });
  }

  _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble('currentWater', _currentWater);
    prefs.setDouble('dailyGoal', _dailyGoal);

    final historyJson = _history.map((entry) => entry.toJson()).toList();
    prefs.setStringList('waterHistory', historyJson);
  }

  _addWater(double amount) {
    setState(() {
      _currentWater += amount;
      _history.add(WaterEntry(amount: amount, dateTime: DateTime.now()));
      _animationController.reset();
      _animationController.forward();
    });
    _saveData();
  }

  _setDailyGoal(double newGoal) {
    setState(() {
      _dailyGoal = newGoal;
    });
    _saveData();
  }

  _resetDaily() {
    setState(() {
      _currentWater = 0.0;
      _history.add(
          WaterEntry(amount: 0.0, dateTime: DateTime.now(), isReset: true));
    });
    _saveData();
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
                    _addWater(amount);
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

  _showSettingsDialog() {
    TextEditingController controller =
        TextEditingController(text: _dailyGoal.toInt().toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Daily Goal (ml):'),
              SizedBox(height: 10),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  suffixText: 'ml',
                ),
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
                double newGoal = double.tryParse(controller.text) ?? _dailyGoal;
                if (newGoal > 0) {
                  _setDailyGoal(newGoal);
                  Navigator.of(context).pop();
                }
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = _currentWater / _dailyGoal;
    if (progress > 1.0) progress = 1.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Water Tracker'),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: _showSettingsDialog,
          ),
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => HistoryScreen(history: _history)),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Progress visualization
            WaterBottleProgress(
              currentWater: _currentWater,
              dailyGoal: _dailyGoal,
              progress: progress,
              animationController: _animationController,
            ),

            SizedBox(height: 20),

            // Quick add buttons
            QuickAddButtons(onAddWater: _addWater),

            SizedBox(height: 20),

            // Main add water button
            _buildMainAddButton(),

            SizedBox(height: 20),

            // Day summary
            DaySummary(
              currentWater: _currentWater,
              dailyGoal: _dailyGoal,
              onReset: _resetDaily,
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
