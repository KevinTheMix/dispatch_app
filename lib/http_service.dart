import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Calls the .NET Core backend on the local network.
///
/// Simplified from https://www.digitalocean.com/community/tutorials/flutter-flutter-http
class HttpService {
  // @K: see the .NET Core solution for how this connection is set up.
  static const String _authority = '192.168.1.14:5000';

  Future<void> post(String controller, String action,
      {Map<String, String>? queryParameters}) async {
    final response =
        await http.post(_uri(controller, action, queryParameters));
    if (response.statusCode != 200) {
      throw Exception('Unable to $action');
    }
    debugPrint('$action-ed ${queryParameters ?? ''}');
  }

  Future<String> get(String controller, String action) async {
    final response = await http.get(_uri(controller, action));
    return response.body;
  }

  Uri _uri(String controller, String action, [Map<String, String>? queryParameters]) => Uri.http(_authority, '/api/$controller/$action', queryParameters);
}
