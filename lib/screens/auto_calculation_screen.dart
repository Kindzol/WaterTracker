import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AutoCalculationScreen extends StatefulWidget {
  final Function(double) onGoalCalculated;

  const AutoCalculationScreen({Key? key, required this.onGoalCalculated})
      : super(key: key);

  @override
  _AutoCalculationScreenState createState() => _AutoCalculationScreenState();
}

class _AutoCalculationScreenState extends State<AutoCalculationScreen> {
  final _formKey = GlobalKey<FormState>();
  double _weight = 70.0;
  int _age = 25;
  String _gender = 'Male';
  String _activityLevel = 'Moderate';
  String _weather = 'Normal';
  bool _isPregnant = false;
  bool _isBreastfeeding = false;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _weight = prefs.getDouble('weight') ?? 70.0;
      _age = prefs.getInt('age') ?? 25;
      _gender = prefs.getString('gender') ?? 'Male';
      _activityLevel = prefs.getString('activityLevel') ?? 'Moderate';
      _weather = prefs.getString('weather') ?? 'Normal';
      _isPregnant = prefs.getBool('isPregnant') ?? false;
      _isBreastfeeding = prefs.getBool('isBreastfeeding') ?? false;
    });
  }

  _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble('weight', _weight);
    prefs.setInt('age', _age);
    prefs.setString('gender', _gender);
    prefs.setString('activityLevel', _activityLevel);
    prefs.setString('weather', _weather);
    prefs.setBool('isPregnant', _isPregnant);
    prefs.setBool('isBreastfeeding', _isBreastfeeding);
  }

  double _calculateWaterGoal() {
    // Basic formula: 30ml per kg body weight, adjusted for factors
    double base = _weight * 30;

    // Age adjustment
    if (_age < 30)
      base *= 1.0;
    else if (_age < 50)
      base *= 0.95;
    else
      base *= 0.9;

    // Gender adjustment
    if (_gender == 'Female') base *= 0.9;

    // Pregnancy adjustment (only for females)
    if (_gender == 'Female' && _isPregnant) base += 750;

    // Breastfeeding adjustment (only for females)
    if (_gender == 'Female' && _isBreastfeeding) base += 700;

    // Activity level adjustment
    switch (_activityLevel) {
      case 'Sedentary':
        base *= 0.8;
        break;
      case 'Light':
        base *= 0.9;
        break;
      case 'Moderate':
        base *= 1.0;
        break;
      case 'Active':
        base *= 1.2;
        break;
      case 'Very Active':
        base *= 1.4;
        break;
    }

    // Weather adjustment
    switch (_weather) {
      case 'Cold':
        base *= 0.9;
        break;
      case 'Normal':
        base *= 1.0;
        break;
      case 'Hot':
        base *= 1.2;
        break;
      case 'Very Hot':
        base *= 1.4;
        break;
    }

    return base;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Calculate Your Daily Water Goal',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              SizedBox(height: 20),
              TextFormField(
                initialValue: _weight.toString(),
                decoration: InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Please enter weight';
                  double? w = double.tryParse(value);
                  if (w == null || w <= 0) return 'Please enter valid weight';
                  return null;
                },
                onChanged: (value) =>
                    _weight = double.tryParse(value) ?? _weight,
              ),
              SizedBox(height: 16),
              TextFormField(
                initialValue: _age.toString(),
                decoration: InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter age';
                  int? a = int.tryParse(value);
                  if (a == null || a <= 0) return 'Please enter valid age';
                  return null;
                },
                onChanged: (value) => _age = int.tryParse(value) ?? _age,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                ),
                items: ['Male', 'Female'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _gender = value!),
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _activityLevel,
                decoration: InputDecoration(
                  labelText: 'Activity Level',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Sedentary',
                  'Light',
                  'Moderate',
                  'Active',
                  'Very Active'
                ].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _activityLevel = value!),
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _weather,
                decoration: InputDecoration(
                  labelText: 'Weather',
                  border: OutlineInputBorder(),
                ),
                items:
                    ['Cold', 'Normal', 'Hot', 'Very Hot'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _weather = value!),
              ),
              if (_gender == 'Female') ...[
                SizedBox(height: 16),
                CheckboxListTile(
                  title: Text('Are you pregnant?'),
                  value: _isPregnant,
                  onChanged: (value) => setState(() => _isPregnant = value!),
                ),
                SizedBox(height: 16),
                CheckboxListTile(
                  title: Text('Are you breastfeeding?'),
                  value: _isBreastfeeding,
                  onChanged: (value) =>
                      setState(() => _isBreastfeeding = value!),
                ),
              ],
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    double calculatedGoal = _calculateWaterGoal();
                    _saveData();
                    widget.onGoalCalculated(calculatedGoal);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Calculated goal: ${calculatedGoal.toInt()} ml')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Text('Calculate Goal'),
              ),
              SizedBox(height: 20),
              Card(
                elevation: 5,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Calculated Goal: ${_calculateWaterGoal().toInt()} ml',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'This is an estimate based on your inputs. Adjust as needed.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
