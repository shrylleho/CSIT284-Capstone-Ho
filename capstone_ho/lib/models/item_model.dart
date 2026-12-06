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

  factory ItemModel.fromMap(String id, Map<String, dynamic> map) {
    return ItemModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? 'Lost',
      location: map['location'] ?? '',
      contactInfo: map['contactInfo'] ?? '',
      imageBase64: map['imageBase64'],
      datePosted: (map['datePosted'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isClaimed: map['isClaimed'] ?? false,
    );
  }
}