import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String id;
  final String title;
  final String description;
  final String status;
  final String location;
  final String contactInfo;
  final String? imageBase64;
  final DateTime datePosted;
  bool isClaimed;

  ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.location,
    required this.contactInfo,
    this.imageBase64,
    required this.datePosted,
    this.isClaimed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'status': status,
      'location': location,
      'contactInfo': contactInfo,
      'imageBase64': imageBase64,
      'datePosted': Timestamp.fromDate(datePosted),
      'isClaimed': isClaimed,
    };
  }

  factory ItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ItemModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      status: data['status'] ?? 'Lost',
      location: data['location'] ?? '',
      contactInfo: data['contactInfo'] ?? '',
      imageBase64: data['imageBase64'],
      datePosted: (data['datePosted'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isClaimed: data['isClaimed'] ?? false,
    );
  }
}