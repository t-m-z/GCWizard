import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart';

Future<bool> checkLocationPermission(Location location) async {
  var _permissionStatus = await Permission.locationWhenInUse.status;

  if (_permissionStatus.isPermanentlyDenied || _permissionStatus.isRestricted) {
    return false;
  }

  if (!_permissionStatus.isGranted) {
    _permissionStatus = await Permission.locationWhenInUse.request();

    if (!_permissionStatus.isGranted) {
      return false;
    }
  }

  return await location.serviceEnabled();
}