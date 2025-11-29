import 'user.dart'; // User modelini tanısın diye import ettik

class Load {
  final int id;
  final String title;
  final String? description;
  final double weight;
  final String pickupLocation;
  final String dropoffLocation;
  final String status;
  final int senderId;
  final int? carrierId;
  final DateTime createdAt;
  
  // Eğer API "Include" yapıp User nesnesini de yollarsa diye:
  final User? sender; 
  final User? carrier;

  Load({
    required this.id,
    required this.title,
    this.description,
    required this.weight,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.status,
    required this.senderId,
    this.carrierId,
    required this.createdAt,
    this.sender,
    this.carrier,
  });

  factory Load.fromJson(Map<String, dynamic> json) {
    return Load(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      weight: (json['weight'] ?? 0).toDouble(), // int gelirse double'a çevirsin
      pickupLocation: json['pickupLocation'] ?? '',
      dropoffLocation: json['dropoffLocation'] ?? '',
      status: json['status'] ?? 'Aktif',
      senderId: json['senderId'] ?? 0,
      carrierId: json['carrierId'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      // Eğer JSON içinde "sender" nesnesi varsa onu da User'a çevir
      sender: json['sender'] != null ? User.fromJson(json['sender']) : null,
      carrier: json['carrier'] != null ? User.fromJson(json['carrier']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'weight': weight,
      'pickupLocation': pickupLocation,
      'dropoffLocation': dropoffLocation,
      'status': status,
      'senderId': senderId,
      'carrierId': carrierId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}