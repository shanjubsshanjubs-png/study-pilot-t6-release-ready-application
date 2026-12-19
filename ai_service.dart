import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/task_item.dart';
import '../utils/date_format.dart';
import 'api_service.dart';
import 'local_planner.dart';

/// Answers the student's questions about their tasks.
///
/// * Without an API key it uses the built-in [LocalPlanner].
/// * With a Gemini API key it asks a real AI model, sending the task list as
///   context. The key is kept in memory only: it is never saved or uploaded.
class AiService extends ChangeNotifier {
  AiService._();

  static final AiService instance = AiService._();

  /// Change this name if Google retires the model.
  static const String model = 'gemini-3.5-flash';
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models';

  final http.Client _client = http.Client();
  String? _apiKey;

  bool get usesModel => _apiKey != null && _apiKey!.isNotEmpty;
  String get modeLabel =>
      usesModel ? 'AI model: Gemini ($model)' : 'Built-in smart planner';

  void setApiKey(String? key) {
    final trimmed = key?.trim();
    _apiKey = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    notifyListeners();
  }

  Future<String> ask(String question, List<TaskItem> tasks) async {
    if (!usesModel) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return LocalPlanner.answer(question, tasks);
    }

    final key = _apiKey!;
    return ApiService.instance.guard(() async {
      final response = await _client
          .post(
            Uri.parse('$_endpoint/$model:generateContent'),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': key,
            },
            body: jsonEncode({
              'systemInstruction': {
                'parts': [
                  {'text': _systemPrompt(tasks)},
                ],
              },
              'contents': [
                {
                  'role': 'user',
                  'parts': [
                    {'text': question},
                  ],
                },
              ],
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 400 || response.statusCode == 403) {
        throw ApiException('The API key or request was rejected. Check the key and try again.');
      }
      if (response.statusCode == 404) {
        throw ApiException('The AI model was not found. Update the model name in ai_service.dart.');
      }
      if (response.statusCode == 429) {
        throw ApiException('Too many requests. Wait a moment and try again.');
      }
      if (response.statusCode != 200) {
        throw ApiException('AI service error (${response.statusCode}).');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>? ?? const [];
      if (candidates.isEmpty) {
        throw ApiException('The AI did not return an answer.');
      }
      final content =
          (candidates.first as Map<String, dynamic>)['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>? ?? const [];
      final text = parts
          .map((part) => (part as Map<String, dynamic>)['text'] as String? ?? '')
          .join()
          .trim();
      if (text.isEmpty) {
        throw ApiException('The AI did not return an answer.');
      }
      return text;
    });
  }

  String _systemPrompt(List<TaskItem> tasks) {
    final lines = tasks.isEmpty
        ? 'The student has no tasks.'
        : tasks
            .map((t) =>
                '- ${t.title} | ${t.subject} | due ${formatDue(t.due)} | ${t.priority.name} priority | ${t.done ? 'done' : 'pending'}')
            .join('\n');
    return 'You are StudyPilot, a friendly study assistant inside a student '
        'productivity app. Answer in at most 120 words and use plain text. '
        'When you talk about the student\'s tasks, use only the list below.\n\n'
        'Current time: ${formatDue(DateTime.now())}\n\nTasks:\n$lines';
  }
}
