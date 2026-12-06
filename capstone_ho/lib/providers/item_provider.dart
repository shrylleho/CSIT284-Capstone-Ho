import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/item_model.dart';

class ItemProvider extends ChangeNotifier {
  final CollectionReference _itemsCollection =
      FirebaseFirestore.instance.collection('items');

  List<ItemModel> _items = [];
  String _filter = 'All';
  bool _isLoading = true;
  StreamSubscription? _subscription;

  ItemProvider() {
    _listenToItems();
  }

  String get filter => _filter;
  bool get isLoading => _isLoading;

  List<ItemModel> get filteredItems {
    if (_filter == 'All') return _items;
    return _items.where((item) => item.status == _filter).toList();
  }

  void _listenToItems() {
    _subscription = _itemsCollection
        .orderBy('datePosted', descending: true)
        .snapshots()
        .listen((snapshot) {
      _items = snapshot.docs
          .map((doc) =>
              ItemModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
      _isLoading = false;
      notifyListeners();
    });
  }

  void setFilter(String newFilter) {
    _filter = newFilter;
    notifyListeners();
  }

  Future<void> addItem(ItemModel item) async {
    await _itemsCollection.add(item.toMap());
  }

  Future<void> markAsClaimed(String id) async {
    await _itemsCollection.doc(id).update({'isClaimed': true});
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}