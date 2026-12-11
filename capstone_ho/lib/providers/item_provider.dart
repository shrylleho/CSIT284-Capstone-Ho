import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/item_model.dart';

class ItemProvider extends ChangeNotifier {
  final CollectionReference _itemsRef =
      FirebaseFirestore.instance.collection('items');

  List<ItemModel> _items = [];
  String _filter = 'All';
  bool _isLoading = true;
  String? _errorMessage;
  String? _currentUser;
  StreamSubscription? _subscription;

  ItemProvider() {
    _listenToItems();
  }

  String get filter => _filter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null && _currentUser!.isNotEmpty;

  void login(String userIdentifier) {
    _currentUser = userIdentifier.trim();
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  List<ItemModel> get filteredItems {
    if (_filter == 'All') return _items;
    return _items.where((item) => item.status == _filter).toList();
  }

  void _listenToItems() {
    _subscription = _itemsRef
        .orderBy('datePosted', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _items = snapshot.docs
            .map((doc) => ItemModel.fromFirestore(doc))
            .toList();
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Failed to load items from Firestore.';
        notifyListeners();
      },
    );
  }

  void setFilter(String newFilter) {
    _filter = newFilter;
    notifyListeners();
  }

  Future<bool> addItem(ItemModel item) async {
    try {
      await _itemsRef.add(item.toMap()).timeout(const Duration(seconds: 5));
      _errorMessage = null;
      notifyListeners();
      return true;
    } on TimeoutException {
      return true;
    } catch (_) {
      _errorMessage = 'Could not post item. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> markAsClaimed(String id) async {
    try {
      await _itemsRef
          .doc(id)
          .update({'isClaimed': true}).timeout(const Duration(seconds: 5));
      _errorMessage = null;
      notifyListeners();
      return true;
    } on TimeoutException {
      return true;
    } catch (_) {
      _errorMessage = 'Could not update claimed status.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteItem(String id) async {
    try {
      await _itemsRef.doc(id).delete().timeout(const Duration(seconds: 5));
      _errorMessage = null;
      notifyListeners();
      return true;
    } on TimeoutException {
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete item.';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}