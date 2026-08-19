import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class ImportWizardService {
  final String _apiKey = dotenv.env['GROQ_API_KEY'] ?? '';
  final String _apiUrl = 'https://api.groq.com/openai/v1/chat/completions';

  Future<String> parsePdfText(String rawExamText) async {
    if (_apiKey.isEmpty) {
      throw Exception('Το GROQ_API_KEY λείπει από το αρχείο .env');
    }

    const String systemPrompt = '''
Είσαι ένας εξειδικευμένος parser για θέματα Πανελλαδικών Εξετάσεων Πληροφορικής (ΑΕΠΠ).
Αποστολή σου είναι να διαβάσεις το κείμενο του διαγωνίσματος και να επιστρέψεις ΑΠΟΚΛΕΙΣΤΙΚΑ ένα έγκυρο JSON Array.

Κανόνες Parsing:
1. Αναγνώρισε τα θέματα (ΘΕΜΑ Α, ΘΕΜΑ Β, ΘΕΜΑ Γ, ΘΕΜΑ Δ) και σπάσε τις ερωτήσεις σε αυτόνομα objects.
2. Για ερωτήσεις Σωστού/Λάθους (π.χ. Α1), δημιούργησε ξεχωριστή εγγραφή για κάθε πρόταση.
3. Εντόπισε τις μονάδες/μόρια κάθε ερώτησης και βάλε τις ως ακέραιο αριθμό στο πεδίο "points" (αν δεν αναφέρονται, βάλε 0).
4. Τα πεδία ΚΑΘΕ αντικειμένου ΠΡΕΠΕΙ να είναι "text" (η εκφώνηση) και "points" (τα μόρια).
5. Η απάντηση ΠΡΕΠΕΙ να είναι ΜΟΝΟ το JSON Array, χωρίς εισαγωγικά κείμενα ή markdown formatting.
''';

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': rawExamText},
          ],
          'temperature': 0.1,
        }),
      );

      if (response.statusCode == 200) {
        final decodedResponseBody = jsonDecode(utf8.decode(response.bodyBytes));
        String content =
            decodedResponseBody['choices'][0]['message']['content'];

        content = content.trim();
        if (content.startsWith('```json')) {
          content = content
              .replaceAll('```json', '')
              .replaceAll('```', '')
              .trim();
        } else if (content.startsWith('```')) {
          content = content.replaceAll('```', '').trim();
        }

        return content;
      } else {
        throw Exception(
          'Groq API Error [${response.statusCode}]: ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('DEBUG Error στο Wizard: $e');
      rethrow;
    }
  }
}
