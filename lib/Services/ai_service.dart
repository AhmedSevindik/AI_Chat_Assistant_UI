import 'dart:convert';

import 'package:http/http.dart'
as http;

class AiService {

  static const String apiKey =
      "YOUR API KEY";

  static Future<String> sendMessage(
      String message,
      ) async {

    try {

      final response = await http.post(

        Uri.parse(
          "https://openrouter.ai/api/v1/chat/completions",
        ),

        headers: {

          "Authorization":
          "Bearer $apiKey",

          "Content-Type":
          "application/json",
        },

        body: jsonEncode({

          "model":
          "deepseek/deepseek-chat",

          "messages": [

            {
              "role": "user",
              "content": message,
            }
          ]
        }),
      );

      print(
        "STATUS CODE: ${response.statusCode}",
      );

      print(
        "BODY: ${response.body}",
      );

      final data =
      jsonDecode(response.body);

      /// SUCCESS
      if (response.statusCode == 200) {

        return data["choices"][0]
        ["message"]["content"];
      }

      /// ERROR
      if (data["error"] != null) {

        return data["error"]["message"]
            .toString();
      }

      return "Unknown error occurred.";
    }

    catch (e) {

      return "Error: $e";
    }
  }
}