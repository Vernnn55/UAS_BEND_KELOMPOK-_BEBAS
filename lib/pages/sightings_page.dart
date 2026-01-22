import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

import '../providers/sighting_provider.dart';
import '../models/sighting.dart';
import '../services/firebase_storage_service.dart';
import '../services/permission_service.dart';
import '../services/draft_service.dart';
import '../l10n/app_localizations.dart';

class SightingsPage extends StatefulWidget {
  const SightingsPage({super.key});

  @override
  State<SightingsPage> createState() => _SightingsPageState();
}

class _SightingsPageState extends State<SightingsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      context.read<SightingProvider>().load();
      await _backgroundPermissionCheck();
    });
  }

  /// 🔹 BACKGROUND PERMISSION & SERVICE CHECK
  Future<void> _backgroundPermissionCheck() async {
    final galleryStatus = await Permission.photos.status;
    final locationStatus = await Permission.location.status;
    final locationServiceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!mounted) return;

    String? warning;
    if (!galleryStatus.isGranted) {
      warning = 'Gallery permission is not enabled';
    } else if (!locationStatus.isGranted) {
      warning = 'Location permission is not enabled';
    } else if (!locationServiceEnabled) {
      warning = 'Location service is turned off';
    }

    if (warning != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(warning)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<SightingProvider>();
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.get('app_title')),
        centerTitle: true,
      ),
      body: !prov.loaded
          ? const Center(child: CircularProgressIndicator())
          : prov.lastError != null
              ? _ErrorState(message: prov.lastError!)
              : StreamBuilder<List<Sighting>>(
                  stream: prov.stream,
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final data = snap.data!;

                    return RefreshIndicator(
                      onRefresh: () async =>
                          context.read<SightingProvider>().load(),
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  const Icon(Icons.waves,
                                      size: 48, color: Colors.blue),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.get('total_sightings'),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        '${data.length}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            t.get('recent_sightings'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (data.isEmpty)
                            _EmptyState(text: t.get('empty_state'))
                          else
                            ...data.map(
                              (s) => Card(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  leading: const Icon(Icons.public),
                                  title: Text(s.species),
                                  subtitle: Text(
                                    '${s.location}\n${s.date.toLocal()}',
                                  ),
                                  isThreeLine: true,
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => context
                                        .read<SightingProvider>()
                                        .remove(s.id!),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: prov.lastError == null
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(t.get('add_sighting')),
              onPressed: () async {
                final result = await showDialog<Sighting>(
                  context: context,
                  builder: (_) => const _AddDialog(),
                );
                if (result != null) {
                  await context.read<SightingProvider>().add(result);
                }
              },
            )
          : null,
    );
  }
}

/// ERROR STATE
class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  context.read<SightingProvider>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// EMPTY STATE
class _EmptyState extends StatelessWidget {
  final String text;
  const _EmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 64),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// ADD DIALOG — FINAL (UI/UX IMPROVED, NO WARNINGS)
class _AddDialog extends StatefulWidget {
  const _AddDialog();

  @override
  State<_AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends State<_AddDialog> {
  final _formKey = GlobalKey<FormState>();
  final _species = TextEditingController();
  final _location = TextEditingController();

  final _picker = ImagePicker();
  final _storageService = FirebaseStorageService();
  final _permissionService = PermissionService();
  final _draftService = DraftService();

  File? _photo;
  bool _gpsUsed = false;

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _useCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      _snack('Location service disabled');
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _snack('Location permission required');
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    setState(() {
      _gpsUsed = true;
      _location.text =
          '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final status =
          await _permissionService.requestGalleryPermission();
      if (status != PermissionStatus.granted &&
          status != PermissionStatus.limited) {
        return;
      }
    }

    final xfile = await _picker.pickImage(
      source: source,
      imageQuality: 75,
    );
    if (xfile != null) {
      setState(() => _photo = File(xfile.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return AlertDialog(
      title: Row(
        children: const [
          Icon(Icons.add_location_alt, color: Colors.blue),
          SizedBox(width: 8),
          Text('Add Sighting'),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _pickPhoto(ImageSource.gallery),
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                    image: _photo != null
                        ? DecorationImage(
                            image: FileImage(_photo!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _photo == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.image,
                                size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Tap to add photo'),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _species,
                decoration: const InputDecoration(
                  labelText: 'Species',
                  prefixIcon: Icon(Icons.pets),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.my_location, size: 18),
                    label: const Text('Use GPS'),
                    onPressed: _useCurrentLocation,
                  ),
                  if (_gpsUsed)
                    const Chip(
                      avatar: Icon(Icons.check_circle, color: Colors.green),
                      label: Text('GPS used'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo),
                      label: const Text('Gallery'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _pickPhoto(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.get('cancel')),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.save),
          label: Text(t.get('save')),
          onPressed: () async {
            if (!(_formKey.currentState?.validate() ?? false)) return;

            if (_photo == null) {
              _snack(t.get('photo_required'));
              return;
            }

            try {
              await _storageService.uploadImageFile(
                file: _photo!,
                folder: 'sightings',
              );
            } catch (_) {
              await _draftService.saveDraft(
                Sighting(
                  species: _species.text.trim(),
                  location: _location.text.trim(),
                  date: DateTime.now(),
                ),
              );
            }

            Navigator.pop(
              context,
              Sighting(
                species: _species.text.trim(),
                location: _location.text.trim(),
                date: DateTime.now(),
              ),
            );
          },
        ),
      ],
    );
  }
}
