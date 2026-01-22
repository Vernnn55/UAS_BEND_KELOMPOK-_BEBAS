import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/ocean_threat.dart';
import '../services/ocean_threat_service.dart';

class ReportThreatPage extends StatefulWidget {
  const ReportThreatPage({super.key});

  @override
  State<ReportThreatPage> createState() => _ReportThreatPageState();
}

class _ReportThreatPageState extends State<ReportThreatPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  String _selectedType = 'Plastic Waste';

  final _types = [
    'Plastic Waste',
    'Oil Spill',
    'Coral Damage',
    'Illegal Fishing',
    'Water Pollution',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Ocean Threat')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                items: _types
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedType = value);
                },
                decoration: const InputDecoration(labelText: 'Threat Type'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) => value == null || value.trim().length < 10
                    ? 'Description too short'
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final threat = OceanThreat(
      id: '',
      userId: user.uid,
      threatType: _selectedType,
      description: _descriptionController.text.trim(),
      latitude: 0.0,
      longitude: 0.0,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    await OceanThreatService().submitThreat(threat);

    if (mounted) Navigator.pop(context);
  }
}
