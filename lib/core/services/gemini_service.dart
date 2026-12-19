import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _apiKey =
      String.fromEnvironment('GEMINI_API_KEY');

  static const String _model = 'gemini-3.8-flash';

  Future<String> ask(String question) async {
    if (_apiKey.isEmpty) {
      throw Exception('Gemini API key is not configured.');
    }

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/'
      'models/$_model:generateContent',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': _apiKey,
      },
      body: jsonEncode({
        'systemInstruction': {
          'parts': [
            {
              'text':
                  'You are StudyPilot AI, a helpful student productivity assistant. '
                  'Help students plan studies, prioritize deadlines, '
                  'break assignments into smaller tasks, and understand concepts. '
                  'Give clear, practical answers.'
            }
          ]
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': question}
            ]
          }
        ]
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini error: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final answer = data['candidates']?[0]?['content']?['parts']?[0]?['text'];

    if (answer == null) {
      throw Exception('No response received from Gemini.');
    }

    return answer.toString();
  }
}