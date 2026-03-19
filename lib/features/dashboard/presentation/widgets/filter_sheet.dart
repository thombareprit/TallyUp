import 'package:flutter/material.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  int _selectedCategoryIndex = 0; // 0 for 'Sort By', 1 for 'Reminder Date'
  String _selectedSort = 'Default';

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // 1. Header
          _buildHeader(context),
          const Divider(height: 1),

          // 2. Content Area (Tabs on left, Options on right)
          Expanded(
            child: Row(
              children: [
                // Left Side Navigation
                _buildLeftSidebar(),
                // Right Side Options
                Expanded(child: _buildOptionsList()),
              ],
            ),
          ),

          // 3. Footer Buttons
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Filter", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
        ],
      ),
    );
  }

  Widget _buildLeftSidebar() {
    return Container(
      width: 120,
      color: const Color(0xFFF1F7F6), // Very light teal background
      child: Column(
        children: [
          _categoryTab("Sort By", 0),
          _categoryTab("Reminder Date", 1),
        ],
      ),
    );
  }

  Widget _categoryTab(String title, int index) {
    bool isSelected = _selectedCategoryIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategoryIndex = index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          border: isSelected ? const Border(left: BorderSide(color: Colors.green, width: 4)) : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.green : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildOptionsList() {
    if (_selectedCategoryIndex == 0) {
      return ListView(
        children: ["Default", "Last Payment", "Latest Activity", "Due Amount", "Name", "Defaulters"]
            .map((option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: _selectedSort, // If this still shows a warning, it's just a 'hint', it will still run.
                  activeColor: Colors.green,
                  onChanged: (val) => setState(() => _selectedSort = val!),
                ))
            .toList(),
      );
    } else {
      return ListView(
        children: ["Today", "Pending", "Upcoming"]
            .map((option) => CheckboxListTile(
                  title: Text(option),
                  value: false, 
                  activeColor: Colors.green,
                  onChanged: (val) {},
                  // FIX: Changed 'controlType' to 'controlAffinity'
                  controlAffinity: ListTileControlAffinity.trailing, 
                ))
            .toList(),
      );
    }
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.green),
                shape: const StadiumBorder(),
              ),
              child: const Text("Clear", style: TextStyle(color: Colors.green)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: // Inside _buildFooter in filter_sheet.dart
            ElevatedButton(
              onPressed: () {
                // Navigator.pop sends 'selectedSort' back to the 'await' call above
                Navigator.pop(context, _selectedSort); 
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: const StadiumBorder()),
              child: const Text("Apply", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}