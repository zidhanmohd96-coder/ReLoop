import 'package:uuid/uuid.dart';

class SupportTicket {
  final String id;
  final String userId;
  final String message;
  final String? bookingId;
  final String status;
  final DateTime createdAt;

  SupportTicket({
    String? id,
    required this.userId,
    required this.message,
    this.bookingId,
    this.status = 'open',
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] as String?,
      userId: json['userId'] as String? ?? '',
      message: json['message'] as String? ?? '',
      bookingId: json['bookingId'] as String?,
      status: json['status'] as String? ?? 'open',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'message': message,
      'bookingId': bookingId,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
