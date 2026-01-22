import 'package:cloud_firestore/cloud_firestore.dart';

class OceanThreat {
  final String id;
  final String userId;
  final String threatType;
  final String description;
  final double latitude;
  final double longitude;
  final String status; // pending | verified | resolved | flagged
  final DateTime createdAt;

  OceanThreat({
    required this.id,
    required this.userId,
    required this.threatType,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.createdAt,
  });

  factory OceanThreat.fromMap(String id, Map<String, dynamic> data) {
    DateTime created;
    final raw = data['createdAt'];

    if (raw is Timestamp) {
      created = raw.toDate();
    } else if (raw is String) {
      created = DateTime.tryParse(raw) ?? DateTime.now();
    } else {
      created = DateTime.now();
    }

    return OceanThreat(
      id: id,
      userId: (data['userId'] ?? '').toString(),
      threatType: (data['threatType'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      status: (data['status'] ?? 'pending').toString(),
      createdAt: created,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'threatType': threatType,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
