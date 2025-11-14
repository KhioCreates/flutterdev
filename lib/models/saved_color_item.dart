import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SavedColorItem {
  final String? id;
  final Color color;
  final String name;
  final DateTime savedAt;

  SavedColorItem({
    this.id,
    required this.color,
    required this.name,
    required this.savedAt,
  });

  String get hex {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  String get rgb {
    return '${color.red}, ${color.green}, ${color.blue}';
  }

  factory SavedColorItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return SavedColorItem(
      id: doc.id,
      color: Color(data['color'] ?? 0xFFFFFFFF),
      name: data['name'] ?? '',
      savedAt: (data['savedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'color': color.value,
      'name': name,
      'savedAt': Timestamp.fromDate(savedAt),
    };
  }
}
