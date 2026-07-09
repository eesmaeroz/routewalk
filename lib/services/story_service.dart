import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

class StoryService {
  static Future<Map<String, dynamic>?> fetchStory(
      double lat, double lon) async {
    try {
      // Overpass API ile yakın tarihi yer bul
      final overpassRes = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        body: {'data': '[out:json];node(around:500,$lat,$lon)["historic"];out 1;'},
      );

      String placeName = 'Bu bölge';
      if (overpassRes.statusCode == 200) {
        final data = json.decode(overpassRes.body);
        final elements = data['elements'] as List;
        if (elements.isNotEmpty) {
          final tags = elements[0]['tags'] as Map;
          placeName = tags['name:tr'] ?? tags['name'] ?? 'Bu tarihi yer';
        }
      }

      // Gemini API ile hikaye üret
      final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$geminiApiKey');

      final geminiRes = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'contents': [
            {
              'parts': [
                {
                  'text': '$placeName hakkında yürüyüşçüler için 2-3 cümlelik ilginç ve kısa bir hikaye yaz. Türkçe yaz, sade ve akıcı olsun.'
                }
              ]
            }
          ]
        }),
      );

      if (geminiRes.statusCode == 200) {
        final geminiData = json.decode(geminiRes.body);
        final story = geminiData['candidates'][0]['content']['parts'][0]['text'];
        return {
          'place': placeName,
          'story': story,
        };
      }
    } catch (e) {
      debugPrint('Hikaye yüklenemedi: $e');
    }
    return null;
  }
}