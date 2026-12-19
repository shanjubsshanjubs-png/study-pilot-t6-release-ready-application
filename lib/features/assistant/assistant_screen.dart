import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/services/gemini_service.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final GeminiService _gemini = GeminiService();

  String _answer = '';
  bool _loading = false;

  Future<void> _askAI() async {
    final question = _controller.text.trim();

    if (question.isEmpty || _loading) return;

    setState(() {
      _loading = true;
      _answer = '';
    });

    try {
      final result = await _gemini.ask(question);

      if (!mounted) return;

      setState(() {
        _answer = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _answer = 'Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: _answer.isEmpty
                  ? const Center(
                      child: Text(
                        'Ask StudyPilot AI anything about your studies.',
                      ),
                    )
                  : SelectableText(_answer),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !_loading,
                    onSubmitted: (_) => _askAI(),
                    decoration: const InputDecoration(
                      hintText: 'Ask about your studies...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _loading ? null : _askAI,
                  icon: _loading
                      ? const CircularProgressIndicator()
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}