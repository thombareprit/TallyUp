import 'package:flutter/material.dart';

// 1. DATA MODEL FOR ENTRIES
class LedgerEntry {
  final double amount;
  final String time;
  final bool isReceived; // Green = Received, Red = Given
  final String dateHeader;

  LedgerEntry({required this.amount, required this.time, required this.isReceived, required this.dateHeader});
}

class TransactionScreen extends StatefulWidget {
  final String customerName;

  const TransactionScreen({super.key, required this.customerName});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  // 2. MOCK DATA (Your "Database")
  List<LedgerEntry> entries = [
    LedgerEntry(amount: 500, time: "11:01 PM", isReceived: false, dateHeader: "24 Apr 2025"),
    LedgerEntry(amount: 1500, time: "07:49 PM", isReceived: true, dateHeader: "25 Apr 2025"),
  ];

  // 3. FORMULA: Real-time Balance Calculation
  double get currentBalance {
    return entries.fold(0, (sum, entry) => entry.isReceived ? sum + entry.amount : sum - entry.amount);
  }

  @override
  Widget build(BuildContext context) {
    String status = currentBalance < 0 ? "Due" : "Advance";
    Color statusColor = currentBalance < 0 ? Colors.red.shade700 : Colors.green.shade700;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.black)),
        title: Text(widget.customerName, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // THE CHAT LIST
          Expanded(
            child: ListView.builder(
              reverse: true, // Newest at bottom
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[entries.length - 1 - index]; // Adjust for reverse
                return _buildEntryBubble(entry);
              },
            ),
          ),
          
          // THE BOTTOM BALANCE & BUTTONS
          _buildBottomActionArea(status, statusColor),
        ],
      ),
    );
  }

  Widget _buildEntryBubble(LedgerEntry entry) {
    bool isRec = entry.isReceived;
    return Align(
      alignment: isRec ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isRec ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isRec ? Icons.arrow_downward : Icons.arrow_upward, size: 16, color: isRec ? Colors.green : Colors.red),
                const SizedBox(width: 5),
                Text("₹${entry.amount.toStringAsFixed(0)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            Text("${entry.dateHeader} • ${entry.time}", style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionArea(String status, Color color) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Balance $status", style: const TextStyle(fontWeight: FontWeight.bold)),
              Text("₹${currentBalance.abs().toStringAsFixed(0)}", style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _actionBtn("Received", Colors.green, true),
              const SizedBox(width: 10),
              _actionBtn("Given", Colors.red, false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(String label, Color color, bool isReceived) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: color.withValues(alpha: .1), elevation: 0, padding: const EdgeInsets.all(16)),
        onPressed: () => _openNumberPad(isReceived),
        child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // --- THE NAVIGATION & FORMULA LOGIC ---
  void _openNumberPad(bool isRec) async {
    // 1. Navigate to Number Pad and WAIT for the amount
    final double? amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (context) => NumberPadSheet(isReceived: isRec),
    );

    // 2. If amount is returned, update the list
    if (amount != null && amount > 0) {
      setState(() {
        entries.add(LedgerEntry(
          amount: amount,
          time: "10:30 PM",
          isReceived: isRec,
          dateHeader: "Today",
        ));
      });
    }
  }
}

// --- THE CUSTOM NUMBER PAD WIDGET ---
class NumberPadSheet extends StatefulWidget {
  final bool isReceived;
  const NumberPadSheet({super.key, required this.isReceived});

  @override
  State<NumberPadSheet> createState() => _NumberPadSheetState();
}

class _NumberPadSheetState extends State<NumberPadSheet> {
  String input = "0";

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(widget.isReceived ? "Amount Received" : "Amount Given", style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          Text("₹ $input", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: widget.isReceived ? Colors.green : Colors.red)),
          const Spacer(),
          // Number Pad Grid
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            childAspectRatio: 1.5,
            children: ["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", "⌫"].map((key) {
              return TextButton(
                onPressed: () {
                  setState(() {
                    if (key == "⌫") {
                      input = input.length > 1 ? input.substring(0, input.length - 1) : "0";
                    } else {
                      input = input == "0" ? key : input + key;
                    }
                  });
                },
                child: Text(key, style: const TextStyle(fontSize: 24, color: Colors.black)),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: widget.isReceived ? Colors.green : Colors.red),
              onPressed: () => Navigator.pop(context, double.tryParse(input)),
              child: const Text("SAVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}