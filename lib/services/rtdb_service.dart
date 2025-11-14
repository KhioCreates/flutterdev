import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:asflutter/models/live_message.dart';

class RtdbService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  void sendMessage(String text) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return; // Not logged in

    final message = LiveMessage(
      text: text,
      userName: currentUser.displayName ?? currentUser.email ?? 'Anonymous',
      timestamp: DateTime.now(),
    );

    _dbRef.child('live_messages').push().set(message.toMap());
  }

  Stream<List<LiveMessage>> getMessagesStream() {
    return _dbRef.child('live_messages').orderByChild('timestamp').onValue.map((event) {
      final List<LiveMessage> messages = [];
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        data.forEach((key, value) {
          final messageMap = Map<String, dynamic>.from(value as Map);
          messages.add(LiveMessage.fromMap(messageMap));
        });
        // Sort messages by timestamp, oldest first.
        messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      }
      return messages;
    });
  }
}
