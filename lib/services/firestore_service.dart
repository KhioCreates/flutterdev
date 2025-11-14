import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:asflutter/models/diary_entry.dart';
import 'package:asflutter/models/saved_color_item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  Stream<List<DiaryEntry>> getDiaryEntries() {
    if (_uid == null) return Stream.value([]);
    return _db
        .collection('users')
        .doc(_uid)
        .collection('diary_entries')
        .orderBy('when', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => DiaryEntry.fromFirestore(doc))
        .toList());
  }

  Future<void> addDiaryEntry(DiaryEntry entry) {
    if (_uid == null) return Future.value();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('diary_entries')
        .add(entry.toFirestore());
  }

  Future<void> updateDiaryEntry(String id, DiaryEntry entry) {
    if (_uid == null) return Future.value();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('diary_entries')
        .doc(id)
        .update(entry.toFirestore());
  }

  Future<void> deleteDiaryEntry(String id) {
    if (_uid == null) return Future.value();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('diary_entries')
        .doc(id)
        .delete();
  }

  Stream<List<SavedColorItem>> getSavedColors() {
    if (_uid == null) return Stream.value([]);
    return _db
        .collection('users')
        .doc(_uid)
        .collection('saved_colors')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => SavedColorItem.fromFirestore(doc))
        .toList());
  }

  Future<void> addSavedColor(SavedColorItem item) {
    if (_uid == null) return Future.value();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('saved_colors')
        .add(item.toFirestore());
  }

  Future<void> saveColor(String name, Color color) {
    final newItem = SavedColorItem(
      id: '',
      name: name,
      color: color,
      savedAt: DateTime.now(), // Added the missing timestamp
    );
    return addSavedColor(newItem);
  }

  Future<void> updateSavedColor(String id, SavedColorItem item) {
    if (_uid == null) return Future.value();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('saved_colors')
        .doc(id)
        .update(item.toFirestore());
  }

  Future<void> deleteSavedColor(String id) {
    if (_uid == null) return Future.value();
    return _db
        .collection('users')
        .doc(_uid)
        .collection('saved_colors')
        .doc(id)
        .delete();
  }
}
