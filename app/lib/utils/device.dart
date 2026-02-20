import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

Future<String?> getUniqueDeviceId() async {
  String? uniqueDeviceId;
  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    uniqueDeviceId = androidInfo.id; // This gets the ANDROID_ID
  } else if (Platform.isIOS) {
    // For iOS, you would use identifierForVendor
    final iosInfo = await deviceInfo.iosInfo;
    uniqueDeviceId = iosInfo.identifierForVendor;
  }

  return uniqueDeviceId;
}
