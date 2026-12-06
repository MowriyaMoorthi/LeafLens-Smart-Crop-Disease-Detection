import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_controller.dart';

class ChatbotScreen extends StatefulWidget {
  final String? disease;
  final double? confidence;
  final String? severity;

  const ChatbotScreen({
    super.key,
    this.disease,
    this.confidence,
    this.severity,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _speechAvailable = false;
  bool _isListening = false;
  bool _isSending = false;

  String _speechLocaleId = 'en-IN';
  String _ttsLanguage = 'en-IN';

  // Android emulator -> computer localhost.
  // Physical Android phone -> use your computer's LAN IP instead.
  static const String _chatbotApiUrl =
      'http://10.0.2.2:8000/api/v1/chatbot/message';

  final List<Map<String, String>> _messages = [];

  @override
  void initState() {
    super.initState();
    _initializeVoiceFeatures();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  // --------------------------------------------------
  // VOICE INITIALIZATION
  // --------------------------------------------------

  Future<void> _initializeVoiceFeatures() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;

          setState(() {
            _isListening = status == 'listening';
          });
        },
        onError: (error) {
          if (!mounted) return;

          setState(() {
            _isListening = false;
          });
        },
        debugLogging: false,
      );

      if (!mounted) return;

      setState(() {
        _speechAvailable = available;
      });

      if (available) {
        await _configureEnglish();
      }
    } catch (e) {
      debugPrint('Speech initialization error: $e');

      if (!mounted) return;

      setState(() {
        _speechAvailable = false;
        _isListening = false;
      });
    }
  }

  Future<void> _configureEnglish() async {
    _speechLocaleId = await _findSpeechLocale(
      preferredLocales: const ['en-IN', 'en-US', 'en-GB'],
    );

    _ttsLanguage = await _findTtsLanguage(
      preferredLanguages: const ['en-IN', 'en-US', 'en-GB'],
    );

    await _tts.setLanguage(_ttsLanguage);
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }

  Future<void> _configureTamil() async {
    _speechLocaleId = await _findSpeechLocale(
      preferredLocales: const ['ta-IN', 'ta'],
    );

    _ttsLanguage = await _findTtsLanguage(
      preferredLanguages: const ['ta-IN', 'ta'],
    );

    await _tts.setLanguage(_ttsLanguage);
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }

  Future<String> _findSpeechLocale({
    required List<String> preferredLocales,
  }) async {
    try {
      final locales = await _speech.locales();

      for (final preferred in preferredLocales) {
        for (final locale in locales) {
          if (locale.localeId.toLowerCase() == preferred.toLowerCase()) {
            return locale.localeId;
          }
        }
      }

      final systemLocale = await _speech.systemLocale();
      return systemLocale?.localeId ?? preferredLocales.first;
    } catch (e) {
      debugPrint('Speech locale error: $e');
      return preferredLocales.first;
    }
  }

  Future<String> _findTtsLanguage({
    required List<String> preferredLanguages,
  }) async {
    try {
      final languages = await _tts.getLanguages;

      final availableLanguages = languages
          .map((language) => language.toString())
          .toList();

      for (final preferred in preferredLanguages) {
        for (final available in availableLanguages) {
          if (available.toLowerCase() == preferred.toLowerCase()) {
            return available;
          }
        }
      }

      for (final preferred in preferredLanguages) {
        final preferredPrefix = preferred.toLowerCase().split('-').first;

        for (final available in availableLanguages) {
          final availablePrefix = available.toLowerCase().split('-').first;

          if (availablePrefix == preferredPrefix) {
            return available;
          }
        }
      }
    } catch (e) {
      debugPrint('TTS language error: $e');
    }

    return preferredLanguages.first;
  }

  // --------------------------------------------------
  // LANGUAGE SELECTION (synced to app-wide LocaleController)
  // --------------------------------------------------

  Future<void> _changeLanguage(String language) async {
    try {
      if (language == 'Tamil') {
        await LocaleController.instance.setLanguageCode('ta');
        await _configureTamil();
      } else if (language == 'Hindi') {
        await LocaleController.instance.setLanguageCode('hi');
        await _configureEnglish(); // Hindi TTS uses English locale as fallback
      } else {
        await LocaleController.instance.setLanguageCode('en');
        await _configureEnglish();
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.languageChangedSuccess),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      debugPrint('Language change error: $e');
    }
  }

  // --------------------------------------------------
  // VOICE INPUT
  // --------------------------------------------------

  Future<void> _startListening() async {
    if (!_speechAvailable) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.speechRecognitionNotAvailable),
        ),
      );

      return;
    }

    if (_isListening) {
      await _speech.stop();

      if (!mounted) return;

      setState(() {
        _isListening = false;
      });

      return;
    }

    try {
      final started = await _speech.listen(
        onResult: _onSpeechResult,
        listenOptions: stt.SpeechListenOptions(
          localeId: _speechLocaleId,
          partialResults: true,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        ),
      );

      if (!mounted) return;

      setState(() {
        _isListening = started;
      });
    } catch (e) {
      debugPrint('Speech listening error: $e');

      if (!mounted) return;

      setState(() {
        _isListening = false;
      });
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!mounted) return;

    setState(() {
      _controller.text = result.recognizedWords;

      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    });

    if (result.finalResult) {
      _scrollToBottom();
    }
  }

  // --------------------------------------------------
  // VOICE OUTPUT
  // --------------------------------------------------

  Future<void> _speakMessage(String message) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(_ttsLanguage);
      await _tts.speak(message);
    } catch (e) {
      debugPrint('TTS playback error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.voiceNotAvailable)));
    }
  }

  // --------------------------------------------------
  // DETECTED DISEASE CONTEXT
  // --------------------------------------------------

  String _buildMessageForBackend(String userQuestion) {
    if (widget.disease == null || widget.disease!.isEmpty) {
      return userQuestion;
    }

    final confidenceText = widget.confidence != null
        ? 'Confidence: ${widget.confidence!.toStringAsFixed(1)}%. '
        : '';

    final severityText = widget.severity != null
        ? 'Severity: ${widget.severity}. '
        : '';

    return 'Detected crop disease: ${widget.disease}. '
        '$confidenceText'
        '$severityText'
        'User question: $userQuestion';
  }

  // --------------------------------------------------
  // BACKEND CHATBOT API
  // --------------------------------------------------

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();

    if (text.isEmpty || _isSending) return;

    if (_isListening) {
      await _speech.stop();

      if (mounted) {
        setState(() {
          _isListening = false;
        });
      }
    }

    // Capture the previous conversation BEFORE adding
    // the latest user message.
    final previousMessages = _messages
        .where((item) => item['sender'] == 'user' || item['sender'] == 'bot')
        .toList();

    // Backend accepts at most 20 history messages.
    // Keep the most recent 20 messages in their original order.
    final historyForBackend = previousMessages
        .skip(previousMessages.length > 20 ? previousMessages.length - 20 : 0)
        .map((item) => {'sender': item['sender']!, 'message': item['message']!})
        .toList();

    setState(() {
      _messages.add({'sender': 'user', 'message': text});

      _isSending = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      final messageForBackend = _buildMessageForBackend(text);

      final response = await http
          .post(
            Uri.parse(_chatbotApiUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': messageForBackend,
              'history': historyForBackend,
              'language': LocaleController.instance.languageCode,
            }),
          )
          // Allow time for backend retries and Gemini response.
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Invalid chatbot response format.');
        }

        final reply = decoded['reply']?.toString().trim() ?? '';

        if (reply.isEmpty) {
          throw const FormatException('Chatbot returned an empty reply.');
        }

        if (!mounted) return;

        setState(() {
          _messages.add({'sender': 'bot', 'message': reply});
        });
      } else {
        debugPrint('Chatbot server status: ${response.statusCode}');

        if (!mounted) return;

        setState(() {
          _messages.add({'sender': 'bot', 'message': context.l10n.serverError});
        });
      }
    } on http.ClientException catch (e) {
      debugPrint('Chatbot connection error: $e');

      if (!mounted) return;

      setState(() {
        _messages.add({
          'sender': 'bot',
          'message': context.l10n.noInternetConnection,
        });
      });
    } on FormatException catch (e) {
      debugPrint('Chatbot response format error: $e');

      if (!mounted) return;

      setState(() {
        _messages.add({
          'sender': 'bot',
          'message': context.l10n.somethingWentWrong,
        });
      });
    } catch (e) {
      debugPrint('Chatbot API error: $e');

      if (!mounted) return;

      setState(() {
        _messages.add({
          'sender': 'bot',
          'message': context.l10n.somethingWentWrong,
        });
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });

        _scrollToBottom();
      }
    }
  }

  // --------------------------------------------------
  // AUTO SCROLL
  // --------------------------------------------------

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  // --------------------------------------------------
  // CHAT MESSAGE UI
  // --------------------------------------------------

  Widget _buildMessage(Map<String, String> message) {
    final isUser = message['sender'] == 'user';
    final messageText = message['message'] ?? '';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? Colors.green : Colors.green.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SelectableText(
                messageText,
                style: TextStyle(
                  color: isUser ? Colors.white : Colors.black87,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
            if (!isUser) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: messageText.isEmpty
                    ? null
                    : () => _speakMessage(messageText),
                icon: const Icon(Icons.volume_up_rounded, size: 20),
                tooltip: context.l10n.listen,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.chatbotTitle),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: _changeLanguage,
            itemBuilder: (ctx) {
              return [
                PopupMenuItem(value: 'English', child: Text(ctx.l10n.english)),
                PopupMenuItem(value: 'Tamil', child: Text(ctx.l10n.tamil)),
                PopupMenuItem(value: 'Hindi', child: Text(ctx.l10n.hindi)),
              ];
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.isEmpty ? 1 : _messages.length,
              itemBuilder: (context, index) {
                if (_messages.isEmpty) {
                  return _buildMessage({
                    'sender': 'bot',
                    'message': context.l10n.chatbotWelcome,
                  });
                }
                return _buildMessage(_messages[index]);
              },
            ),
          ),

          // Loading indicator
          if (_isSending)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(context.l10n.loading),
                ],
              ),
            ),

          // Message input area
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  // Voice input button
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: _isListening ? Colors.red : Colors.green,
                    child: IconButton(
                      onPressed: _startListening,
                      icon: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        color: Colors.white,
                      ),
                      tooltip: _isListening
                          ? context.l10n.stopListening
                          : context.l10n.voiceInput,
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Text input
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: context.l10n.chatbotHint,
                        prefixIcon: const Icon(Icons.eco),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Send button
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.green,
                    child: IconButton(
                      onPressed: _isSending ? null : _sendMessage,
                      icon: _isSending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
