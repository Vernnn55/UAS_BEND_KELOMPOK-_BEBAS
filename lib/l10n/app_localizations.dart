import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    )!;
  }

  static const _localizedValues = {
    'en': {
      'app_title': 'Underwater Observation',
      'add_sighting': 'Add Sighting',
      'total_sightings': 'Total Sightings',
      'recent_sightings': 'Recent Sightings',
      'empty_state': 'No sightings yet.\nTap "Add Sighting" to report.',
      'species': 'Species',
      'location': 'Location',
      'use_location': 'Use Current Location',
      'save': 'Save',
      'cancel': 'Cancel',
      'required': 'Required',
      'photo_required': 'Please add photo before saving',
      'location_required': 'Location permission is required',
      'location_disabled': 'Location service is disabled',
    },
    'id': {
      'app_title': 'Observasi Bawah Laut',
      'add_sighting': 'Tambah Sighting',
      'total_sightings': 'Total Sighting',
      'recent_sightings': 'Sighting Terbaru',
      'empty_state':
          'Belum ada sighting.\nTekan "Tambah Sighting" untuk melapor.',
      'species': 'Spesies',
      'location': 'Lokasi',
      'use_location': 'Gunakan Lokasi Saat Ini',
      'save': 'Simpan',
      'cancel': 'Batal',
      'required': 'Wajib diisi',
      'photo_required': 'Harap tambahkan foto sebelum menyimpan',
      'location_required': 'Izin lokasi diperlukan',
      'location_disabled': 'Layanan lokasi tidak aktif',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key] ??
        key; // fallback aman
  }
}

class AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'id'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_) => false;
}
