import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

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
    // Logic to decide color based on balance
    final bool isDue = balance < 0; 
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: TallyTheme.primaryBlue.withValues(alpha: .1),
        child: Text(name[0], style: const TextStyle(color: TallyTheme.primaryBlue)),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("Last entry: $lastDate", style: const TextStyle(fontSize: 12)),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            "₹${balance.abs()}",
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              color: isDue ? TallyTheme.debitRed : TallyTheme.creditGreen,
            ),
          ),
          Text(isDue ? "Due" : "Advance", style: const TextStyle(fontSize: 10)),
        ],
      ),
      onTap: () {
        // This is where the backend dev will navigate to the transaction history
      },
    );
  }
}