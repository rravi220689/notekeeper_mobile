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

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data.containsKey('access')) {
          await setTokens(data['access'], data['refresh']);
          return data;
        }
      }
    } catch (_) {
      // Offline fallback indicator
    }
    return null;
  }

  // Auth: Register via REST API
  static Future<Map<String, dynamic>?> registerApi(
      String email, String password, String name) async {
    final baseUrl = (await discoverOnlineBaseUrl()) ?? (await getBaseUrl());
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    try {
      final response = await http
          .post(
            Uri.parse('$cleanUrl/api/auth/register/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password, 'name': name}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          if (data.containsKey('access')) {
            await setTokens(data['access'], data['refresh']);
          }
          return data;
        }
      }
    } catch (_) {
      // Offline fallback
    }
    return null;
  }

  // Notes API: Fetch notes list
  static Future<List<dynamic>?> fetchNotesApi() async {
    final baseUrl = await getBaseUrl();
    final token = await getToken();

    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    try {
      final headers = {'Content-Type': 'application/json'};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await http.get(
        Uri.parse('$cleanUrl/api/notes/'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) return data;
        if (data is Map && data.containsKey('results')) return data['results'];
      }
    } catch (_) {}
    return null;
  }

  // Create Note API
  static Future<bool> createNoteApi(Note note) async {
    final baseUrl = await getBaseUrl();
    final token = await getToken();
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    try {
      final headers = {'Content-Type': 'application/json'};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await http.post(
        Uri.parse('$cleanUrl/api/notes/'),
        headers: headers,
        body: jsonEncode(note.toJsonApi()),
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // Update Note API
  static Future<bool> updateNoteApi(Note note) async {
    if (note.id == null) return false;
    final baseUrl = await getBaseUrl();
    final token = await getToken();
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    try {
      final headers = {'Content-Type': 'application/json'};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await http.put(
        Uri.parse('$cleanUrl/api/notes/${note.id}/'),
        headers: headers,
        body: jsonEncode(note.toJsonApi()),
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // Bi-Directional Auto Sync Engine
  static Future<bool> syncNotesWithServer() async {
    final isOnline = await testConnection(await getBaseUrl());
    if (!isOnline) return false;

    try {
      // 1. Push local unsynced notes to API server
      final unsynced = await DatabaseHelper.instance.getUnsyncedNotes();
      for (var localNote in unsynced) {
        final success = await createNoteApi(localNote);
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
    final baseUrl = await getBaseUrl();
    final token = await getToken();
    final cleanUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

    try {
      final headers = {'Content-Type': 'application/json'};
      if (token != null) headers['Authorization'] = 'Bearer $token';

      final response = await http
          .post(
            Uri.parse('$cleanUrl/api/notes/$noteId/send-mail/'),
            headers: headers,
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
