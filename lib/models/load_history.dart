import 'user.dart';

class LoadHistory {
  final int id;
  final int loadId;
  final String status;
  final DateTime updatedAt;
  final int updatedBy;
  
  // Güncellemeyi yapan kişi (Admin veya Taşıyıcı olabilir)
  final User? updater;

  LoadHistory({
    required this.id,
    required this.loadId,
    required this.status,
    required this.updatedAt,
    required this.updatedBy,
    this.updater,
  });

  factory LoadHistory.fromJson(Map<String, dynamic> json) {
    return LoadHistory(
      id: json['id'] ?? 0,
      loadId: json['loadId'] ?? 0,
      status: json['status'] ?? '',
      updatedBy: json['updatedBy'] ?? 0,
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      updater: json['updater'] != null ? User.fromJson(json['updater']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loadId': loadId,
      'status': status,
      'updatedBy': updatedBy,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}