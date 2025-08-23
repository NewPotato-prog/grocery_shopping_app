import 'package:dio/dio.dart';

// NOTE : Change localhost to 10.0.2.2 if running in android emulator
// change to local ip address if running in physical device
// Don't need to change if running on native device.
final String baseUrl = 'http://10.0.2.2:8000/api';
final dio = Dio(
  BaseOptions(
    baseUrl: baseUrl,
    headers: {'Accept': 'application/json'},
    validateStatus: (status) {
      // Will not throw errors / exceptions for success codes
      // and codes that we're handling gracefully...
      if (status! < 400 || [400, 401, 500].contains(status)) {
        return true;
      }
      return false;
    },
  ),
);
// The user token is the key to accessing almost all of the routes
Options getAuthOptions(token) {
  return Options(headers: {'Authorization': 'Bearer $token'});
}
