import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/customer_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("TallyUp"),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings)),
        ],
      ),
      body: Column(
        children: [
          // 1. Summary Card (Static for now)
          const SummaryCard(totalGive: 15400, totalGet: 2300),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("CUSTOMERS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                Icon(Icons.filter_list, size: 20, color: Colors.grey),
              ],
            ),
          ),

          // 2. The Customer List
          Expanded(
            child: ListView.builder(
              itemCount: 5, // We'll mock 5 customers for now
              itemBuilder: (context, index) {
                return const CustomerTile(
                  name: "Rahul Sharma",
                  lastDate: "20 Mar, 2026",
                  balance: -500, // Negative means they owe us (Due)
                );
              },
            ),
          ),
        ],
      ),
      
      // 3. Floating Action Button to Add Customer
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: TallyTheme.primaryBlue,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text("ADD CUSTOMER", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}