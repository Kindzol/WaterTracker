import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/water_entry.dart';

class DrinkSelectionDialog extends StatefulWidget {
  final Function(WaterEntry) onDrinkSelected;

  const DrinkSelectionDialog({Key? key, required this.onDrinkSelected})
      : super(key: key);

  @override
  _DrinkSelectionDialogState createState() => _DrinkSelectionDialogState();
}

class _DrinkSelectionDialogState extends State<DrinkSelectionDialog> {
  String selectedDrinkType = 'Water';
  String selectedContainer = 'Glass';

  final Map<String, Map<String, dynamic>> drinkData = {
    'Water': {
      'hydration': 1.0,
      'color': Colors.blue,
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
      'color': Colors.brown,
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
      'color': Colors.orange,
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
      'color': Colors.red,
      'containers': {
        'Can': {'icon': Icons.local_drink, 'amount': 330.0},
        'Glass': {'icon': Icons.local_drink, 'amount': 300.0},
        'Bottle': {'icon': Icons.local_bar, 'amount': 500.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
    'Juice': {
      'hydration': 0.9,
      'color': Colors.green,
      'containers': {
        'Glass': {'icon': Icons.local_drink, 'amount': 200.0},
        'Bottle': {'icon': Icons.local_bar, 'amount': 500.0},
        'Carton': {'icon': Icons.local_drink, 'amount': 1000.0},
        'Custom': {'icon': Icons.edit, 'amount': 0.0},
      }
    },
    'Milk': {
      'hydration': 1.0,
      'color': Colors.white,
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

  Widget _buildDrinkTypeCard(String drinkType, Color color, double hydration) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.7),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getDrinkIcon(drinkType),
            color: _getIconColor(color),
          ),
        ),
        title: Row(
          children: [
            Text(
              drinkType,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${(hydration * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
            ),
          ],
        ),
        trailing: Radio<String>(
          value: drinkType,
          groupValue: selectedDrinkType,
          onChanged: (value) {
            setState(() {
              selectedDrinkType = value!;
              selectedContainer =
                  drinkData[drinkType]!['containers'].keys.first;
            });
          },
        ),
        onTap: () {
          setState(() {
            selectedDrinkType = drinkType;
            selectedContainer = drinkData[drinkType]!['containers'].keys.first;
          });
        },
      ),
    );
  }

  IconData _getDrinkIcon(String drinkType) {
    switch (drinkType) {
      case 'Water':
        return Icons.water_drop;
      case 'Coffee':
        return Icons.coffee;
      case 'Tea':
        return Icons.emoji_food_beverage;
      case 'Soda':
        return Icons.local_bar;
      case 'Juice':
        return Icons.local_drink;
      case 'Milk':
        return Icons.local_cafe;

      default:
        return Icons.local_drink;
    }
  }

  Color _getIconColor(Color backgroundColor) {
    // Return contrasting color for icon
    return backgroundColor.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;
  }

  Widget _buildContainerButton(String containerName,
      Map<String, dynamic> containerData, Color drinkColor) {
    bool isSelected = selectedContainer == containerName;
    return Card(
      elevation: isSelected ? 4 : 2,
      color: isSelected ? drinkColor.withOpacity(0.2) : Colors.white,
      child: InkWell(
        onTap: () {
          setState(() {
            selectedContainer = containerName;
          });
        },
        child: Container(
          width: 100,
          padding: EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: drinkColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: drinkColor,
                    width: 2,
                  ),
                ),
                child: Icon(
                  containerData['icon'],
                  color: drinkColor,
                  size: 24,
                ),
              ),
              SizedBox(height: 8),
              Text(
                containerName,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              SizedBox(height: 4),
              Text(
                '${containerData['amount'].toInt()} ml',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color currentDrinkColor = drinkData[selectedDrinkType]!['color'];
    double currentHydration = drinkData[selectedDrinkType]!['hydration'];

    return AlertDialog(
      title: Text(
        'Select Drink',
        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drink type selection
            Text(
              'Choose Drink Type:',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 12),
            ...drinkData.entries.map<Widget>((entry) {
              String drinkType = entry.key;
              Color color = entry.value['color'];
              double hydration = entry.value['hydration'];
              return _buildDrinkTypeCard(drinkType, color, hydration);
            }).toList(),

            SizedBox(height: 20),

            // Selected drink info
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: currentDrinkColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: currentDrinkColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getDrinkIcon(selectedDrinkType),
                      color: _getIconColor(currentDrinkColor),
                      size: 18,
                    ),
                  ),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedDrinkType,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Hydration: ${(currentHydration * 100).toInt()}%',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Container selection
            Text(
              'Select Container:',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 12),
            Wrap(
              spacing: 12.0,
              runSpacing: 12.0,
              children: drinkData[selectedDrinkType]!['containers']
                  .entries
                  .map<Widget>((entry) {
                String containerName = entry.key;
                Map<String, dynamic> containerData = entry.value;
                return _buildContainerButton(
                    containerName, containerData, currentDrinkColor);
              }).toList(),
            ),

            if (selectedContainer == 'Custom') ...[
              SizedBox(height: 20),
              TextField(
                controller: customController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Custom Amount (ml)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
                onChanged: (value) {
                  customAmount = double.tryParse(value) ?? 0.0;
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
        ),
        ElevatedButton(
          onPressed: _addDrink,
          style: ElevatedButton.styleFrom(
            backgroundColor: currentDrinkColor,
            foregroundColor: _getIconColor(currentDrinkColor),
          ),
          child: Text('Add Drink'),
        ),
      ],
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
