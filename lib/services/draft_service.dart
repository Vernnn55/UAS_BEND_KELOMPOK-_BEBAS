import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sighting.dart';

class DraftService {
  static const _key = 'draft_sightings';

  Future<void> saveDraft(Sighting sighting) async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> drafts =
        prefs.getStringList(_key) ?? [];

    drafts.add(jsonEncode({
      'species': sighting.species,
      'location': sighting.location,
      'date': sighting.date.toIso8601String(),
    }));

    await prefs.setStringList(_key, drafts);
  }

  Future<List<Sighting>> loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> drafts =
        prefs.getStringList(_key) ?? [];

    return drafts.map((e) {
      final map = jsonDecode(e);
      return Sighting(
        species: map['species'],
        location: map['location'],
        date: DateTime.parse(map['date']),
      );
    }).toList();
  }

  Future<void> clearDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
