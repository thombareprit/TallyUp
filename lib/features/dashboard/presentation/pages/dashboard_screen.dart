import 'package:flutter/material.dart';
import '../widgets/customer_tile.dart';
import '../widgets/filter_sheet.dart';

class Person {
  final String name;
  final String lastDate;
  final double balance;
  final bool isCustomer;

  Person({
    required this.name, 
    required this.lastDate, 
    required this.balance, 
    required this.isCustomer
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // --- DATA LAYER (MOCK DATABASE) ---
  List<Person> allEntries = [
    Person(name: "Vrushabh", lastDate: "01 Jan, 2026", balance: -5600, isCustomer: true),
    Person(name: "Prit", lastDate: "Today", balance: 0, isCustomer: true),
    Person(name: "Maharashtra Steel", lastDate: "15 Mar, 2026", balance: 12000, isCustomer: false),
    Person(name: "Logistics Co", lastDate: "10 Mar, 2026", balance: -450, isCustomer: false),
  ];

  String selectedSort = "Default"; // Options: Default, Name, Due Amount
  List<String> selectedReminders = []; // Options: Today, Pending, Upcoming

  // --- UI STATE ---
  bool isCustomerTab = true; 
  bool isSearching = false; 
  String searchQuery = "";
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // --- FORMULAS (THE LOGIC ENGINE) ---
  
  // 1. Filter Logic: Search + Tab switching
  List<Person> get displayList {
    // First, filter by Tab (Customer/Supplier) and Search Query
    List<Person> list = allEntries.where((p) {
      final matchesTab = p.isCustomer == isCustomerTab;
      final matchesSearch = p.name.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesTab && matchesSearch;
    }).toList();

    // Second, Apply Sorting
    if (selectedSort == "Name") {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else if (selectedSort == "Due Amount") {
      // Sort by largest debt first
      list.sort((a, b) => b.balance.abs().compareTo(a.balance.abs()));
    }

    return list;
  }

  // 2. Summary Logic: Calculate totals dynamically
  double get totalGave => allEntries.where((p) => p.balance < 0).fold(0, (sum, p) => sum + p.balance.abs());
  double get totalGot => allEntries.where((p) => p.balance > 0).fold(0, (sum, p) => sum + p.balance);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF004D40),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTopSummary(),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F7F6),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: ListView(
                  children: [
                    _buildSlidingTabBar(),
                    _buildNetBalanceCard(),
                    const Divider(height: 1),
                    
                    // The Dynamic List
                    if (displayList.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(50),
                        child: Center(child: Text("No entries found", style: TextStyle(color: Colors.grey))),
                      ),

                    ...displayList.map((person) => CustomerTile(
                      name: person.name, 
                      lastDate: person.lastDate, 
                      balance: person.balance
                    )).toList(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet,
        backgroundColor: const Color(0xFFC8E6C9),
        icon: const Icon(Icons.person_add_alt_1, color: Colors.black),
        label: Text(isCustomerTab ? "Add Customer" : "Add Supplier", 
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // --- MODULAR WIDGET SECTIONS ---

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: isSearching 
        ? TextField(
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(hintText: "Search...", border: InputBorder.none, hintStyle: TextStyle(color: Colors.white60)),
            onChanged: (val) => setState(() => searchQuery = val),
          )
        : const Text("TallyUp", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      actions: [
        IconButton(
          onPressed: () => setState(() {
            isSearching = !isSearching;
            searchQuery = "";
          }), 
          icon: Icon(isSearching ? Icons.close : Icons.search, color: Colors.white)
        ),
      ],
    );
  }

  Widget _buildTopSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _summaryItem("YOU GAVE", "₹${totalGave.toStringAsFixed(0)}", Colors.redAccent.shade100),
          _summaryItem("YOU GOT", "₹${totalGot.toStringAsFixed(0)}", Colors.greenAccent.shade100),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, String amount, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color.withValues(alpha: .7), fontSize: 11, fontWeight: FontWeight.bold)),
        Text(amount, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSlidingTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Container(
            width: 210, height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.grey.withValues(alpha: .1), borderRadius: BorderRadius.circular(30)),
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 250),
                  alignment: isCustomerTab ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    width: 100,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
                  ),
                ),
                Row(
                  children: [
                    _tabLabel("Customer", isCustomerTab, () => setState(() => isCustomerTab = true)),
                    _tabLabel("Supplier", !isCustomerTab, () => setState(() => isCustomerTab = false)),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.filter_list), 
            onPressed: () async {
              // We 'await' the result from the bottom sheet
              final result = await showModalBottomSheet<String>(
                context: context, 
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (c) => const FilterSheet()
              );

              // If the user picked a sort option, update the UI
              if (result != null) {
                setState(() {
                  selectedSort = result;
                });
              }
            }
          ),
        ],
      ),
    );
  }

  Widget _tabLabel(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(child: Text(label, style: TextStyle(color: active ? Colors.green.shade900 : Colors.grey, fontWeight: FontWeight.bold))),
      ),
    );
  }

  Widget _buildNetBalanceCard() {
    double net = displayList.fold(0, (sum, p) => sum + p.balance);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Net Balance", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
          Text("₹${net.abs().toStringAsFixed(0)} ${net < 0 ? '>' : '>'}", 
            style: TextStyle(color: net < 0 ? Colors.red : Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom, 
          left: 20, right: 20, top: 20
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Visual handle at the top
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 20),
            Text(
              "Add New ${isCustomerTab ? 'Customer' : 'Supplier'}", 
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 20),
            
            // Name Input
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: "Full Name",
                prefixIcon: const Icon(Icons.person_outline),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 15),
            
            // RESTORED: Phone Number Input
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "Phone Number (Optional)",
                prefixIcon: const Icon(Icons.phone_outlined),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 25),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_nameController.text.isNotEmpty) {
                    setState(() {
                      allEntries.add(Person(
                        name: _nameController.text,
                        lastDate: "Today",
                        balance: 0,
                        isCustomer: isCustomerTab
                        // Note: In a real app, you'd add 'phone' to the Person class too!
                      ));
                    });
                    // Clear both controllers after saving
                    _nameController.clear();
                    _phoneController.clear();
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF004D40), 
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: const Text("SAVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}