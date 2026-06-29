import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'remote_config_service.dart';

class GeminiService {   // keeping same class name so nothing else breaks

  static const _groqUrl = "https://api.groq.com/openai/v1/chat/completions";
  static const _model = "llama-3.3-70b-versatile";

  static Future<String> askAI(String prompt) async {
    try {
      final key = RemoteConfigService.geminiApiKey; // reuse same key field, just store Groq key there

      if (key.isEmpty) {
        throw Exception("❌ Groq API key not found in Remote Config");
      }

      final response = await http.post(
        Uri.parse(_groqUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $key",
        },
        body: jsonEncode({
          "model": _model,
          "messages": [
            {
              "role": "system",
              "content": "You are HealthMate AI, a helpful health assistant. "
                  "Provide clear, concise, and accurate health information. "
                  "Always remind users to consult a doctor for medical advice."
            },
            {
              "role": "user",
              "content": prompt,
            }
          ],
          "max_tokens": 1024,
          "temperature": 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["choices"][0]["message"]["content"];
      } else {
        return "API Error: ${response.body}";
      }
    } catch (e) {
      return "Error: $e";
    }
  }
}