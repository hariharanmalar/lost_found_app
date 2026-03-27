import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_model.dart';

class FirestoreService {
  final CollectionReference _itemsCollection =
      FirebaseFirestore.instance.collection('items');

  // Add new item with labels and coordinates
  Future<void> addItem(ItemModel item) async {
    await _itemsCollection.add({
      'name': item.name,
      'description': item.description,
      'location': item.location,
      'latitude': item.latitude,
      'longitude': item.longitude,
      'date': Timestamp.fromDate(item.date),
      'imageUrl': item.imageUrl,
      'reporterId': item.reporterId,
      'reporterName': item.reporterName,
      'reporterContact': item.reporterContact,
      'reporterPhone': item.reporterPhone,
      'type': item.type,
      'labels': item.labels,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Find matches based on labels
  Future<List<ItemModel>> findMatches(ItemModel newItem) async {
    if (newItem.labels.isEmpty) return [];

    String oppositeType = newItem.type == 'lost' ? 'found' : 'lost';
    
    QuerySnapshot snapshot = await _itemsCollection
        .where('type', isEqualTo: oppositeType)
        .where('labels', arrayContainsAny: newItem.labels)
        .limit(10)
        .get();

    return snapshot.docs
        .map((doc) => ItemModel.fromFirestore(doc))
        .toList();
  }

  // Get items stream
  Stream<List<ItemModel>> get items {
    return _itemsCollection
        .snapshots()
        .map((snapshot) {
      var list = snapshot.docs.map((doc) => ItemModel.fromFirestore(doc)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // Get current user's items
  Stream<List<ItemModel>> getMyItems(String userId) {
    return _itemsCollection
        .where('reporterId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ItemModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> deleteItem(String id) async {
    await _itemsCollection.doc(id).delete();
  }
}
