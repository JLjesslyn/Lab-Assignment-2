import 'dart:convert';

class ParticipationRecord {
  final String fairName;
  final int points;
  final String timestamp;

  ParticipationRecord({
    required this.fairName,
    required this.points,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'fairName': fairName,
      'points': points,
      'timestamp': timestamp,
    };
  }

  factory ParticipationRecord.fromMap(Map<String, dynamic> map) {
    return ParticipationRecord(
      fairName: map['fairName'] ?? '',
      points: map['points'] ?? 0,
      timestamp: map['timestamp'] ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ParticipationRecord.fromJson(String source) {
    return ParticipationRecord.fromMap(jsonDecode(source));
  }
}