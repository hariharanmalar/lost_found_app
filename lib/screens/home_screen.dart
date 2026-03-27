import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../models/item_model.dart';
import '../services/firestore_service.dart';
import 'report_item_screen.dart';
import 'item_details_screen.dart';
import 'profile_screen.dart';
import 'auth_screen.dart';
import 'map_view_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String _searchQuery = '';
  String _selectedType = 'all';
  DateTime? _selectedDate;
  final TextEditingController _searchController = TextEditingController();

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filter Items', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              const Text('Item Type'),
              Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedType == 'all',
                    onSelected: (val) => setState(() => setModalState(() => _selectedType = 'all')),
                  ),
                  const SizedBox(width: 10),
                  FilterChip(
                    label: const Text('Lost'),
                    selected: _selectedType == 'lost',
                    onSelected: (val) => setState(() => setModalState(() => _selectedType = 'lost')),
                  ),
                  const SizedBox(width: 10),
                  FilterChip(
                    label: const Text('Found'),
                    selected: _selectedType == 'found',
                    onSelected: (val) => setState(() => setModalState(() => _selectedType = 'found')),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Date'),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_selectedDate == null ? 'Select Date' : DateFormat('yyyy-MM-dd').format(_selectedDate!)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => setModalState(() => _selectedDate = date));
                  }
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedType = 'all';
                      _selectedDate = null;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Reset Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find It!', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MapViewScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ReportItemScreen(type: 'lost'),
                          ),
                        ),
                        icon: const Icon(Icons.search),
                        label: const Text('Report Lost'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ReportItemScreen(type: 'found'),
                          ),
                        ),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Report Found'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search items or locations...',
                          prefixIcon: const Icon(Icons.search, color: Colors.blue),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty 
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        ),
                        onChanged: (val) {
                          setState(() => _searchQuery = val.toLowerCase());
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      icon: Icon(Icons.tune, color: (_selectedType != 'all' || _selectedDate != null) ? Colors.blue : Colors.grey),
                      onPressed: _showFilterDialog,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ItemsList(
              searchQuery: _searchQuery,
              selectedType: _selectedType,
              selectedDate: _selectedDate,
            ),
          ),
        ],
      ),
    );
  }
}

class ItemsList extends StatelessWidget {
  final String searchQuery;
  final String selectedType;
  final DateTime? selectedDate;

  const ItemsList({
    super.key, 
    required this.searchQuery,
    required this.selectedType,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return StreamBuilder<List<ItemModel>>(
      stream: firestoreService.items,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        var items = snapshot.data ?? [];
        
        // Filter by Type
        if (selectedType != 'all') {
          items = items.where((item) => item.type == selectedType).toList();
        }

        // Filter by Date
        if (selectedDate != null) {
          items = items.where((item) => 
            item.date.year == selectedDate!.year &&
            item.date.month == selectedDate!.month &&
            item.date.day == selectedDate!.day
          ).toList();
        }

        // Filter by Keyword (Name, Location, AI labels)
        if (searchQuery.isNotEmpty) {
          items = items.where((item) {
            bool matchesName = item.name.toLowerCase().contains(searchQuery);
            bool matchesLocation = item.location.toLowerCase().contains(searchQuery);
            bool matchesLabels = item.labels.any((l) => l.toLowerCase().contains(searchQuery));
            return matchesName || matchesLocation || matchesLabels;
          }).toList();
        }

        if (items.isEmpty) return const Center(child: Text('No items found.'));

        return ListView.builder(
          itemCount: items.length,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 70,
                    height: 70,
                    color: Colors.grey[100],
                    child: item.imageUrl.isNotEmpty
                        ? Image.memory(
                            base64Decode(item.imageUrl), 
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                          )
                        : const Icon(Icons.image_outlined, size: 30, color: Colors.grey),
                  ),
                ),
                title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item.type.toUpperCase()} • ${item.location}'),
                    Text(DateFormat('MMM dd, yyyy').format(item.date), style: const TextStyle(fontSize: 12)),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ItemDetailsScreen(item: item),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
