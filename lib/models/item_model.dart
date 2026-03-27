import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String id;
  final String name;
  final String description;
  final String location;
  final double? latitude;
  final double? longitude;
  final DateTime date;
  final String imageUrl;
  final String reporterId;
  final String reporterName;
  final String reporterContact;
  final String reporterPhone;
  final String type; // 'lost' or 'found'
  final List<String> labels; // AI detected labels
  final DateTime createdAt;

  ItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    this.latitude,
    this.longitude,
    required this.date,
    required this.imageUrl,
    required this.reporterId,
    required this.reporterName,
    required this.reporterContact,
    required this.reporterPhone,
    required this.type,
    required this.labels,
    required this.createdAt,
  });

  factory ItemModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ItemModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      imageUrl: data['imageUrl'] ?? '',
      reporterId: data['reporterId'] ?? '',
      reporterName: data['reporterName'] ?? '',
      reporterContact: data['reporterContact'] ?? '',
      reporterPhone: data['reporterPhone'] ?? '',
      type: data['type'] ?? '',
      labels: List<String>.from(data['labels'] ?? []),
      createdAt: (data['createdAt'] as Timestamp? ?? Timestamp.now()).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'date': Timestamp.fromDate(date),
      'imageUrl': imageUrl,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'reporterContact': reporterContact,
      'reporterPhone': reporterPhone,
      'type': type,
      'labels': labels,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
