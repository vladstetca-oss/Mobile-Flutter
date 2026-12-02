import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'services/database_helper.dart';
import 'theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _searchDate = DateTime.now();
  Map<String, dynamic>? _searchResult;
  bool _hasSearched = false;

  // These variables were missing in your version, causing the red errors!
  late Future<List<Map<String, dynamic>>> _allPlansFuture;

  @override
  void initState() {
    super.initState();
    _loadAllPlans();
  }

  void _loadAllPlans() {
    setState(() {
      _allPlansFuture = DatabaseHelper.instance.getAllOrderPlansDescending();
    });
  }

  Future<void> _queryDate() async {
    final dateString = DateFormat('yyyy-MM-dd').format(_searchDate);
    final result = await DatabaseHelper.instance.getOrderPlanByDate(dateString);

    setState(() {
      _searchResult = result;
      _hasSearched = true;
    });
  }

  Future<void> _pickSearchDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _searchDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _searchDate = picked;
        _hasSearched = false; // Reset search state
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order History & Queries")),
      body: Column(
        children: [
          // Section 1: Query by Date
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Search for a Plan on ${DateFormat('yyyy-MM-dd').format(_searchDate)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _pickSearchDate,
                        icon: const Icon(Icons.calendar_month),
                        label: const Text('Pick Date'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _queryDate,
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.sage),
                        child: const Text('Search', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Display Search Result
                if (_hasSearched)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _searchResult != null ? Colors.green[100] : Colors.red[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _searchResult != null
                        ? Text(
                      'Plan Found!\nTotal Cost: \$${_searchResult!['total_cost'].toStringAsFixed(2)}\nTarget: \$${_searchResult!['target_cost'].toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    )
                        : const Text(
                      'No order plan found for this date.',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(thickness: 2),

          // Section 2: List of All Plans (Descending)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'All Saved Plans (Newest First)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _allPlansFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No plans saved yet.'));
                }

                final plans = snapshot.data!;
                return ListView.builder(
                  itemCount: plans.length,
                  itemBuilder: (context, index) {
                    final plan = plans[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: const Icon(Icons.fastfood, color: AppColors.brickRed),
                        title: Text('Date: ${plan['date']}'),
                        subtitle: Text('Total: \$${plan['total_cost'].toStringAsFixed(2)}'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}