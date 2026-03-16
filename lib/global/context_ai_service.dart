import 'dart:convert';
import 'package:http/http.dart' as http;

class ContextAIService {
  final String apiKey = "AIzaSyCJN8mRUDXi7OCgmXusg_sLS_tjN0o4b9U";

  Future<String> askQuestion({
    required String context,
    required String question,
  }) async {
    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$apiKey",
    );

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              // {
              //   "text":
              //       "Answer ONLY using the provided context. If answer not found, say 'Not found in document.'\n\nContext:\n$context\n\nQuestion:\n$question",
              // },
              {
                "text":
                    """
You are a document analysis assistant.

Use ONLY the information from the provided document context.

Provide a detailed, well-structured, and elaborated answer.
Explain clearly with proper reasoning.
If applicable, break into bullet points or sections.

IMPORTANT:
- Do NOT use Markdown.
- Do NOT use *, #, bullet symbols, or formatting characters.
- Return plain clean text only.
- Use normal paragraphs and numbered points instead.

If the answer is not found in the document, respond exactly:
"Not found in document."

DOCUMENT CONTEXT:
$context

USER QUESTION:
$question
""",
              },
            ],
          },
        ],
      }),
    );

    if (response.statusCode != 200) {
      return "API Error: ${response.body}";
    }

    final data = jsonDecode(response.body);

    if (data["candidates"] == null ||
        data["candidates"].isEmpty ||
        data["candidates"][0]["content"]["parts"] == null) {
      return "No valid response from AI.";
    }

    return data["candidates"][0]["content"]["parts"][0]["text"];
  }

  Future<String> explainPolicy(String policyContext, String question) async {
    final response = await http.post(
      Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-flash-preview:generateContent?key=$apiKey",
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                    "You are an HR assistant. Answer only using the company policy.\n\nPolicy:\n$policyContext\n\nQuestion:\n$question",
              },
            ],
          },
        ],
      }),
    );

    final data = jsonDecode(response.body);

    return data["candidates"][0]["content"]["parts"][0]["text"];
  }
}
