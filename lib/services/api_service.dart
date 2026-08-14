import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';
import 'database_helper.dart';

class ApiService {
  static const String keyApiBaseUrl = 'api_base_url';
  static const String keyAccessToken = 'api_access_token';
  static const String keyRefreshToken = 'api_refresh_token';

  static List<String> get candidateUrls => [
        'http://rravi.ddns.net:4000',
        'http://rravi.ddns.net:4001',
        'http://10.0.2.2:8001',
        'http://localhost:8001',
        'http://127.0.0.1:8001',
      ];

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(keyApiBaseUrl);
    if (saved != null && saved.isNotEmpty) {
      return saved;
    }
    return 'http://rravi.ddns.net:4000';
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyApiBaseUrl, url);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyAccessToken);
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyRefreshToken);
  }

  static Future<void> setTokens(String access, String? refresh) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyAccessToken, access);
    if (refresh != null) {
      await prefs.setString(keyRefreshToken, refresh);
    }
  }

  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyAccessToken);
    await prefs.remove(keyRefreshToken);
  }

  static Future<String?> discoverOnlineBaseUrl() async {
    final saved = await getBaseUrl();
    final list = [saved, ...candidateUrls];

    for (final url in list) {
      final clean = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
      if (await testConnection(clean)) {
        await setBaseUrl(clean);
        return clean;
      }
    }
    return null;
  }

  static Future<bool> testConnection(String url) async {
    try {
      final cleanUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
      final response = await http
          .get(Uri.parse('$cleanUrl/api/status/ping/'))
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Refresh Token
  static Future<bool> refreshAccessToken() async {
    final baseUrl = await getBaseUrl();
    final refresh = await getRefreshToken();
    if (refresh == null) return false;

    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    try {
      final response = await http
          .post(
            Uri.parse('$cleanUrl/api/auth/refresh/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh': refresh}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey('access')) {
          await setTokens(data['access'], refresh);
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  // Auth: Login via REST API
  static Future<Map<String, dynamic>?> loginApi(String email, String password) async {
    final baseUrl = (await discoverOnlineBaseUrl()) ?? (await getBaseUrl());
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    try {
      final response = await http
          .post(
            Uri.parse('$cleanUrl/api/auth/login/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data is Map<String, dynamic> && data.containsKey('access')) {
          await setTokens(data['access'], data['refresh']);
          return data;
        }
      } else if (data is Map<String, dynamic>) {
        return {'error': data['detail'] ?? data['error'] ?? 'Invalid credentials.'};
      }
    } catch (_) {
      return {'error': 'Cannot connect to server.'};
    }
    return null;
  }

  // Auth: Register via REST API
  static Future<Map<String, dynamic>?> registerApi(
      String email, String password, String firstName, String lastName) async {
    final baseUrl = (await discoverOnlineBaseUrl()) ?? (await getBaseUrl());
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    try {
      final response = await http
          .post(
            Uri.parse('$cleanUrl/api/auth/register/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'first_name': firstName,
              'last_name': lastName,
              'email': email,
              'password': password,
              'confirm_password': password,
            }),
          )
          .timeout(const Duration(seconds: 5));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data is Map<String, dynamic>) {
          if (data.containsKey('access')) {
            await setTokens(data['access'], data['refresh']);
          }
          return data;
        }
      } else if (data is Map<String, dynamic>) {
        final err = data['email'] ?? data['error'] ?? 'Registration failed.';
        return {'error': err is List ? err[0] : err.toString()};
      }
    } catch (_) {
      return {'error': 'Cannot connect to server.'};
    }
    return null;
  }

  // Auth: Forgot Password API
  static Future<bool> forgotPasswordApi(String email) async {
    final baseUrl = await getBaseUrl();
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    try {
      final response = await http
          .post(
            Uri.parse('$cleanUrl/api/auth/forgot-password/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Helper for authorized API GET/POST/PUT/DELETE
  static Future<http.Response?> _authedRequest(
      String method, String endpointPath, {Map<String, dynamic>? body}) async {
    final baseUrl = await getBaseUrl();
    var token = await getToken();
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final url = Uri.parse('$cleanUrl$endpointPath');

    Map<String, String> headers = {'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    try {
      http.Response response;
      if (method == 'POST') {
        response = await http.post(url, headers: headers, body: body != null ? jsonEncode(body) : null).timeout(const Duration(seconds: 5));
      } else if (method == 'PUT' || method == 'PATCH') {
        response = await http.put(url, headers: headers, body: body != null ? jsonEncode(body) : null).timeout(const Duration(seconds: 5));
      } else if (method == 'DELETE') {
        response = await http.delete(url, headers: headers).timeout(const Duration(seconds: 5));
      } else {
        response = await http.get(url, headers: headers).timeout(const Duration(seconds: 5));
      }

      if (response.statusCode == 401) {
        final refreshed = await refreshAccessToken();
        if (refreshed) {
          token = await getToken();
          headers['Authorization'] = 'Bearer $token';
          if (method == 'POST') {
            return await http.post(url, headers: headers, body: body != null ? jsonEncode(body) : null).timeout(const Duration(seconds: 5));
          } else if (method == 'PUT' || method == 'PATCH') {
            return await http.put(url, headers: headers, body: body != null ? jsonEncode(body) : null).timeout(const Duration(seconds: 5));
          } else if (method == 'DELETE') {
            return await http.delete(url, headers: headers).timeout(const Duration(seconds: 5));
          } else {
            return await http.get(url, headers: headers).timeout(const Duration(seconds: 5));
          }
        }
      }
      return response;
    } catch (_) {
      return null;
    }
  }

  // Notes API: Fetch notes list
  static Future<List<dynamic>?> fetchNotesApi() async {
    final resp = await _authedRequest('GET', '/api/notes/');
    if (resp != null && resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      if (data is List) return data;
      if (data is Map && data.containsKey('results')) return data['results'];
    }
    return null;
  }

  // Create Note API
  static Future<bool> createNoteApi(Note note) async {
    final resp = await _authedRequest('POST', '/api/notes/', body: note.toJsonApi());
    return resp != null && (resp.statusCode == 200 || resp.statusCode == 201);
  }

  // Update Note API
  static Future<bool> updateNoteApi(Note note) async {
    if (note.id == null) return false;
    final resp = await _authedRequest('PUT', '/api/notes/${note.id}/', body: note.toJsonApi());
    return resp != null && (resp.statusCode == 200 || resp.statusCode == 201);
  }

  // Toggle Pin API
  static Future<bool> togglePinApi(int noteId) async {
    final resp = await _authedRequest('POST', '/api/notes/$noteId/toggle-pin/');
    return resp != null && (resp.statusCode == 200 || resp.statusCode == 201);
  }

  // Toggle Archive API
  static Future<bool> toggleArchiveApi(int noteId) async {
    final resp = await _authedRequest('POST', '/api/notes/$noteId/toggle-archive/');
    return resp != null && (resp.statusCode == 200 || resp.statusCode == 201);
  }

  // Delete Note API
  static Future<bool> deleteNoteApi(int noteId) async {
    final resp = await _authedRequest('DELETE', '/api/notes/$noteId/');
    return resp != null && (resp.statusCode == 200 || resp.statusCode == 204);
  }

  // Bi-Directional Auto Sync Engine
  static Future<bool> syncNotesWithServer() async {
    final isOnline = await testConnection(await getBaseUrl());
    if (!isOnline) return false;

    try {
      // 1. Push local unsynced notes to API server
      final unsynced = await DatabaseHelper.instance.getUnsyncedNotes();
      for (var localNote in unsynced) {
        bool success = false;
        if (localNote.id != null) {
          success = await updateNoteApi(localNote);
          if (!success) {
            success = await createNoteApi(localNote);
          }
        } else {
          success = await createNoteApi(localNote);
        }
        if (success && localNote.id != null) {
          await DatabaseHelper.instance.markAsSynced(localNote.id!);
        }
      }

      // 2. Fetch remote notes from API server and update local SQLite
      final remoteList = await fetchNotesApi();
      if (remoteList != null) {
        final List<Note> parsedRemote = [];
        for (var item in remoteList) {
          if (item is Map<String, dynamic>) {
            parsedRemote.add(Note.fromMap(item));
          }
        }
        if (parsedRemote.isNotEmpty) {
          await DatabaseHelper.instance.upsertRemoteNotes(parsedRemote);
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  // Send note by Email API
  static Future<bool> sendNoteEmailApi(int noteId, String email) async {
    final resp = await _authedRequest('POST', '/api/notes/$noteId/send-mail/', body: {'email': email});
    return resp != null && (resp.statusCode == 200 || resp.statusCode == 201);
  }
}

