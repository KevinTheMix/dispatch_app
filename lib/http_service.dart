import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Calls the .NET Core backend on the local network.
///
/// Simplified from https://www.digitalocean.com/community/tutorials/flutter-flutter-http
class HttpService {
  // See the backend solution for how this connection is set up.
  // Set at build time: --dart-define=BACKEND_AUTHORITY=<ip>:<port> (see README).
  static const String _authority = String.fromEnvironment('BACKEND_AUTHORITY', defaultValue: '192.168.0.10:5000');

  Future<void> post(String controller, String action, {Map<String, String>? queryParameters}) async {
    final response = await http.post(_uri(controller, action, queryParameters));
    if (response.statusCode != 200) {
      throw Exception('$action failed with HTTP ${response.statusCode}');
    }
    debugPrint('$action-ed ${queryParameters ?? ''}');
  }

  Future<String> get(String controller, String action) async {
    final response = await http.get(_uri(controller, action));
    if (response.statusCode != 200) {
      throw Exception('$action failed with HTTP ${response.statusCode}');
    }
    return response.body;
  }

  Uri _uri(String controller, String action, [Map<String, String>? queryParameters]) => Uri.http(_authority, '/api/$controller/$action', queryParameters);
}
