import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart';

Future<bool> checkLocationPermission(Location location) async {
  var permissionStatus = await Permission.locationWhenInUse.status;

  if (permissionStatus.isPermanentlyDenied ||
      permissionStatus.isRestricted) {
    return false;
  }

  if (!permissionStatus.isGranted) {
    permissionStatus =
    await Permission.locationWhenInUse.request();

    if (!permissionStatus.isGranted) {
      return false;
    }
  }

  return await location.serviceEnabled();
}