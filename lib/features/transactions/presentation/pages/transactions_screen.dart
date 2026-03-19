import 'package:flutter/material.dart';

// --- DATA MODEL FOR A LEDGER ENTRY ---
class LedgerEntry {
  final double amount;
  final String time;
  final bool isReceived; // True = Received (Green/Down Arrow), False = Given (Red/Up Arrow)
  final String dateHeader; // e.g., '24 Apr 2025' or 'Today'

  LedgerEntry({required this.amount, required this.time, required this.isReceived, required this.dateHeader});
}

class TransactionScreen extends StatefulWidget {
  final String customerName;

  const TransactionScreen({super.key, required this.customerName});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  // --- MOCK DATABASE (LOCAL LIST) ---
  List<LedgerEntry> entries = [
    LedgerEntry(amount: 500, time: "11:01 PM", isReceived: false, dateHeader: "24 Apr 2025"),
    LedgerEntry(amount: 350, time: "11:03 PM", isReceived: true, dateHeader: "24 Apr 2025"),
    LedgerEntry(amount: 1500, time: "07:49 PM", isReceived: true, dateHeader: "25 Apr 2025"),
    LedgerEntry(amount: 2508, time: "10:15 PM", isReceived: true, dateHeader: "Today"),
  ];

  // --- LOGIC: CALCULATION ---
  // Calculates net balance from the local entries list
  double get currentBalance {
    return entries.fold(0, (sum, entry) => entry.isReceived ? sum + entry.amount : sum - entry.amount);
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic status text based on balance
    String balanceStatus = currentBalance < 0 ? "Due" : "Advance";
    Color balanceColor = currentBalance < 0 ? const Color(0xFFC62828) : const Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F6), // Very light greenish background tinted grey
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // 1. THE CHAT WINDOW (Dynamic List)
          Expanded(child: _buildTransactionList()),

          // 2. THE STICKY BOTTOM BAR (Action Buttons)
          _buildActionBottomBar(balanceStatus, balanceColor),
        ],
      ),
    );
  }

  // --- BUILDER METHODS ---

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      iconTheme: const IconThemeData(color: Colors.black54),
      leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
      title: Text(widget.customerName, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.picture_as_pdf, color: Colors.blueGrey)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.phone_outlined, color: Colors.blueGrey)),
        const SizedBox(width: 5),
      ],
    );
  }

  Widget _buildTransactionList() {
    return ListView.separated(
      reverse: true, // IMPORTANT: Newest entries show up at the bottom
      padding: const EdgeInsets.all(20),
      itemCount: entries.length,
      separatorBuilder: (c, i) => const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final showDate = index == entries.length - 1 || entries[index + 1].dateHeader != entry.dateHeader;
        
        return _buildEntryBubble(entry, showDate);
      },
    );
  }

  Widget _buildEntryBubble(LedgerEntry entry, bool showDateHeader) {
    Color bubbleColor = entry.isReceived ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE); // Light Green vs Light Red
    IconData arrowIcon = entry.isReceived ? Icons.arrow_downward : Icons.arrow_upward;
    Color arrowColor = entry.isReceived ? Colors.green.shade800 : Colors.red.shade800;

    return Column(
      children: [
        if (showDateHeader) _buildDateHeader(entry.dateHeader),
        if (showDateHeader) const SizedBox(height: 15),
        
        Row(
          mainAxisAlignment: entry.isReceived ? MainAxisAlignment.start : MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                  Icon(arrowIcon, size: 20, color: arrowColor),
                  const SizedBox(width: 8),
                  Text("₹${entry.amount.toStringAsFixed(0)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  Text(entry.time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(width: 5),
                  const Icon(Icons.check, size: 14, color: Colors.black26),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateHeader(String text) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(color: const Color(0xFFC0D6D3), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildActionBottomBar(String balanceStatus, Color balanceColor) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))]),
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Column(
        children: [
          _buildBalanceSummaryLine(balanceStatus, balanceColor),
          const Divider(thickness: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 10),
          _buildReceiveGivenButtons(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildBalanceSummaryLine(String status, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Balance $status", style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500)),
          Text("₹${currentBalance.abs().toStringAsFixed(0)} >", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildReceiveGivenButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _dynamicActionButton("Received", Icons.arrow_downward, const Color(0xFFE8F5E9), const Color(0xFF2E7D32), () => _addEntry(received: true)),
          const SizedBox(width: 16),
          _dynamicActionButton("Given", Icons.arrow_upward, const Color(0xFFFFEBEE), const Color(0xFFC62828), () => _addEntry(received: false)),
        ],
      ),
    );
  }

  Widget _dynamicActionButton(String label, IconData icon, Color bgColor, Color textColor, VoidCallback onTap) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap, // FIX: Calls the formula below
        icon: Icon(icon, color: textColor),
        label: Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
        style: OutlinedButton.styleFrom(
          backgroundColor: bgColor,
          side: const BorderSide(color: Colors.transparent),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  // --- ACTIONS (FORMULAS) ---

  void _addEntry({required bool received}) {
    // 1. Point 5: Add entry logic without server or db
    setState(() {
      entries.add(LedgerEntry(
        amount: 250, // Point 4: Write the formulas and all (Mock Value)
        time: "Now", // This would be TimeOfDay.now()
        isReceived: received, // Point 3: smootly logic handler
        dateHeader: "Today",
      ));
    });
    // Scroll to the new entry automatically (reverse list logic handles this)
  }
}