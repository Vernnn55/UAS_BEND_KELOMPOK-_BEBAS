import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request gallery permission (ANDROID SAFE)
  Future<PermissionStatus> requestGalleryPermission() async {
    return Permission.storage.request();
  }

  /// Open app settings
  Future<void> openSettings() async {
    await openAppSettings();
  }
}
