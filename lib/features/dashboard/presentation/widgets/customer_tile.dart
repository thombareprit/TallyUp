import 'package:flutter/material.dart';
// IMPORT the transaction screen so this file knows it exists
import '../../../../features/transactions/presentation/pages/transactions_screen.dart';

class CustomerTile extends StatelessWidget {
  final String name;
  final String lastDate;
  final double balance;

  const CustomerTile({
    super.key,
    required this.name,
    required this.lastDate,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDue = balance < 0;

    return ListTile(
      onTap: () {
        // --- NAVIGATION LOGIC ---
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionScreen(customerName: name),
          ),
        );
      },
      leading: CircleAvatar(
        backgroundColor: Colors.green.withValues(alpha: .1),
        child: Text(
          name[0],
          style: const TextStyle(
            color: Color(0xFF004D40),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
      subtitle: Text(
        "Last entry: $lastDate",
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            "₹${balance.abs().toStringAsFixed(0)}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDue ? Colors.red : Colors.green,
            ),
          ),
          Text(
            isDue ? "Due" : "Advance",
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
