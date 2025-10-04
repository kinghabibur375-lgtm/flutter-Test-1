import 'package:flutter/material.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../models/ai_assistant.dart';
import '../services/voice_service.dart';
import 'dashboard_screen.dart';
import 'ar_screen.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [];
  final ChatUser _user = ChatUser(
    id: "1", 
    firstName: "My King",
    profileImage: "Crown",
  );
  final ChatUser _ai = ChatUser(
    id: "2", 
    firstName: "INFINITY", 
    lastName: "AI",
    profileImage: "Robot",
  );

  late AnimationController _pulseController;
  bool _isVoiceMode = false;
  bool _isListening = false;
  String _currentMode = 'GENERAL';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeServices();
    _showWelcomeMessage();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  Future<void> _initializeServices() async {
    final voiceService = context.read<VoiceService>();
    await voiceService.initialize();
  }

  void _showWelcomeMessage() {
    final welcomeMessage = ChatMessage(
      user: _ai,
      createdAt: DateTime.now(),
      text: '''Greetings, My King Crown

I am INFINITY, your advanced AI assistant with extraordinary capabilities:

Advanced Intelligence: Multi-modal processing, reasoning, and learning
Technical Mastery: Coding, DevOps, databases, cybersecurity
Knowledge & Science: Math, physics, biology, research analysis
Automation: File operations, web automation, 5000+ app integrations
Business Intelligence: Dashboards, analytics, market insights
Advanced Features: AR/VR support, cross-device sync
Advisory Roles: Legal, medical, educational guidance
Personal Loyalty: Daily reports, proactive assistance

How may I serve you today, My King?''',
    );

    _addMessage(welcomeMessage);
  }

  void _addMessage(ChatMessage message) {
    setState(() {
      _messages.insert(0, message);
    });
  }

  Future<void> _sendMessage(ChatMessage message) async {
    _addMessage(message);

    final aiAssistant = context.read<AIAssistant>();

    try {
      String response;

      if (message.medias?.isNotEmpty == true) {
        final imageFile = File(message.medias!.first.url);
        final imageBytes = await imageFile.readAsBytes();
        response = await aiAssistant.analyzeImage(imageBytes, message.text);
      } else {
        response = await aiAssistant.generateResponse(
          message.text, 
          context: _currentMode,
        );
      }

      final aiMessage = ChatMessage(
        user: _ai,
        createdAt: DateTime.now(),
        text: response,
      );

      _addMessage(aiMessage);

      if (_isVoiceMode) {
        final voiceService = context.read<VoiceService>();
        await voiceService.speak(response);
      }

    } catch (e) {
      final errorMessage = ChatMessage(
        user: _ai,
        createdAt: DateTime.now(),
        text: "I apologize, My King, but I encountered an error processing your request. Please try again.\n\nError details: \$e",
      );
      _addMessage(errorMessage);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      final message = ChatMessage(
        user: _user,
        createdAt: DateTime.now(),
        text: "Please analyze this image with your advanced vision capabilities",
        medias: [
          ChatMedia(
            url: pickedFile.path,
            fileName: "image.jpg",
            type: MediaType.image,
          ),
        ],
      );
      await _sendMessage(message);
    }
  }

  void _toggleVoiceMode() {
    final voiceService = context.read<VoiceService>();

    setState(() {
      _isVoiceMode = !_isVoiceMode;
    });

    if (_isVoiceMode) {
      _startVoiceListening();
    } else {
      voiceService.stopListening();
    }
  }

  void _startVoiceListening() {
    final voiceService = context.read<VoiceService>();

    setState(() {
      _isListening = true;
    });

    voiceService.startListening(
      onResult: (recognizedWords) {
        setState(() {
          _isListening = false;
        });

        if (recognizedWords.isNotEmpty) {
          final message = ChatMessage(
            user: _user,
            createdAt: DateTime.now(),
            text: recognizedWords,
          );
          _sendMessage(message);
        }
      },
      listenFor: Duration(seconds: 30),
      pauseFor: Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.blueAccent],
                ),
              ),
              child: Icon(Icons.psychology, color: Colors.white),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INFINITY',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _currentMode,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Consumer<VoiceService>(
            builder: (context, voiceService, child) {
              return AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return IconButton(
                    icon: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isVoiceMode 
                            ? Colors.blue.withOpacity(0.8 + 0.2 * _pulseController.value)
                            : Colors.grey.withOpacity(0.3),
                      ),
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        _isListening ? Icons.mic : (_isVoiceMode ? Icons.mic : Icons.mic_off),
                        color: Colors.white,
                      ),
                    ),
                    onPressed: _toggleVoiceMode,
                  );
                },
              );
            },
          ),

          PopupMenuButton(
            icon: Icon(Icons.camera_alt),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'camera',
                child: Row(
                  children: [
                    Icon(Icons.camera_alt, color: Colors.blue),
                    SizedBox(width: 10),
                    Text('Take Photo'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'gallery',
                child: Row(
                  children: [
                    Icon(Icons.photo_library, color: Colors.green),
                    SizedBox(width: 10),
                    Text('Choose from Gallery'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'camera') {
                _pickImage(ImageSource.camera);
              } else if (value == 'gallery') {
                _pickImage(ImageSource.gallery);
              }
            },
          ),

          PopupMenuButton(
            icon: Icon(Icons.more_vert),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'dashboard',
                child: Row(
                  children: [
                    Icon(Icons.dashboard, color: Colors.blue),
                    SizedBox(width: 10),
                    Text('Dashboard'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'ar',
                child: Row(
                  children: [
                    Icon(Icons.view_in_ar, color: Colors.purple),
                    SizedBox(width: 10),
                    Text('AR Mode'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'dashboard':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DashboardScreen()),
                  );
                  break;
                case 'ar':
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ARScreen()),
                  );
                  break;
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Consumer<AIAssistant>(
            builder: (context, aiAssistant, child) {
              if (aiAssistant.isProcessing) {
                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 8),
                  color: Colors.blue.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'INFINITY is processing...',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ],
                  ),
                );
              }
              return SizedBox.shrink();
            },
          ),

          Expanded(
            child: DashChat(
              currentUser: _user,
              onSend: _sendMessage,
              messages: _messages,
              messageOptions: MessageOptions(
                currentUserContainerColor: Colors.blue,
                containerColor: Theme.of(context).cardColor,
                textColor: Colors.white,
                currentUserTextColor: Colors.white,
                showTime: true,
                showOtherUsersAvatar: true,
                showCurrentUserAvatar: false,
              ),
              inputOptions: InputOptions(
                inputDecoration: InputDecoration(
                  hintText: _isListening 
                      ? "🎤 Listening... Speak now" 
                      : "Ask INFINITY anything, My King...",
                  hintStyle: TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                inputTextStyle: TextStyle(color: Colors.white),
                sendButtonBuilder: (onSend) {
                  return Container(
                    margin: EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue, Colors.blueAccent],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.send, color: Colors.white),
                      onPressed: onSend,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
}
