// All requests to the backend go through this file.
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Address of the backend.
//   Chrome or Windows:  http://localhost:8000
//   Android emulator:   http://10.0.2.2:8000
const String apiUrl = 'http://localhost:8000';

String? token;
Map<String, dynamic>? currentUser;

class ApiError implements Exception {
  final String message;
  ApiError(this.message);

  @override
  String toString() => message;
}

// Reads the login that was saved the last time the app was used.
Future<void> loadSavedLogin() async {
  final prefs = await SharedPreferences.getInstance();
  token = prefs.getString('token');
  final userText = prefs.getString('user');
  if (userText != null) {
    currentUser = jsonDecode(userText);
  }
}

Future<void> saveLogin(String newToken, Map<String, dynamic> user) async {
  token = newToken;
  currentUser = user;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('token', newToken);
  await prefs.setString('user', jsonEncode(user));
}

Future<void> logout() async {
  token = null;
  currentUser = null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('token');
  await prefs.remove('user');
}

Map<String, String> headers() {
  final result = {'Content-Type': 'application/json'};
  if (token != null) {
    result['Authorization'] = 'Bearer $token';
  }
  return result;
}

// Turns the answer of the server into data, or throws an ApiError with the message.
dynamic readAnswer(http.Response response) {
  final data = jsonDecode(utf8.decode(response.bodyBytes));
  if (response.statusCode >= 400) {
    final detail = data is Map ? data['detail'] : null;
    throw ApiError(detail is String ? detail : 'Something went wrong. Please try again.');
  }
  return data;
}

Future<dynamic> apiGet(String path) async {
  try {
    final response = await http.get(Uri.parse(apiUrl + path), headers: headers());
    return readAnswer(response);
  } on http.ClientException {
    throw ApiError('Cannot reach the server. Is the backend running?');
  }
}

Future<dynamic> apiPost(String path, [Map<String, dynamic>? body]) async {
  try {
    final response = await http.post(Uri.parse(apiUrl + path),
        headers: headers(), body: jsonEncode(body ?? {}));
    return readAnswer(response);
  } on http.ClientException {
    throw ApiError('Cannot reach the server. Is the backend running?');
  }
}