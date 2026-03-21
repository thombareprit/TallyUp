import 'package:flutter/material.dart';
import '../pages/dashboard_screen.dart'; // To recognize Person class
import '../../../transactions/presentation/pages/transactions_screen.dart';

class CustomerTile extends StatelessWidget {
  final Person person; // Receive the whole object

  const CustomerTile({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    final bool isDue = person.balance < 0; 
    
    return ListTile(
      onTap: () async {
        // Await the return to refresh the dashboard totals
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionScreen(person: person), 
          ),
        );
        // This triggers a refresh on the Dashboard when you come back
        (context as Element).markNeedsBuild(); 
      },
      leading: CircleAvatar(
        backgroundColor: Colors.green.withValues(alpha: .1),
        child: Text(person.name[0], style: const TextStyle(color: Color(0xFF004D40), fontWeight: FontWeight.bold)),
      ),
      title: Text(person.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("Last entry: ${person.lastDate}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            "₹${person.balance.abs().toStringAsFixed(0)}",
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              color: isDue ? Colors.red : Colors.green,
            ),
          ),
          Text(isDue ? "Due" : "Advance", style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}