import 'package:flutter/material.dart';
import '../services/ocean_threat_service.dart';

class ThreatDetailPage extends StatelessWidget {
  final String docId;
  final String threatType;
  final String description;
  final double? latitude;
  final double? longitude;
  final String? status;

  const ThreatDetailPage({
    super.key,
    required this.docId,
    required this.threatType,
    required this.description,
    this.latitude,
    this.longitude,
    this.status,
  });

  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'verified':
        return Colors.green;
      case 'resolved':
        return Colors.blue;
      case 'flagged':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStatus = (status ?? 'pending');
    final service = OceanThreatService();

    return Scaffold(
      appBar: AppBar(title: Text(threatType)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _statusColor(currentStatus).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _statusColor(currentStatus)),
              ),
              child: Text(
                'Status: $currentStatus',
                style: TextStyle(
                  color: _statusColor(currentStatus),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(description, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            if (latitude != null && longitude != null)
              Text('Location: $latitude, $longitude'),
            const Spacer(),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    await service.updateStatus(
                      docId: docId,
                      newStatus: 'verified',
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.verified),
                  label: const Text('Verify'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await service.updateStatus(
                      docId: docId,
                      newStatus: 'resolved',
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Resolve'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await service.updateStatus(
                      docId: docId,
                      newStatus: 'flagged',
                    );
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.flag),
                  label: const Text('Flag'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
