import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class AutoCalculationScreen extends StatefulWidget {
  final Function(double) onGoalCalculated;
  final bool isDarkMode;

  const AutoCalculationScreen({Key? key, required this.onGoalCalculated, required this.isDarkMode})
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

  Color _getBackgroundColor() {
    return widget.isDarkMode ? Color(0xFF121212) : Colors.white;
  }

  Color _getCardColor() {
    return widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white;
  }

  Color _getPrimaryColor() {
    return widget.isDarkMode ? Colors.blue[300]! : Colors.blue[900]!;
  }

  Color _getSecondaryColor() {
    return widget.isDarkMode ? Colors.grey[300]! : Colors.blue[800]!;
  }

  Color _getAccentColor() {
    return widget.isDarkMode ? Colors.blue[400]! : Colors.blue[700]!;
  }

  Color _getContainerColor() {
    return widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.blue[50]!;
  }

  Color _getIconBackgroundColor() {
    return widget.isDarkMode ? Colors.blue[800]!.withOpacity(0.3) : Colors.blue[100]!;
  }

  Color _getTextFieldColor() {
    return widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.blue[50]!.withOpacity(0.3);
  }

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

  Widget _buildInputCard(String title, Widget child) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(widget.isDarkMode ? 0.1 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.1 : 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _getPrimaryColor(),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildStyledTextField({
    required String label,
    required String initialValue,
    required Function(String) onChanged,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: _getSecondaryColor()),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _getAccentColor()),
        ),
        filled: true,
        fillColor: _getTextFieldColor(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: GoogleFonts.poppins(color: _getPrimaryColor()),
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
    );
  }

  Widget _buildStyledDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: _getSecondaryColor()),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _getAccentColor()),
        ),
        filled: true,
        fillColor: _getTextFieldColor(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      style: GoogleFonts.poppins(color: _getPrimaryColor()),
      dropdownColor: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
      items: items.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: GoogleFonts.poppins(
              color: _getPrimaryColor(),
            ),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildStyledCheckbox({
    required String title,
    required bool value,
    required Function(bool?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? _getAccentColor() : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: value ? _getAccentColor() : Colors.grey[400]!,
                width: 2,
              ),
            ),
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.transparent,
              checkColor: Colors.white,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: _getPrimaryColor(),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calculatedGoal = _calculateWaterGoal();

    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header
              _buildAppHeader(),
              
              const SizedBox(height: 24),

              // Calculator Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getContainerColor(),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _getIconBackgroundColor(),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.calculate_outlined,
                        color: _getAccentColor(),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Smart Water Calculator',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _getPrimaryColor(),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Get personalized daily water goal based on your lifestyle',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _getSecondaryColor(),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Personal Information
                    _buildInputCard(
                      'Personal Information',
                      Column(
                        children: [
                          _buildStyledTextField(
                            label: 'Weight (kg)',
                            initialValue: _weight.toString(),
                            onChanged: (value) =>
                                setState(() => _weight = double.tryParse(value) ?? _weight),
                            validator: (value) {
                              if (value == null || value.isEmpty)
                                return 'Please enter weight';
                              double? w = double.tryParse(value);
                              if (w == null || w <= 0) return 'Please enter valid weight';
                              return null;
                            },
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          _buildStyledTextField(
                            label: 'Age',
                            initialValue: _age.toString(),
                            onChanged: (value) =>
                                setState(() => _age = int.tryParse(value) ?? _age),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Please enter age';
                              int? a = int.tryParse(value);
                              if (a == null || a <= 0) return 'Please enter valid age';
                              return null;
                            },
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          _buildStyledDropdown(
                            label: 'Gender',
                            value: _gender,
                            items: ['Male', 'Female'],
                            onChanged: (value) => setState(() => _gender = value!),
                          ),
                        ],
                      ),
                    ),

                    // Lifestyle Factors
                    _buildInputCard(
                      'Lifestyle Factors',
                      Column(
                        children: [
                          _buildStyledDropdown(
                            label: 'Activity Level',
                            value: _activityLevel,
                            items: [
                              'Sedentary',
                              'Light',
                              'Moderate',
                              'Active',
                              'Very Active'
                            ],
                            onChanged: (value) => setState(() => _activityLevel = value!),
                          ),
                          const SizedBox(height: 12),
                          _buildStyledDropdown(
                            label: 'Weather',
                            value: _weather,
                            items: ['Cold', 'Normal', 'Hot', 'Very Hot'],
                            onChanged: (value) => setState(() => _weather = value!),
                          ),
                        ],
                      ),
                    ),

                    // Special Conditions (only for females)
                    if (_gender == 'Female') 
                      _buildInputCard(
                        'Special Conditions',
                        Column(
                          children: [
                            _buildStyledCheckbox(
                              title: 'Are you pregnant?',
                              value: _isPregnant,
                              onChanged: (value) => setState(() => _isPregnant = value!),
                            ),
                            _buildStyledCheckbox(
                              title: 'Are you breastfeeding?',
                              value: _isBreastfeeding,
                              onChanged: (value) => setState(() => _isBreastfeeding = value!),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Result Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.isDarkMode
                        ? [Colors.blue[600]!, Colors.blue[400]!]
                        : [Colors.blue[500]!, Colors.lightBlue[700]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(widget.isDarkMode ? 0.4 : 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Your Recommended Daily Goal',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${calculatedGoal.toInt()} ml',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'This is an estimate based on your inputs. Adjust as needed.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Calculate Button
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(widget.isDarkMode ? 0.3 : 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _saveData();
                      widget.onGoalCalculated(calculatedGoal);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Daily goal set to ${calculatedGoal.toInt()} ml! 💧',
                            style: GoogleFonts.poppins(),
                          ),
                          backgroundColor: widget.isDarkMode ? Colors.blue[600] : Colors.blue[700],
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isDarkMode ? Colors.blue[600] : Colors.blue[600],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Set This Goal',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Auto Calculation',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Personalized water goal calculator 🧮',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: _getSecondaryColor(),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: widget.isDarkMode
                  ? LinearGradient(
                      colors: [Colors.blue[800]!, Colors.blue[600]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [Colors.blue[100]!, Colors.lightBlue[100]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(widget.isDarkMode ? 0.3 : 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.water_drop,
              color: widget.isDarkMode ? Colors.blue[200] : Colors.blue[700],
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}