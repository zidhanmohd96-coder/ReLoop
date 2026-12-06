import 'package:uuid/uuid.dart';

class FeedbackEntry {
  final String id;
  final String userId;
  final int rating;
  final String category;
  final String comment;
  final DateTime createdAt;

  FeedbackEntry({
    String? id,
    required this.userId,
    required this.rating,
    required this.category,
    required this.comment,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory FeedbackEntry.fromJson(Map<String, dynamic> json) {
    return FeedbackEntry(
      id: json['id'] as String?,
      userId: json['userId'] as String? ?? '',
      rating: json['rating'] as int? ?? 5,
      category: json['category'] as String? ?? 'Service Quality',
      comment: json['comment'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'rating': rating,
      'category': category,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
