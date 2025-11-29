import 'user.dart';

class Rating {
  final int id;
  final int loadId;
  final int reviewerId;
  final int rate;
  final String? comment;
  final DateTime createdAt;
  final User? reviewer; // Yorumu yapan kişinin adı gerekebilir

  Rating({
    required this.id,
    required this.loadId,
    required this.reviewerId,
    required this.rate,
    this.comment,
    required this.createdAt,
    this.reviewer,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'] ?? 0,
      loadId: json['loadId'] ?? 0,
      reviewerId: json['reviewerId'] ?? 0,
      rate: json['rate'] ?? 1,
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      reviewer: json['reviewer'] != null ? User.fromJson(json['reviewer']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loadId': loadId,
      'reviewerId': reviewerId,
      'rate': rate,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}