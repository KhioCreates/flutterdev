
class LiveMessage {
  final String text;
  final String userName;
  final DateTime timestamp;

  LiveMessage({
    required this.text,
    required this.userName,
    required this.timestamp,
  });

  // Factory constructor to create a LiveMessage from a map (e.g., from Firebase)
  factory LiveMessage.fromMap(Map<String, dynamic> map) {
    return LiveMessage(
      text: map['text'] as String,
      userName: map['userName'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  // Method to convert a LiveMessage to a map (e.g., for sending to Firebase)
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'userName': userName,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
