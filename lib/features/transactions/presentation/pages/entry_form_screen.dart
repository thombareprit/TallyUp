import 'package:flutter/material.dart';

class EntryFormScreen extends StatefulWidget {
  final bool isReceived;
  final String name;

  const EntryFormScreen({super.key, required this.isReceived, required this.name});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  String amount = "0";

  void _updateAmount(String value) {
    setState(() {
      if (amount == "0") {
        amount = value;
      } else {
        amount += value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Color themeColor = widget.isReceived ? Colors.green.shade700 : Colors.red.shade700;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Adding to ${widget.name}", style: const TextStyle(color: Colors.black)),
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: Colors.black)),
      ),
      body: Column(
        children: [
          const Spacer(),
          // The Big Amount Display
          Text(
            "₹ $amount",
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: themeColor),
          ),
          const SizedBox(height: 10),
          Text(widget.isReceived ? "Amount Received" : "Amount Given", style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          
          // Custom Number Pad (Simple GridView)
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              children: [
                _buildNumRow(["1", "2", "3"]),
                _buildNumRow(["4", "5", "6"]),
                _buildNumRow(["7", "8", "9"]),
                _buildNumRow([".", "0", "⌫"]),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, double.parse(amount)),
                    style: ElevatedButton.styleFrom(backgroundColor: themeColor, shape: const StadiumBorder()),
                    child: const Text("SAVE", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((key) => TextButton(
        onPressed: () {
          if (key == "⌫") {
            setState(() => amount = amount.length > 1 ? amount.substring(0, amount.length - 1) : "0");
          } else {
            _updateAmount(key);
          }
        },
        child: Text(key, style: const TextStyle(fontSize: 24, color: Colors.black87)),
      )).toList(),
    );
  }
}