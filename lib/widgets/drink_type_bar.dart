import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/water_entry.dart';

class DrinkTypeBar extends StatelessWidget {
  final List<WaterEntry> history;
  final Function(WaterEntry)? onRemoveEntry;
  final Function(WaterEntry)? onAddEntry;
  final bool isDarkMode;

  const DrinkTypeBar({Key? key, required this.history, this.onRemoveEntry, this.onAddEntry, required this.isDarkMode}) : super(key: key);

  Color _getBackgroundColor() {
    return isDarkMode ? Color(0xFF121212) : Colors.white;
  }

  Color _getCardColor() {
    return isDarkMode ? Color(0xFF1E1E1E) : Colors.white;
  }

  Color _getPrimaryColor() {
    return isDarkMode ? Colors.blue[300]! : Colors.blue[900]!;
  }

  Color _getSecondaryColor() {
    return isDarkMode ? Colors.grey[300]! : Colors.blue[800]!;
  }

  Color _getAccentColor() {
    return isDarkMode ? Colors.blue[400]! : Colors.blue[700]!;
  }

  Color _getDrinkColor(String drinkType) {
    switch (drinkType) {
      case 'Water':
        return isDarkMode ? Colors.blue[300]! : Colors.blue;
      case 'Coffee':
        return isDarkMode ? Colors.brown[300]! : Colors.brown;
      case 'Tea':
        return isDarkMode ? Colors.orange[300]! : Color(0xFF8B4513);
      case 'Soda':
        return isDarkMode ? Colors.red[300]! : Colors.red;
      case 'Juice':
        return isDarkMode ? Colors.orange[300]! : Colors.orange;
      case 'Milk':
        return isDarkMode ? Colors.grey[300]! : Colors.grey;
      default:
        return isDarkMode ? Colors.blue[300]! : Colors.blue;
    }
  }

  void _showEditDialog(BuildContext context, String drinkType, double totalAmount) {
    TextEditingController controller = TextEditingController(text: totalAmount.toInt().toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          title: Text(
            'Edit $drinkType Amount',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: _getPrimaryColor(),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Current total: ${totalAmount.toInt()} ml',
                style: GoogleFonts.poppins(
                  color: _getSecondaryColor(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'New total amount (ml)',
                  labelStyle: GoogleFonts.poppins(color: _getSecondaryColor()),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue.withOpacity(isDarkMode ? 0.2 : 0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue.withOpacity(isDarkMode ? 0.2 : 0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: _getAccentColor()),
                  ),
                  filled: true,
                  fillColor: isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                ),
                style: GoogleFonts.poppins(color: _getPrimaryColor()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: _getSecondaryColor(),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                double? newAmount = double.tryParse(controller.text);
                if (newAmount != null && newAmount >= 0) {
                  double difference = newAmount - totalAmount;

                  if (difference != 0) {
                    WaterEntry adjustmentEntry = WaterEntry(
                      amount: difference,
                      dateTime: DateTime.now(),
                      drinkType: drinkType,
                      hydrationPercentage: 1.0,
                    );

                    if (onAddEntry != null) {
                      onAddEntry!(adjustmentEntry);
                    }
                  }

                  Navigator.of(context).pop();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$drinkType amount updated to ${newAmount.toInt()} ml',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: _getAccentColor(),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Please enter a valid amount',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
              },
              child: Text(
                'Update',
                style: GoogleFonts.poppins(
                  color: _getAccentColor(),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showRemoveDialog(BuildContext context, String drinkType, double totalAmount) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          title: Text(
            'Remove $drinkType?',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: _getPrimaryColor(),
            ),
          ),
          content: Text(
            'This will remove all $drinkType entries (${totalAmount.toInt()} ml total). This action cannot be undone.',
            style: GoogleFonts.poppins(
              color: _getSecondaryColor(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: _getSecondaryColor(),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                List<WaterEntry> entriesToRemove = history.where((entry) =>
                  entry.drinkType == drinkType && !entry.isReset).toList();
                for (var entry in entriesToRemove) {
                  onRemoveEntry!(entry);
                }
                Navigator.of(context).pop();
              },
              child: Text(
                'Remove',
                style: GoogleFonts.poppins(
                  color: Colors.red[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Map<String, double> drinkTotals = {};
    double totalMl = 0.0;

    for (var entry in history) {
      if (!entry.isReset) {
        drinkTotals[entry.drinkType] = (drinkTotals[entry.drinkType] ?? 0.0) + entry.amount;
        totalMl += entry.amount;
      }
    }

    if (totalMl == 0.0) {
      return Container();
    }

    var sortedDrinks = drinkTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(isDarkMode ? 0.1 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(isDarkMode ? 0.1 : 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Drink Breakdown',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _getPrimaryColor(),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.withOpacity(isDarkMode ? 0.2 : 0.3)),
            ),
            child: Row(
              children: sortedDrinks.map((entry) {
                double percentage = entry.value / totalMl;
                return Expanded(
                  flex: (percentage * 100).toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getDrinkColor(entry.key),
                      borderRadius: percentage == 1.0
                          ? BorderRadius.circular(10)
                          : BorderRadius.only(
                              topLeft: sortedDrinks.first == entry ? Radius.circular(10) : Radius.zero,
                              bottomLeft: sortedDrinks.first == entry ? Radius.circular(10) : Radius.zero,
                              topRight: sortedDrinks.last == entry ? Radius.circular(10) : Radius.zero,
                              bottomRight: sortedDrinks.last == entry ? Radius.circular(10) : Radius.zero,
                            ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: sortedDrinks.map((entry) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getDrinkColor(entry.key),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${entry.key}: ${entry.value.toInt()} ml',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: _getPrimaryColor(),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (onRemoveEntry != null) {
                            _showEditDialog(context, entry.key, entry.value);
                          }
                        },
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(isDarkMode ? 0.2 : 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit,
                            size: 10,
                            color: _getAccentColor(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      GestureDetector(
                        onTap: () {
                          if (onRemoveEntry != null) {
                            _showRemoveDialog(context, entry.key, entry.value);
                          }
                        },
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(isDarkMode ? 0.2 : 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 10,
                            color: Colors.red[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(
            'Total: ${totalMl.toInt()} ml',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _getPrimaryColor(),
            ),
          ),
        ],
      ),
    );
  }
}