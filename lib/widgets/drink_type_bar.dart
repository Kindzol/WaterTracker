import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/water_entry.dart';

class DrinkTypeBar extends StatelessWidget {
  final List<WaterEntry> history;
  final Function(WaterEntry)? onRemoveEntry;
  final Function(WaterEntry)? onAddEntry;

  const DrinkTypeBar({Key? key, required this.history, this.onRemoveEntry, this.onAddEntry}) : super(key: key);

  // Color mapping for drink types (matching drink_selection_dialog.dart)
  final Map<String, Color> drinkColors = const {
    'Water': Colors.blue,
    'Coffee': Colors.brown,
    'Tea': Color(0xFF8B4513),
    'Soda': Colors.red,
    'Juice': Colors.orange,
    'Milk': Colors.grey,
  };

  void _showEditDialog(BuildContext context, String drinkType, double totalAmount) {
    TextEditingController controller = TextEditingController(text: totalAmount.toInt().toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Edit $drinkType Amount',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Current total: ${totalAmount.toInt()} ml',
                style: GoogleFonts.poppins(
                  color: Colors.blue[800],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'New total amount (ml)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue[700]!),
                  ),
                ),
                style: GoogleFonts.poppins(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: Colors.blue[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                double? newAmount = double.tryParse(controller.text);
                if (newAmount != null && newAmount >= 0) {
                  // Calculate difference
                  double difference = newAmount - totalAmount;

                  if (difference != 0) {
                    // Create a new entry with the difference
                    WaterEntry adjustmentEntry = WaterEntry(
                      amount: difference,
                      dateTime: DateTime.now(),
                      drinkType: drinkType,
                      hydrationPercentage: 1.0, // Default for adjustment
                    );

                    // Add the adjustment entry using the callback
                    if (onAddEntry != null) {
                      onAddEntry!(adjustmentEntry);
                    }
                  }

                  Navigator.of(context).pop();

                  // Show a snackbar indicating the change
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$drinkType amount updated to ${newAmount.toInt()} ml',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: Colors.blue[700],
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
                  color: Colors.blue[700],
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
          title: Text(
            'Remove $drinkType?',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          content: Text(
            'This will remove all $drinkType entries (${totalAmount.toInt()} ml total). This action cannot be undone.',
            style: GoogleFonts.poppins(
              color: Colors.blue[800],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: Colors.blue[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                // Find and remove all entries of this drink type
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
    // Calculate totals per drink type
    Map<String, double> drinkTotals = {};
    double totalMl = 0.0;

    for (var entry in history) {
      if (!entry.isReset) {
        drinkTotals[entry.drinkType] = (drinkTotals[entry.drinkType] ?? 0.0) + entry.amount;
        totalMl += entry.amount;
      }
    }

    if (totalMl == 0.0) {
      return Container(); // No data to show
    }

    // Sort drink types by total amount descending
    var sortedDrinks = drinkTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(0.1),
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
              color: Colors.blue[800],
            ),
          ),
          const SizedBox(height: 16),
          // Stacked bar
          Container(
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: Row(
              children: sortedDrinks.map((entry) {
                double percentage = entry.value / totalMl;
                return Expanded(
                  flex: (percentage * 100).toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: drinkColors[entry.key] ?? Colors.grey,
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
          // Legend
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
                      color: drinkColors[entry.key] ?? Colors.grey,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${entry.key}: ${entry.value.toInt()} ml',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.blue[800],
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
                            color: Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit,
                            size: 10,
                            color: Colors.blue[700],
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
                            color: Colors.red.withOpacity(0.1),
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
              color: Colors.blue[900],
            ),
          ),
        ],
      ),
    );
  }
}
