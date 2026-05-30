import 'package:hive/hive.dart';

part 'models.g.dart';

// ==========================================
// USER MODEL
// ==========================================
@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String role; // 'trainer' | 'member'

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final String? avatarUrl;

  @HiveField(5)
  final String? assignedTrainerId;

  User({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.assignedTrainerId,
  }) : assert(role == 'trainer' || role == 'member', 'Role must be either trainer or member');
}

// ==========================================
// MESSAGE MODEL
// ==========================================
@HiveType(typeId: 1)
class Message extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String chatId;

  @HiveField(2)
  final String senderId;

  @HiveField(3)
  final String receiverId;

  @HiveField(4)
  final String text;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final String status; // 'sending' | 'sent' | 'read'

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.createdAt,
    required this.status,
  }) : assert(status == 'sending' || status == 'sent' || status == 'read', 'Invalid message status');
}

// ==========================================
// CALL REQUEST MODEL
// ==========================================
@HiveType(typeId: 2)
class CallRequest extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String memberId;

  @HiveField(2)
  final String trainerId;

  @HiveField(3)
  final DateTime requestedAt;

  @HiveField(4)
  final DateTime scheduledFor;

  @HiveField(5)
  final String note;

  @HiveField(6)
  final String status; // 'pending' | 'approved' | 'declined' | 'cancelled'

  CallRequest({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.requestedAt,
    required this.scheduledFor,
    required this.note,
    required this.status,
  }) : assert(
          status == 'pending' || status == 'approved' || status == 'declined' || status == 'cancelled', 
          'Invalid call request status',
        );
}

// ==========================================
// SESSION LOG MODEL
// ==========================================
@HiveType(typeId: 3)
class SessionLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String memberId;

  @HiveField(2)
  final String trainerId;

  @HiveField(3)
  final DateTime startedAt;

  @HiveField(4)
  final DateTime endedAt;

  @HiveField(5)
  final int durationSec;

  @HiveField(6)
  final int? rating;

  @HiveField(7)
  final String? trainerNotes;

  @HiveField(8)
  final String? memberNotes;

  SessionLog({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.startedAt,
    required this.endedAt,
    required this.durationSec,
    this.rating,
    this.trainerNotes,
    this.memberNotes,
  });
}

// ==========================================
// ROOM META MODEL (HMS Configuration)
// ==========================================
@HiveType(typeId: 4)
class RoomMeta extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String callRequestId;

  @HiveField(2)
  final String hmsRoomId;

  @HiveField(3)
  final String hmsRoleMember;

  @HiveField(4)
  final String hmsRoleTrainer;

  RoomMeta({
    required this.id,
    required this.callRequestId,
    required this.hmsRoomId,
    required this.hmsRoleMember,
    required this.hmsRoleTrainer,
  });
}