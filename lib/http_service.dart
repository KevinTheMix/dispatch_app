import 'dart:convert';
import 'package:http/http.dart' as http;

// Simplified from https://www.digitalocean.com/community/tutorials/flutter-flutter-http
class HttpService {
  // @K: information on how I setup this connection to the backend in the .NET Core solution.
  Future<void> post(String controller, String action, {String port = "5000", Map<String, String>? queryParameters, Object? body}) async {
    // See [URI vs URL](https://www.javatpoint.com/uri-vs-url).
    // const String scheme = 'http:';  // eg 'mailto:' (notice it does not contain '//' itself).
    final String authority = '192.168.1.14:$port'; // contains (potential) userinfo + host + port
    final String path = '/api/$controller/$action';  // '/' path segments.
    // const String queryParameters = '';  // comes after '?'
    // const String fragment = ''; // comes after '#'
    
    // queryParameters MUST be Map<String, String>. Flutter will take care of parsing those strings to ad hoc types when posting the query.
    // See https://stackoverflow.com/a/66877701/3559724
    Uri uri = Uri.http(authority, path, queryParameters);  // There's also an .https(…) method.
    // Uri uri = Uri.parse("$scheme//$authority$path${query.isEmpty ? '' : '?$query'}${fragment.isEmpty ? '' : '#$fragment'}");

    http.Response response = await http.post(uri);
    if (response.statusCode == 200) { print('$action-ed'); }
    else { throw "Unable to $action"; }
  }

  Future<String> get(String controller, String action, {String port = "5000"}) async {
    // const String scheme = 'http:';  // eg 'mailto:' (notice it does not contain '//' itself).
    final String authority = '192.168.1.14:$port'; // contains (potential) userinfo + host + port
    final String path = '/api/$controller/$action';  // '/' path segments.
    // const String query = '';  // comes after '?'
    // const String fragment = ''; // comes after '#'
    Uri uri = Uri.http(authority, path);  // There's also an .https(…) method.
    http.Response response = await http.get(uri);
    return response.body;
  }
}