import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/water_entry.dart';

class DrinkSelectionDialog extends StatefulWidget {
  final Function(WaterEntry) onDrinkSelected;
  final bool isDarkMode;

  const DrinkSelectionDialog({Key? key, required this.onDrinkSelected, required this.isDarkMode})
      : super(key: key);

  @override
  _DrinkSelectionDialogState createState() => _DrinkSelectionDialogState();
}

class _DrinkSelectionDialogState extends State<DrinkSelectionDialog> {
  String selectedDrinkType = 'Water';
  String selectedContainer = 'Glass';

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

  Color _getDrinkColor(String drinkType) {
    switch (drinkType) {
      case 'Water':
        return widget.isDarkMode ? Colors.blue[300]! : Colors.blue;
      case 'Coffee':
        return widget.isDarkMode ? Colors.brown[300]! : Colors.brown;
      case 'Tea':
        return widget.isDarkMode ? Colors.orange[300]! : Color(0xFF8B4513);
      case 'Soda':
        return widget.isDarkMode ? Colors.red[300]! : Colors.red;
      case 'Juice':
        return widget.isDarkMode ? Colors.orange[300]! : Colors.orange;
      case 'Milk':
        return widget.isDarkMode ? Colors.grey[300]! : Colors.grey;
      default:
        return widget.isDarkMode ? Colors.blue[300]! : Colors.blue;
    }
  }

  final Map<String, Map<String, dynamic>> drinkData = {
    'Water': {
      'hydration': 1.0,
      'icon': Icons.water_drop,
      'containers': {
        'Small cup': {'icon': Icons.local_cafe, 'amount': 150.0},
        'Cup': {'icon': Icons.local_cafe, 'amount': 250.0},
        'Glass': {'icon': Icons.local_drink, 'amount': 300.0},
        'Mug': {'icon': Icons.free_breakfast, 'amount': 350.0},
        'Thermos': {'icon': Icons.thermostat, 'amount': 500.0},
        'Bottle': {'icon': Icons.local_bar, 'amount': 600.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
    'Coffee': {
      'hydration': 0.8,
      'icon': Icons.coffee,
      'containers': {
        'Espresso': {'icon': Icons.local_cafe, 'amount': 30.0},
        'Small cup': {'icon': Icons.local_cafe, 'amount': 150.0},
        'Cup': {'icon': Icons.local_cafe, 'amount': 250.0},
        'Mug': {'icon': Icons.free_breakfast, 'amount': 350.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
    'Tea': {
      'hydration': 0.9,
      'icon': Icons.emoji_food_beverage,
      'containers': {
        'Small cup': {'icon': Icons.local_cafe, 'amount': 150.0},
        'Cup': {'icon': Icons.local_cafe, 'amount': 250.0},
        'Mug': {'icon': Icons.free_breakfast, 'amount': 350.0},
        'Teapot': {'icon': Icons.emoji_food_beverage, 'amount': 500.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
    'Soda': {
      'hydration': 0.9,
      'icon': Icons.local_bar,
      'containers': {
        'Can': {'icon': Icons.local_drink, 'amount': 330.0},
        'Glass': {'icon': Icons.local_drink, 'amount': 300.0},
        'Bottle': {'icon': Icons.local_bar, 'amount': 500.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
    'Juice': {
      'hydration': 0.9,
      'icon': Icons.local_drink,
      'containers': {
        'Glass': {'icon': Icons.local_drink, 'amount': 200.0},
        'Bottle': {'icon': Icons.local_bar, 'amount': 500.0},
        'Carton': {'icon': Icons.local_drink, 'amount': 1000.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
    'Milk': {
      'hydration': 1.0,
      'icon': Icons.local_cafe,
      'containers': {
        'Glass': {'icon': Icons.local_drink, 'amount': 250.0},
        'Mug': {'icon': Icons.free_breakfast, 'amount': 350.0},
        'Bottle': {'icon': Icons.local_bar, 'amount': 1000.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
  };

  double customAmount = 0.0;
  TextEditingController customController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Color currentDrinkColor = _getDrinkColor(selectedDrinkType);
    double currentHydration = drinkData[selectedDrinkType]!['hydration'];
    IconData currentDrinkIcon = drinkData[selectedDrinkType]!['icon'];

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 600;
        double dialogWidth = isDesktop ? 562 : MediaQuery.of(context).size.width * 0.95;
        double horizontalPadding = isDesktop ? 40 : 24;
        double verticalPadding = isDesktop ? 32 : 24;

        return Dialog(
          backgroundColor: _getBackgroundColor(),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          insetPadding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 20, vertical: isDesktop ? 40 : 24),
          child: Container(
            width: dialogWidth,
            padding: EdgeInsets.all(horizontalPadding),
            decoration: BoxDecoration(
              color: _getBackgroundColor(),
              borderRadius: BorderRadius.circular(24),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        width: isDesktop ? 56 : 48,
                        height: isDesktop ? 56 : 48,
                        decoration: BoxDecoration(
                          gradient: widget.isDarkMode
                              ? LinearGradient(
                                  colors: [Colors.blue[600]!, Colors.blue[400]!],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : LinearGradient(
                                  colors: [Colors.blue[400]!, Colors.blue[700]!],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.local_drink,
                          color: Colors.white,
                          size: isDesktop ? 28 : 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add Drink',
                              style: GoogleFonts.poppins(
                                fontSize: isDesktop ? 28 : 24,
                                fontWeight: FontWeight.bold,
                                color: _getPrimaryColor(),
                              ),
                            ),
                            Text(
                              'Select your drink type and amount',
                              style: GoogleFonts.poppins(
                                fontSize: isDesktop ? 16 : 14,
                                color: _getSecondaryColor(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Drink Type Selection
                  Text(
                    'Drink Type',
                    style: GoogleFonts.poppins(
                      fontSize: isDesktop ? 20 : 18,
                      fontWeight: FontWeight.bold,
                      color: _getPrimaryColor(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final availableWidth = constraints.maxWidth;
                      final itemWidth = (availableWidth - (isDesktop ? 32 : 24)) / (isDesktop ? 4 : 3);

                      return Wrap(
                        spacing: isDesktop ? 16 : 12,
                        runSpacing: isDesktop ? 16 : 12,
                        children: drinkData.entries.map((entry) {
                          String drinkType = entry.key;
                          Color color = _getDrinkColor(drinkType);
                          double hydration = entry.value['hydration'];
                          IconData icon = entry.value['icon'];
                          bool isSelected = selectedDrinkType == drinkType;

                          return SizedBox(
                            width: itemWidth,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedDrinkType = drinkType;
                                  selectedContainer = drinkData[drinkType]!['containers'].keys.first;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? LinearGradient(
                                          colors: [color.withOpacity(0.8), color],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : LinearGradient(
                                          colors: widget.isDarkMode
                                              ? [Color(0xFF2D2D2D), Color(0xFF3D3D3D)]
                                              : [Colors.grey[50]!, Colors.grey[100]!],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? color.withOpacity(0.5)
                                        : Colors.grey.withOpacity(widget.isDarkMode ? 0.2 : 0.3),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      icon,
                                      color: isSelected ? Colors.white : color,
                                      size: isDesktop ? 28 : 24,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      drinkType,
                                      style: GoogleFonts.poppins(
                                        fontSize: isDesktop ? 14 : 12,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? Colors.white : _getPrimaryColor(),
                                      ),
                                    ),
                                    Text(
                                      '${(hydration * 100).toInt()}%',
                                      style: GoogleFonts.poppins(
                                        fontSize: isDesktop ? 12 : 10,
                                        color: isSelected
                                            ? Colors.white.withOpacity(0.8)
                                            : _getSecondaryColor(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Container Selection
                  Text(
                    'Container Size',
                    style: GoogleFonts.poppins(
                      fontSize: isDesktop ? 20 : 18,
                      fontWeight: FontWeight.bold,
                      color: _getPrimaryColor(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final availableWidth = constraints.maxWidth;
                      final itemWidth = (availableWidth - (isDesktop ? 32 : 24)) / (isDesktop ? 4 : 3);

                      return Wrap(
                        spacing: isDesktop ? 16 : 12,
                        runSpacing: isDesktop ? 16 : 12,
                        children: drinkData[selectedDrinkType]!['containers']
                            .entries
                            .map<Widget>((entry) {
                          String containerName = entry.key;
                          Map<String, dynamic> containerData = entry.value;
                          bool isSelected = selectedContainer == containerName;

                          return SizedBox(
                            width: itemWidth,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedContainer = containerName;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? currentDrinkColor.withOpacity(widget.isDarkMode ? 0.2 : 0.15)
                                      : _getCardColor(),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? currentDrinkColor
                                        : Colors.grey.withOpacity(widget.isDarkMode ? 0.2 : 0.3),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(widget.isDarkMode ? 0.1 : 0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: isDesktop ? 48 : 40,
                                      height: isDesktop ? 48 : 40,
                                      decoration: BoxDecoration(
                                        color: currentDrinkColor.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: currentDrinkColor.withOpacity(widget.isDarkMode ? 0.4 : 0.3),
                                        ),
                                      ),
                                      child: Icon(
                                        containerData['icon'],
                                        color: currentDrinkColor,
                                        size: isDesktop ? 24 : 20,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      containerName,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                        fontSize: isDesktop ? 13 : 11,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: _getPrimaryColor(),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${containerData['amount'].toInt()} ml',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.poppins(
                                        fontSize: isDesktop ? 12 : 10,
                                        color: _getSecondaryColor(),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  if (selectedContainer == 'Custom') ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getContainerColor(),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Custom Amount',
                            style: GoogleFonts.poppins(
                              fontSize: isDesktop ? 18 : 16,
                              fontWeight: FontWeight.bold,
                              color: _getPrimaryColor(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: customController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Enter amount in ml',
                              labelStyle: GoogleFonts.poppins(
                                fontSize: isDesktop ? 16 : 14,
                                fontWeight: FontWeight.w500,
                                color: _getSecondaryColor(),
                              ),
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
                                borderSide: BorderSide(color: currentDrinkColor),
                              ),
                              prefixIcon: Icon(Icons.edit, color: currentDrinkColor),
                              filled: true,
                              fillColor: widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                            ),
                            style: GoogleFonts.poppins(color: _getPrimaryColor()),
                            onChanged: (value) {
                              customAmount = double.tryParse(value) ?? 0.0;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: isDesktop ? 60 : 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.withOpacity(widget.isDarkMode ? 0.2 : 0.3)),
                          ),
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.poppins(
                                fontSize: isDesktop ? 18 : 16,
                                fontWeight: FontWeight.w600,
                                color: _getSecondaryColor(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: isDesktop ? 60 : 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [currentDrinkColor, currentDrinkColor.withOpacity(0.8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: currentDrinkColor.withOpacity(widget.isDarkMode ? 0.4 : 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _addDrink,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Add Drink',
                              style: GoogleFonts.poppins(
                                fontSize: isDesktop ? 18 : 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _addDrink() {
    double amount = selectedContainer == 'Custom'
        ? customAmount
        : drinkData[selectedDrinkType]!['containers'][selectedContainer]
            ['amount'];

    if (amount > 0) {
      WaterEntry entry = WaterEntry(
        amount: amount,
        dateTime: DateTime.now(),
        drinkType: selectedDrinkType,
        hydrationPercentage: drinkData[selectedDrinkType]!['hydration'],
      );

      widget.onDrinkSelected(entry);
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    customController.dispose();
    super.dispose();
  }
}