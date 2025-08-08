import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  final String _apiKey =
      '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'; // Replace this

  Future<String> sendMessage(String message) async {
    const String apiUrl = 'https://api.openai.com/v1/chat/completions';

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "model": "gpt-3.5-turbo",
        "messages": [
          {
            "role": "system",
            "content": "You are a helpful assistant for event booking.",
          },
          {"role": "user", "content": message},
        ],
        "temperature": 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'].trim();
    } else {
      return 'Sorry, something went wrong 😔';
    }
  }
}
