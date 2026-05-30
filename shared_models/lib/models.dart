import 'package:hive/hive.dart';


// Note: Code generation (models.g.dart) is omitted here for clean cross-project 
// readability. We use standard explicit explicit index fields for manual safety.

class User {
  final String id;
  final String role; // 'trainer' | 'member'
  final String name;
  final String email;
  final String? assignedTrainerId;

  User({required this.id, required this.role, required this.name, required this.email, this.assignedTrainerId});

  Map<String, dynamic> toJson() => {
    'id': id, 'role': role, 'name': name, 'email': email, 'assignedTrainerId': assignedTrainerId
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'], role: json['role'], name: json['name'], email: json['email'], assignedTrainerId: json['assignedTrainerId']
  );
}

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime createdAt;
  String status; // 'sending' | 'sent' | 'read'

  Message({required this.id, required this.chatId, required this.senderId, required this.receiverId, required this.text, required this.createdAt, required this.status});

  Map<String, dynamic> toJson() => {
    'id': id, 'chatId': chatId, 'senderId': senderId, 'receiverId': receiverId, 'text': text, 'createdAt': createdAt.toIso8601String(), 'status': status
  };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'], chatId: json['chatId'], senderId: json['senderId'], receiverId: json['receiverId'], text: json['text'], 
    createdAt: DateTime.parse(json['createdAt']), status: json['status']
  );
}

class CallRequest {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime requestedAt;
  final DateTime scheduledFor;
  final String note;
  final String status; // 'pending' | 'approved' | 'declined'

  CallRequest({required this.id, required this.memberId, required this.trainerId, required this.requestedAt, required this.scheduledFor, required this.note, required this.status});

  Map<String, dynamic> toJson() => {
    'id': id, 'memberId': memberId, 'trainerId': trainerId, 'requestedAt': requestedAt.toIso8601String(), 'scheduledFor': scheduledFor.toIso8601String(), 'note': note, 'status': status
  };

  factory CallRequest.fromJson(Map<String, dynamic> json) => CallRequest(
    id: json['id'], memberId: json['memberId'], trainerId: json['trainerId'], requestedAt: DateTime.parse(json['requestedAt']), 
    scheduledFor: DateTime.parse(json['scheduledFor']), note: json['note'], status: json['status']
  );
}

class SessionLog {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSec;

  SessionLog({required this.id, required this.memberId, required this.trainerId, required this.startedAt, required this.endedAt, required this.durationSec});

  Map<String, dynamic> toJson() => {
    'id': id, 'memberId': memberId, 'trainerId': trainerId, 'startedAt': startedAt.toIso8601String(), 'endedAt': endedAt.toIso8601String(), 'durationSec': durationSec
  };

  factory SessionLog.fromJson(Map<String, dynamic> json) => SessionLog(
    id: json['id'], memberId: json['memberId'], trainerId: json['trainerId'], startedAt: DateTime.parse(json['startedAt']), endedAt: DateTime.parse(json['endedAt']), durationSec: json['durationSec']
  );
}