import 'dart:convert';
import 'package:axonelix/models/flashcard.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FlashcardController extends GetxController {
  final String baseUrl = "https://axonelix-medicalhub.online";
  bool isLoading = false;
  String? error;
  List<Flashcard> flashcards = [];

  @override
  void onInit() {
    super.onInit();
    getFlashcards();
  }

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString('access_token');
    final deviceId = prefs.getString('device_id');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken',
      'X-Device-Id': deviceId ?? '',
    };
  }

  Future<void> createFlashcard(
    String question,
    String answer,
    int lessonId,
              ) async {
    try {
      isLoading = true;
      error = null;
      update();

      final url = Uri.parse('$baseUrl/api/v1/edu/flashcards/');
      final headers = await _getHeaders();
      final body = jsonEncode({
        'question': question,
        'answer': answer,
        'lesson': lessonId,
        'order': 1,
      });

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 201) {
        getFlashcards(); // Refresh the list
      } else {
        error = "Failed to create flashcard: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> getFlashcards() async {
    try {
      isLoading = true;
      error = null;
      update();

      final url = Uri.parse('$baseUrl/api/v1/edu/flashcards?mine=true');
      final headers = await _getHeaders();

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        flashcards = data.map((json) => Flashcard.fromJson(json)).toList();
      } else {
        error = "Failed to fetch flashcards: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> updateFlashcard(
    int flashcardId,
    String answer,
    int lessonId,
  ) async {
    try {
      isLoading = true;
      error = null;
      update();

      final url = Uri.parse('$baseUrl/api/v1/edu/flashcards/$flashcardId/');
      final headers = await _getHeaders();
      final body = jsonEncode({'answer': answer, 'lesson': lessonId});

      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        getFlashcards(); // Refresh the list
      } else {
        error = "Failed to update flashcard: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> deleteFlashcard(int flashcardId) async {
    try {
      isLoading = true;
      error = null;
      update();

      final url = Uri.parse('$baseUrl/api/v1/edu/flashcards/$flashcardId/');
      final headers = await _getHeaders();

      final response = await http.delete(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['detail'] == 'deleted') {
          flashcards.removeWhere((card) => card.id == flashcardId);
        }
      } else {
        error = "Failed to delete flashcard: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }
}
