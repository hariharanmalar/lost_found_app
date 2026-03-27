import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:geolocator/geolocator.dart';
import '../models/item_model.dart';
import '../services/firestore_service.dart';
import 'package:intl/intl.dart';
import 'item_details_screen.dart';

class ReportItemScreen extends StatefulWidget {
  final String type; // 'lost' or 'found'
  const ReportItemScreen({super.key, required this.type});

  @override
  State<ReportItemScreen> createState() => _ReportItemScreenState();
}

class _ReportItemScreenState extends State<ReportItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _reporterNameController = TextEditingController();
  
  String phone = '';
  double? latitude;
  double? longitude;
  DateTime selectedDate = DateTime.now();
  File? _imageFile;
  String _base64Image = '';
  List<String> _labels = [];
  bool loading = false;

  late ImageLabeler _imageLabeler;

  @override
  void initState() {
    super.initState();
    _imageLabeler = ImageLabeler(options: ImageLabelerOptions());
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _reporterNameController.text = user.displayName ?? '';
    }
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  @override
  void dispose() {
    _imageLabeler.close();
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _reporterNameController.dispose();
    super.dispose();
  }

  String _generateSuggestedDescription(List<ImageLabel> labels) {
    if (labels.isEmpty) return "";
    
    // Top labels usually represent the object type
    String mainObject = labels.first.label;
    
    // Look for color labels or other descriptive attributes
    String color = "";
    for (var label in labels) {
      String l = label.label.toLowerCase();
      if (["black", "white", "red", "blue", "green", "yellow", "brown", "grey", "silver", "gold"].contains(l)) {
        color = l;
        break;
      }
    }

    if (color.isNotEmpty) {
      return "${color.capitalize()} $mainObject".trim();
    }
    return mainObject.capitalize();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 50,
      );
      
      if (pickedFile != null) {
        final File imageFile = File(pickedFile.path);
        final inputImage = InputImage.fromFile(imageFile);
        final labels = await _imageLabeler.processImage(inputImage);
        
        final bytes = await imageFile.readAsBytes();
        
        setState(() {
          _imageFile = imageFile;
          _base64Image = base64Encode(bytes);
          _labels = labels.map((label) => label.label.toLowerCase()).toList();
          
          // Generate AI suggestions
          if (labels.isNotEmpty) {
            String suggestion = _generateSuggestedDescription(labels);
            _nameController.text = labels.first.label.capitalize();
            _descriptionController.text = suggestion;
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _showMatches(List<ItemModel> matches) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'AI Detected Possible Matches!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  final match = matches[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        base64Decode(match.imageUrl),
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(match.name),
                    subtitle: Text(match.location),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ItemDetailsScreen(item: match)),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Report ${widget.type == 'lost' ? 'Lost' : 'Found'} Item'),
      ),
      body: loading 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: _imageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(_imageFile!, fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 50),
                                  Text('Add Image'),
                                ],
                              ),
                      ),
                    ),
                    if (_labels.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Wrap(
                          spacing: 8,
                          children: _labels.take(3).map((l) => Chip(label: Text(l, style: const TextStyle(fontSize: 10)))).toList(),
                        ),
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Item Name'),
                      validator: (val) => val!.isEmpty ? 'Enter item name' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(labelText: 'Description (AI Suggested)'),
                      maxLines: 3,
                      validator: (val) => val!.isEmpty ? 'Enter description' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(labelText: 'Location Name/Address'),
                      validator: (val) => val!.isEmpty ? 'Enter location description' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _reporterNameController,
                      decoration: InputDecoration(
                        labelText: widget.type == 'lost' ? 'Owner Name' : 'Finder Name',
                      ),
                      validator: (val) => val!.isEmpty ? 'Enter name' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Mobile Number'),
                      keyboardType: TextInputType.phone,
                      validator: (val) => val!.isEmpty ? 'Enter mobile number' : null,
                      onChanged: (val) => setState(() => phone = val),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text('Date: ${DateFormat('yyyy-MM-dd').format(selectedDate)}'),
                        const Spacer(),
                        TextButton(
                          onPressed: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2101),
                            );
                            if (picked != null) setState(() => selectedDate = picked);
                          },
                          child: const Text('Select Date'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.type == 'lost' ? Colors.redAccent : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => loading = true);
                            try {
                              User? user = FirebaseAuth.instance.currentUser;
                              ItemModel item = ItemModel(
                                id: '',
                                name: _nameController.text,
                                description: _descriptionController.text,
                                location: _locationController.text,
                                latitude: latitude,
                                longitude: longitude,
                                date: selectedDate,
                                imageUrl: _base64Image,
                                reporterId: user?.uid ?? '',
                                reporterName: _reporterNameController.text,
                                reporterContact: user?.email ?? '',
                                reporterPhone: phone,
                                type: widget.type,
                                labels: _labels,
                                createdAt: DateTime.now(),
                              );
                              
                              List<ItemModel> matches = await _firestoreService.findMatches(item);
                              
                              await _firestoreService.addItem(item);
                              
                              if (mounted) {
                                if (matches.isNotEmpty) {
                                  _showMatches(matches);
                                } else {
                                  Navigator.pop(context);
                                }
                              }
                            } catch (e) {
                              setState(() => loading = false);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                            }
                          }
                        },
                        child: Text('Submit ${widget.type == 'lost' ? 'Lost' : 'Found'} Report'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return "";
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
