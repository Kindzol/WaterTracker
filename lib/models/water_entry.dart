import 'package:intl/intl.dart';

class WaterEntry {
  final double amount;
  final DateTime dateTime;
  final bool isReset;
  final String drinkType;
  final double hydrationPercentage;

  WaterEntry({
    required this.amount,
    required this.dateTime,
    this.isReset = false,
    this.drinkType = 'Water',
    this.hydrationPercentage = 1.0,
  });

  String toJson() {
    return '${amount.toString()}|${dateTime.toIso8601String()}|$isReset|$drinkType|$hydrationPercentage';
  }

  factory WaterEntry.fromJson(String json) {
    var parts = json.split('|');
    return WaterEntry(
      amount: double.parse(parts[0]),
      dateTime: DateTime.parse(parts[1]),
      isReset: parts[2] == 'true',
      drinkType: parts.length > 3 ? parts[3] : 'Water',
      hydrationPercentage: parts.length > 4 ? double.parse(parts[4]) : 1.0,
    );
  }

  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  String get formattedTime {
    return DateFormat('HH:mm').format(dateTime);
  }
}
