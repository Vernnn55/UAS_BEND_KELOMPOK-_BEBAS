import 'package:flutter/material.dart';
import '../services/ocean_threat_service.dart';
import '../models/ocean_threat.dart';
import 'report_threat_page.dart';
import 'threat_detail_page.dart';

class OceanThreatPage extends StatelessWidget {
  OceanThreatPage({super.key});

  final OceanThreatService _service = OceanThreatService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ocean Threat Reports'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ReportThreatPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<OceanThreat>>(
        stream: _service.getThreats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading threats:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final threats = snapshot.data ?? [];

          // =========================
          // BACKEND AGGREGATION
          // =========================
          final pending =
              threats.where((t) => t.status == 'pending').length;
          final verified =
              threats.where((t) => t.status == 'verified').length;
          final resolved =
              threats.where((t) => t.status == 'resolved').length;
          final flagged =
              threats.where((t) => t.status == 'flagged').length;

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // =========================
              // 🔥 STATS DASHBOARD (UI + UX)
              // =========================
              Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ocean Threat Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _statRow('Pending', pending, Colors.orange),
                      _statRow('Verified', verified, Colors.green),
                      _statRow('Resolved', resolved, Colors.blue),
                      _statRow('Flagged', flagged, Colors.red),
                    ],
                  ),
                ),
              ),

              // =========================
              // LIST REPORTS
              // =========================
              if (threats.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(
                    child: Text('No ocean threat reports yet.'),
                  ),
                )
              else
                ...threats.map(
                  (threat) => Card(
                    margin:
                        const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red,
                      ),
                      title: Text(threat.threatType),
                      subtitle: Text('Status: ${threat.status}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ThreatDetailPage(
                              docId: threat.id,
                              threatType: threat.threatType,
                              description: threat.description,
                              latitude: threat.latitude,
                              longitude: threat.longitude,
                              status: threat.status,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // =========================
  // STAT ROW WIDGET
  // =========================
  Widget _statRow(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color),
            ),
            child: Text(
              value.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
