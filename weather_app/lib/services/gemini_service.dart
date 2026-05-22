// lib/services/gemini_service.dart
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  static final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 100,
      ),
    );
  }

  Future<List<String>> getWeatherAdvice(Map<String, dynamic> weather) async {
    try {
      final temp = double.parse(weather['temp']);
      final condition = weather['condition'].toString().toLowerCase();
      
      final prompt = '''Current weather analysis:
Temperature: ${temp}°C
Condition: $condition
Humidity: ${weather['humidity']}%

Based on this specific weather, provide exactly 3 actionable safety tips. Start each tip with a dash (-). Be specific to this temperature and condition. No intro text.''';
      
      print('🔍 Gemini Prompt: $prompt');
      
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim() ?? '';
      
      print('✅ Gemini Response: $text');
      
      if (text.isEmpty) throw Exception('Empty response');
      
      final tips = text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .map((line) => line.replaceFirst(RegExp(r'^[-•*]\s*'), ''))
          .where((tip) => tip.length > 10)
          .take(3)
          .toList();
      
      print('📋 Parsed Tips: $tips');
      
      if (tips.length < 3) {
        return _getDefaultTips(temp, condition);
      }
      
      return tips;
    } catch (e) {
      print('❌ Gemini Error: $e');
      return _getDefaultTips(
        double.tryParse(weather['temp'] ?? '20') ?? 20,
        weather['condition'].toString().toLowerCase(),
      );
    }
  }

  List<String> _getDefaultTips(double temp, String condition) {
    if (temp > 35) {
      return [
        'Extreme heat detected. Stay indoors during peak hours (12-4 PM)',
        'Drink water every 30 minutes. Avoid alcohol and caffeine',
        'Wear light, loose-fitting cotton clothing and apply sunscreen'
      ];
    } else if (temp > 28) {
      return [
        'Hot weather. Stay hydrated with 2-3 liters of water daily',
        'Avoid prolonged sun exposure. Use umbrella or hat outdoors',
        'Light cotton clothes recommended. Check for heat warnings'
      ];
    } else if (temp < 10) {
      return [
        'Cold weather. Wear multiple layers and cover extremities',
        'Risk of hypothermia. Limit outdoor exposure time',
        'Keep warm beverages handy. Check heating systems work'
      ];
    } else if (condition.contains('rain') || condition.contains('storm')) {
      return [
        'Rainy conditions. Carry waterproof jacket and umbrella',
        'Roads may be slippery. Drive carefully and avoid floods',
        'Stay indoors if possible. Postpone outdoor activities'
      ];
    } else if (condition.contains('snow')) {
      return [
        'Snowy weather. Wear insulated waterproof boots and gloves',
        'Ice on roads. Avoid driving unless necessary',
        'Keep emergency supplies ready. Check weather alerts'
      ];
    } else {
      return [
        'Pleasant weather. Perfect for outdoor activities',
        'Stay hydrated and wear comfortable clothing',
        'Good conditions for exercise and fresh air'
      ];
    }
  }
}