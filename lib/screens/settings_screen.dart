import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final double dailyGoal;
  final Function(double) onGoalChanged;

  const SettingsScreen(
      {Key? key, required this.dailyGoal, required this.onGoalChanged})
      : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _goal;

  @override
  void initState() {
    super.initState();
    _goal = widget.dailyGoal;
  }

  _updateGoal(double newGoal) {
    setState(() {
      _goal = newGoal;
    });
    widget.onGoalChanged(newGoal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
        backgroundColor: Colors.blue[700],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'App Settings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 5,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Water Goal',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      initialValue: _goal.toInt().toString(),
                      decoration: InputDecoration(
                        labelText: 'Goal (ml)',
                        border: OutlineInputBorder(),
                        suffixText: 'ml',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        double? newGoal = double.tryParse(value);
                        if (newGoal != null && newGoal > 0) {
                          _updateGoal(newGoal);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 5,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text('Water Tracker App v1.0'),
                    Text('Track your daily water intake easily.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
