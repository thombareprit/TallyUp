import 'package:flutter/material.dart';
import '../../../dashboard/presentation/pages/dashboard_screen.dart'; // Import Person class

class LedgerEntry {
  final double amount;
  final String time;
  final bool isReceived; 
  final String dateHeader;

  LedgerEntry({required this.amount, required this.time, required this.isReceived, required this.dateHeader});
}

class TransactionScreen extends StatefulWidget {
  final Person person; // Fixed: Pass the Person object

  const TransactionScreen({super.key, required this.person});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  double get currentBalance {
    return widget.person.history.fold(0, (sum, entry) => 
      entry.isReceived ? sum + entry.amount : sum - entry.amount);
  }

  @override
  Widget build(BuildContext context) {
    String balanceStatus = currentBalance == 0 ? "Settled" : (currentBalance < 0 ? "Due" : "Advance");
    Color balanceColor = currentBalance == 0 ? Colors.grey : (currentBalance < 0 ? Colors.red.shade700 : Colors.green.shade700);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F6),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: widget.person.history.isEmpty 
              ? _buildEmptyState() 
              : _buildTransactionList(),
          ),
          _buildActionBottomBar(balanceStatus, balanceColor),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("No transactions with ${widget.person.name}", style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      title: Text(widget.person.name, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.black)),
    );
  }

  Widget _buildTransactionList() {
    return ListView.separated(
      reverse: true,
      padding: const EdgeInsets.all(20),
      itemCount: widget.person.history.length,
      separatorBuilder: (c, i) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final entry = widget.person.history[widget.person.history.length - 1 - index];
        final bool showDate = index == widget.person.history.length - 1 || 
                             widget.person.history[widget.person.history.length - 2 - index].dateHeader != entry.dateHeader;
        return _buildEntryBubble(entry, showDate);
      },
    );
  }

  Widget _buildEntryBubble(LedgerEntry entry, bool showDateHeader) {
    Color bubbleColor = entry.isReceived ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);
    return Column(
      children: [
        if (showDateHeader) Text(entry.dateHeader, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
        Align(
          alignment: entry.isReceived ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("₹${entry.amount.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text(entry.time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionBottomBar(String status, Color color) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Balance $status"),
              Text("₹${currentBalance.abs().toStringAsFixed(0)}", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: ElevatedButton(onPressed: () => _openNumberPad(true), style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade50), child: const Text("Received", style: TextStyle(color: Colors.green)))),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(onPressed: () => _openNumberPad(false), style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50), child: const Text("Given", style: TextStyle(color: Colors.red)))),
            ],
          )
        ],
      ),
    );
  }

  void _openNumberPad(bool isRec) async {
    final double? amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NumberPadSheet(isReceived: isRec),
    );

    if (amount != null && amount > 0) {
      setState(() {
        widget.person.history.add(LedgerEntry(
          amount: amount,
          time: TimeOfDay.now().format(context),
          isReceived: isRec,
          dateHeader: "Today",
        ));
        widget.person.balance = currentBalance; 
      });
    }
  }
}

// --- NUMBER PAD ---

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
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 20),
          Text(widget.isReceived ? "Amount Received" : "Amount Given", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Text("₹ $input", style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: widget.isReceived ? Colors.green : Colors.red)),
          const Spacer(),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            childAspectRatio: 1.5,
            physics: const NeverScrollableScrollPhysics(),
            children: ["1", "2", "3", "4", "5", "6", "7", "8", "9", ".", "0", "⌫"].map((key) {
              return TextButton(
                onPressed: () {
                  setState(() {
                    if (key == "⌫") {
                      input = input.length > 1 ? input.substring(0, input.length - 1) : "0";
                    } else {
                      input = (input == "0" && key != ".") ? key : input + key;
                    }
                  });
                },
                child: Text(key, style: const TextStyle(fontSize: 26, color: Colors.black87)),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.isReceived ? Colors.green : Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context, double.tryParse(input)),
              child: const Text("SAVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}