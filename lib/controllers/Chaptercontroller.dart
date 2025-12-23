import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chapter.dart';

class ChapterController extends GetxController {
  bool isLoading = false;
  String? error;
  List<Chapter> chapters = [];
  List<Chapter> filteredChapters = [];
  String searchQuery = "";

  Future<void> fetchChapters(int subjectId, String partType) async {
    try {
      isLoading = true;
      error = null;
      update();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error = "Missing credentials!";
        isLoading = false;
        update();
        return;
      }

      const baseUrl = "https://axonelix-medicalhub.online";
      final url = Uri.parse("$baseUrl/api/v1/edu/chapters?subject_id=$subjectId&part_type=$partType");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        chapters = data.map((json) => Chapter.fromJson(json)).toList();
        filteredChapters = chapters;
      } else {
        error = "Failed to fetch chapters: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  void applyFilter(String query) {
    final q = query.trim();
    searchQuery = q;
    if (q.isEmpty) {
      filteredChapters = chapters;
    } else {
      final lower = q.toLowerCase();
      filteredChapters = chapters
          .where((c) => c.title.toLowerCase().contains(lower))
          .toList();
    }
    update();
  }
}
