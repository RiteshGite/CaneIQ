import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'package:sugar_ai/services/health_api_service.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/providers/locale_provider.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  bool isAnimated;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.isAnimated = false,
  });
}

class AskAiScreen extends ConsumerStatefulWidget {
  const AskAiScreen({super.key});

  @override
  ConsumerState<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends ConsumerState<AskAiScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [];
  final HealthApiService _apiService = HealthApiService();
  final LocalFieldStorageService _storageService = LocalFieldStorageService();
  final ScrollController _scrollController = ScrollController();

  bool _isLoadingContext = true;
  bool _isTyping = false;
  Map<String, dynamic> _farmContext = {};

  @override
  void initState() {
    super.initState();
    _fetchFarmContext();
  }

  Future<void> _fetchFarmContext() async {
    try {
      final fields = await _storageService.getAllFields();
      if (fields.isEmpty) {
        setState(() {
          _isLoadingContext = false;
          _farmContext = {"status": "No farms mapped yet"};
        });
        return;
      }

      final FieldBoundary latestField = fields.first;

      double sumLat = 0, sumLon = 0;
      for (var p in latestField.points) {
        sumLat += p.latitude;
        sumLon += p.longitude;
      }
      final double centerLat = sumLat / latestField.points.length;
      final double centerLon = sumLon / latestField.points.length;

      final responses = await Future.wait([
        _apiService
            .getCurrentWeather(centerLat, centerLon)
            .catchError((_) => <String, dynamic>{}),
        _apiService
            .analyzeHealth(latestField.points)
            .catchError((_) => <String, dynamic>{}),
      ]);

      setState(() {
        _farmContext = {
          "farm_name": latestField.name,
          "lat": centerLat,
          "lon": centerLon,
          "weather": responses[0],
          "health": responses[1],
        };
        _isLoadingContext = false;
      });
    } catch (e) {
      debugPrint("Error fetching context for AI: $e");
      setState(() {
        _isLoadingContext = false;
        _farmContext = {"error": "Could not fetch active farm data"};
      });
    }
  }

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final userText = _controller.text.trim();
    _controller.clear();

    setState(() {
      _messages.add(ChatMessage(text: userText, isUser: true));
      _isTyping = true;
    });

    _scrollToBottom();

    try {
      final locale = ref.read(localeProvider);
      final languageCode = locale.languageCode;

      String promptText = userText;
      if (languageCode == 'mr') {
        promptText =
            "$userText\n\n(IMPORTANT: Please reply to this entirely in Marathi language)";
      } else if (languageCode == 'hi') {
        promptText =
            "$userText\n\n(IMPORTANT: Please reply to this entirely in Hindi language)";
      } else {
        promptText =
            "$userText\n\n(IMPORTANT: Please reply to this entirely in English)";
      }

      final response = await _apiService.sendChatMessage(
        promptText,
        _farmContext,
      );

      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            text:
                response['answer'] ?? "I'm sorry, I couldn't understand that.",
            isUser: false,
          ),
        );
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            text:
                "Error reaching the intelligence server. Please try again later.",
            isUser: false,
          ),
        );
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              message.isUser
                  ? AppTheme.leafGreen.withValues(alpha: 0.9)
                  : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(message.isUser ? 20 : 0),
            bottomRight: Radius.circular(message.isUser ? 0 : 20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child:
            message.isUser || message.isAnimated
                ? (message.isUser
                    ? Text(
                      message.text,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    )
                    : MarkdownBody(
                      data: message.text,
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(fontSize: 15, color: Colors.black87),
                        strong: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ))
                : _AnimatedMessageBubble(
                  message: message,
                  onAnimationComplete: () {
                    if (mounted) {
                      setState(() {
                        message.isAnimated = true;
                      });
                    }
                  },
                ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Ask AI', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.forestGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isLoadingContext)
            const Padding(
              padding: EdgeInsets.only(right: 20),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child:
                _messages.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.smart_toy_outlined,
                            size: 60,
                            color: AppTheme.forestGreen.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "How can I help with your farm today?",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                    : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.only(top: 10, bottom: 20),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return _buildMessageBubble(_messages[index]);
                      },
                    ),
          ),

          if (_isTyping)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "AI is thinking...",
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Color.fromARGB(255, 34, 34, 34),
                  ),
                ),
              ),
            ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  offset: const Offset(0, -2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: "Ask about fertilizers, diseases...",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppTheme.forestGreen,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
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

class _AnimatedMessageBubble extends StatefulWidget {
  final ChatMessage message;
  final VoidCallback onAnimationComplete;

  const _AnimatedMessageBubble({
    required this.message,
    required this.onAnimationComplete,
  });

  @override
  State<_AnimatedMessageBubble> createState() => _AnimatedMessageBubbleState();
}

class _AnimatedMessageBubbleState extends State<_AnimatedMessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _characterCount;

  @override
  void initState() {
    super.initState();
    // 20ms per character, min 500ms, max 3000ms
    int durationMs = widget.message.text.length * 20;
    if (durationMs > 3000) durationMs = 3000;
    if (durationMs < 500) durationMs = 500;

    _controller = AnimationController(
      duration: Duration(milliseconds: durationMs),
      vsync: this,
    );
    _characterCount = StepTween(
      begin: 0,
      end: widget.message.text.length,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _characterCount,
      builder: (context, child) {
        String visibleString = widget.message.text.substring(
          0,
          _characterCount.value,
        );
        return MarkdownBody(
          data: visibleString,
          styleSheet: MarkdownStyleSheet(
            p: const TextStyle(fontSize: 15, color: Colors.black87),
            strong: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        );
      },
    );
  }
}
