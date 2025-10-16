import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/water_entry.dart';

class HistoryScreen extends StatelessWidget {
  final List<WaterEntry> history;
  
  HistoryScreen({required this.history});
  
  @override
  Widget build(BuildContext context) {
    // Group entries by day
    Map<String, double> dailyTotals = {};
    
    for (var entry in history) {
      String date = DateFormat('yyyy-MM-dd').format(entry.dateTime);
      if (!dailyTotals.containsKey(date)) {
        dailyTotals[date] = 0.0;
      }
      dailyTotals[date] = dailyTotals[date]! + entry.amount;
    }
    
    // Convert to list and sort by date (newest first)
    var sortedEntries = dailyTotals.entries.toList();
    sortedEntries.sort((a, b) => b.key.compareTo(a.key));
    
    return Scaffold(
      appBar: AppBar(
        title: Text('History'),
        backgroundColor: Colors.blue[700],
      ),
      body: sortedEntries.isEmpty
          ? Center(
              child: Text(
                'No history yet',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: sortedEntries.length,
              itemBuilder: (context, index) {
                var entry = sortedEntries[index];
                DateTime date = DateTime.parse(entry.key);
                String formattedDate = DateFormat('MMM dd, yyyy').format(date);
                
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.1),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                      Text(
                        '${entry.value.toInt()} ml',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.blue[600],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}