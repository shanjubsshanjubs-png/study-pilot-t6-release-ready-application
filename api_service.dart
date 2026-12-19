import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/remote_task.dart';

/// A readable error that screens can show directly to the user.
class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// REST client for the public JSONPlaceholder demo API.
class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  static const String _base = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client = http.Client();

  /// When true every request fails immediately (used for the offline demo).
  bool forceOffline = false;

  /// GET /todos
  Future<List<RemoteTask>> fetchTasks() {
    return guard(() async {
      final response = await _client
          .get(Uri.parse('$_base/todos?userId=1'))
          .timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException('Server error (${response.statusCode})');
      }
      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((item) => RemoteTask.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  /// POST /todos - returns the id the server assigned.
  Future<int> createTask({required String title, required bool completed}) {
    return guard(() async {
      final response = await _client
          .post(
            Uri.parse('$_base/todos'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'title': title,
              'completed': completed,
              'userId': 1,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 201) {
        throw ApiException('Server error (${response.statusCode})');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['id'] as int;
    });
  }

  /// POST /posts - sends one queued change to the server.
  Future<void> pushChange(Map<String, dynamic> change) {
    return guard(() async {
      final response = await _client
          .post(
            Uri.parse('$_base/posts'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'title': '${change['action']} ${change['title']}',
              'body': jsonEncode(change),
              'userId': 1,
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 201) {
        throw ApiException('Server error (${response.statusCode})');
      }
    });
  }

  /// Cheap request used to check whether the server is reachable again.
  Future<void> ping() {
    return guard(() async {
      final response =
          await _client.get(Uri.parse('$_base/todos/1')).timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException('Server error (${response.statusCode})');
      }
    });
  }

  /// Turns any failure into an [ApiException] with a friendly message.
  Future<T> guard<T>(Future<T> Function() action) async {
    if (forceOffline) {
      throw ApiException('Offline mode is on.');
    }
    try {
      return await action();
    } on TimeoutException {
      throw ApiException('The request timed out. Check your connection.');
    } on ApiException {
      rethrow;
    } on http.ClientException {
      throw ApiException('No internet connection.');
    } on FormatException {
      throw ApiException('Unexpected response from the server.');
    } catch (_) {
      throw ApiException('Something went wrong. Please try again.');
    }
  }
}
