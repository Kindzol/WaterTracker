import 'package:intl/intl.dart';

class WaterEntry {
  final double amount;
  final DateTime dateTime;
  final bool isReset;
  
  WaterEntry({
    required this.amount,
    required this.dateTime,
    this.isReset = false,
  });
  
  String toJson() {
    return '${amount.toString()}|${dateTime.toIso8601String()}|$isReset';
  }
  
  factory WaterEntry.fromJson(String json) {
    var parts = json.split('|');
    return WaterEntry(
      amount: double.parse(parts[0]),
      dateTime: DateTime.parse(parts[1]),
      isReset: parts[2] == 'true',
    );
  }
  
  String get formattedDate {
    return DateFormat('MMM dd, yyyy').format(dateTime);
  }
  
  String get formattedTime {
    return DateFormat('HH:mm').format(dateTime);
  }
}