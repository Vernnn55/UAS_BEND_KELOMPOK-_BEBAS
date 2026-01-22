import 'package:flutter/material.dart';

class SpeciesDetailPage extends StatelessWidget {
  final dynamic species;

  const SpeciesDetailPage({
    super.key,
    required this.species,
  });

  String _safe(String value, [String fallback = '-']) {
    return value.trim().isEmpty ? fallback : value;
  }

  String? _image(String name) {
    final key = name.toLowerCase().trim();

    final map = {
      'green sea turtle':
          'https://upload.wikimedia.org/wikipedia/commons/7/7e/Green_turtle_swimming_over_coral_reefs_in_Kona.jpg',
      'clownfish':
          'https://upload.wikimedia.org/wikipedia/commons/1/1e/Amphiprion_ocellaris_%28Clownfish%29.jpg',
      'hawksbill turtle':
          'https://upload.wikimedia.org/wikipedia/commons/5/56/Hawksbill_Turtle.jpg',
      'leatherback turtle':
          'https://upload.wikimedia.org/wikipedia/commons/8/8f/Dermochelys_coriacea.jpg',
      'manta ray (giant)':
          'https://upload.wikimedia.org/wikipedia/commons/3/3e/Manta_birostris-Thailand4.jpg',
      'whale shark':
          'https://upload.wikimedia.org/wikipedia/commons/5/56/Whale_shark_Georgia_aquarium.jpg',
      'great white shark':
          'https://upload.wikimedia.org/wikipedia/commons/5/56/White_shark.jpg',
      'blue whale':
          'https://upload.wikimedia.org/wikipedia/commons/5/54/Blue_Whale_001_body_length.jpg',
      'humpback whale':
          'https://upload.wikimedia.org/wikipedia/commons/0/0c/Humpback_Whale_underwater_shot.jpg',
      'dugong':
          'https://upload.wikimedia.org/wikipedia/commons/5/5e/Dugong_mother_and_calf.jpg',
      'napoleon wrasse':
          'https://upload.wikimedia.org/wikipedia/commons/6/6d/Cheilinus_undulatus_Red_Sea.jpg',
      'sea otter':
          'https://upload.wikimedia.org/wikipedia/commons/4/4c/Sea_otter_cropped.jpg',
      'emperor penguin':
          'https://upload.wikimedia.org/wikipedia/commons/8/88/Emperor_penguin.jpg',
      'atlantic bluefin tuna':
          'https://upload.wikimedia.org/wikipedia/commons/6/6f/Thunnus_thynnus.jpg',
    };

    return map[key];
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'critically endangered':
        return Colors.red.shade900;
      case 'endangered':
        return Colors.red;
      case 'vulnerable':
        return Colors.orange;
      case 'near threatened':
        return Colors.yellow.shade700;
      case 'least concern':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  List<String> _actionTips(String status) {
    switch (status.toLowerCase()) {
      case 'critically endangered':
      case 'endangered':
        return [
          'Reduce single-use plastic',
          'Support marine conservation programs',
          'Avoid products linked to illegal fishing',
        ];
      case 'vulnerable':
        return [
          'Choose sustainable seafood',
          'Spread awareness about marine protection',
        ];
      default:
        return [
          'Learn about marine biodiversity',
          'Participate in beach clean-ups',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _safe(species.status);
    final imageUrl = _image(species.name);
    final actions = _actionTips(status);

    return Scaffold(
      appBar: AppBar(title: Text(_safe(species.name))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: species.name,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _safe(species.latin),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _statusColor(status).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _statusColor(status)),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: _statusColor(status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'What You Can Do',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ...actions.map(
            (a) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading:
                    const Icon(Icons.volunteer_activism, color: Colors.blue),
                title: Text(a),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      height: 220,
      color: Colors.grey.shade300,
      child: const Center(
        child: Icon(Icons.image, size: 60, color: Colors.grey),
      ),
    );
  }
}
