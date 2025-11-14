import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DiaryEntry {
  final String? id;
  final Color color;
  final String note;
  final String hashtag;
  final DateTime when;

  DiaryEntry({
    this.id,
    required this.color,
    required this.note,
    required this.hashtag,
    required this.when,
  });

  factory DiaryEntry.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DiaryEntry(
      id: doc.id,
      color: Color(data['color'] ?? 0xFFFFFFFF),
      note: data['note'] ?? '',
      hashtag: data['hashtag'] ?? '',
      when: (data['when'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'color': color.value,
      'note': note,
      'hashtag': hashtag,
      'when': Timestamp.fromDate(when),
    };
  }

  String get longDate {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[when.month - 1]} ${when.day.toString().padLeft(2, '0')}, ${when.year}';
  }

  String get hhmmA {
    int h = when.hour;
    final mm = when.minute.toString().padLeft(2, '0');
    final am = h < 12;
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:$mm ${am ? "AM" : "PM"}';
  }
}
