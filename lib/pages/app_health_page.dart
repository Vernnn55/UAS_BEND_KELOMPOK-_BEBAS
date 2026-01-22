import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';

class AppHealthPage extends StatefulWidget {
  const AppHealthPage({super.key});

  @override
  State<AppHealthPage> createState() => _AppHealthPageState();
}

class _AppHealthPageState extends State<AppHealthPage> {
  bool backendOk = false;
  bool locationGranted = false;
  int reportCount = 0;

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  Future<void> _checkHealth() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('ocean_threats')
          .get();

      final locPermission = await Geolocator.checkPermission();

      setState(() {
        backendOk = true;
        reportCount = snap.size;
        locationGranted =
            locPermission == LocationPermission.always ||
            locPermission == LocationPermission.whileInUse;
      });
    } catch (_) {
      setState(() => backendOk = false);
    }
  }

  Widget _statusTile(String title, String value, Color color) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('App Health Monitor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _statusTile(
            'Backend Connection',
            backendOk ? 'CONNECTED' : 'ERROR',
            backendOk ? Colors.green : Colors.red,
          ),
          _statusTile(
            'Authentication',
            user != null ? 'LOGGED IN' : 'GUEST',
            user != null ? Colors.green : Colors.orange,
          ),
          _statusTile(
            'Ocean Threat Reports',
            reportCount.toString(),
            Colors.blue,
          ),
          _statusTile(
            'Location Permission',
            locationGranted ? 'GRANTED' : 'DENIED',
            locationGranted ? Colors.green : Colors.red,
          ),
          _statusTile(
            'Build Mode',
            kReleaseMode ? 'RELEASE' : 'DEBUG',
            Colors.purple,
          ),
          const SizedBox(height: 20),
          const Text(
            '✔ Monitoring backend health\n✔ Debug-friendly\n✔ Deployment ready',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
