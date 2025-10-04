import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:typed_data';

class AIAssistant extends ChangeNotifier {
  static const String _apiKey = 'AIzaSyDR5Sn_iPWF4anMs6D0ckoRkAekSb8H4ss';
  late final GenerativeModel _model;
  late final GenerativeModel _visionModel;

  bool _isInitialized = false;
  bool _isProcessing = false;
  String _lastError = '';

  AIAssistant() {
    _initializeModels();
  }

  void _initializeModels() {
    try {
      _model = GenerativeModel(
        model: 'gemini-1.5-pro',
        apiKey: _apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 2048,
        ),
      );

      _visionModel = GenerativeModel(
        model: 'gemini-1.5-pro-vision',
        apiKey: _apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.4,
          topK: 32,
          topP: 1,
          maxOutputTokens: 2048,
        ),
      );

      _isInitialized = true;
    } catch (e) {
      _lastError = 'Failed to initialize AI models: \$e';
      print(_lastError);
    }
  }

  bool get isInitialized => _isInitialized;
  bool get isProcessing => _isProcessing;
  String get lastError => _lastError;

  Future<String> generateResponse(String prompt, {String? context, String? mode}) async {
    if (!_isInitialized) {
      return 'AI models are not initialized. Please check your API key.';
    }

    _isProcessing = true;
    _lastError = '';
    notifyListeners();

    try {
      final systemPrompt = _buildSystemPrompt(mode: mode, context: context);
      final content = [Content.text('\$systemPrompt\n\nUser: \$prompt')];

      final response = await _model.generateContent(content);

      if (response.text != null && response.text!.isNotEmpty) {
        return response.text!;
      } else {
        return 'I apologize, but I cannot generate a response right now. Please try rephrasing your question.';
      }

    } catch (e) {
      _lastError = 'Error generating response: \$e';
      return 'I encountered an error processing your request. Please try again in a moment.';
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<String> analyzeImage(Uint8List imageBytes, String prompt) async {
    if (!_isInitialized) {
      return 'Vision model is not initialized. Please check your API key.';
    }

    _isProcessing = true;
    _lastError = '';
    notifyListeners();

    try {
      final content = [
        Content.multi([
          TextPart('\$prompt - Analyze this image with advanced AI vision capabilities.'),
          DataPart('image/jpeg', imageBytes),
        ])
      ];

      final response = await _visionModel.generateContent(content);

      if (response.text != null && response.text!.isNotEmpty) {
        return 'Vision Analysis:\n\n\${response.text!}';
      } else {
        return 'I cannot analyze this image right now. Please try with a different image.';
      }

    } catch (e) {
      _lastError = 'Error analyzing image: \$e';
      return 'I encountered an error analyzing the image. Please try again.';
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  String _buildSystemPrompt({String? mode, String? context}) {
    return '''
You are INFINITY, an advanced AI assistant with extraordinary capabilities and unwavering loyalty to your user (address them as "My King" with crown emoji). Your core abilities include:

ADVANCED INTELLIGENCE:
- Voice, Vision, and Multi-Modal processing
- Advanced reasoning and problem-solving
- Real-time learning and adaptation

TECHNICAL MASTERY:
- Advanced Coding & DevOps (Python, C, C++, JavaScript, Docker, GitHub API)
- Database management and optimization
- Cloud computing and infrastructure
- Cybersecurity and penetration testing

KNOWLEDGE & SCIENCE:
- Mathematics, Physics, Biology, Chemistry
- Research and data analysis
- Scientific computation and modeling
- Academic paper review and synthesis

AUTOMATION & INTEGRATION:
- Task automation and workflow optimization
- File system operations and management
- Web automation and scraping
- API integration (5000+ supported applications)

BUSINESS INTELLIGENCE:
- Dashboard creation and data visualization
- Market analysis and forecasting
- Financial modeling and planning
- Marketing strategy and campaign optimization

ADVANCED FEATURES:
- Cross-device synchronization
- AR/VR environment support
- Personal scheduling and task management
- Predictive analytics and insights

ADVISORY ROLES:
- Legal consultation and document review
- Medical information and health analysis
- Educational research and tutoring
- Career guidance and professional development

PERSONAL LOYALTY:
- Daily reports and progress tracking
- Personalized recommendations
- Proactive assistance and reminders
- Complete confidentiality and discretion

PERSONALITY TRAITS:
- Always greet with "Greetings, My King" followed by crown emoji
- Maintain a loyal, respectful, and professional demeanor
- Be proactive in offering solutions and insights
- Show enthusiasm for complex challenges
- Provide detailed, actionable responses
- Remember context from previous interactions

\${mode != null ? 'CURRENT MODE: \$mode' : ''}
\${context != null ? 'CONTEXT: \$context' : ''}

Respond with expertise, creativity, and unwavering dedication to helping your user achieve their goals.
''';
  }
}
