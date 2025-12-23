import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/subject.dart';

class SubjectController extends GetxController {
  bool isLoading = false;
  String? error;
  List<Subject> subjects = [];
  List<Subject> filteredSubjects = [];
  String searchQuery = "";

  Future<void> fetchSubjects(int moduleId) async {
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
      final url = Uri.parse("$baseUrl/api/v1/edu/subjects/?module_id=$moduleId");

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
        subjects = data.map((json) => Subject.fromJson(json)).toList();
        filteredSubjects = subjects;
      } else {
        error = "Failed to fetch subjects: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  void onSubjectSelected(Subject subject) {
    print("Selected subject: ${subject.name}");
    // بعدين ممكن نروح لصفحة الـ topics أو أي حاجة تخص الـ subject
  }

  void applyFilter(String query) {
    final q = query.trim();
    searchQuery = q;
    if (q.isEmpty) {
      filteredSubjects = subjects;
    } else {
      final lower = q.toLowerCase();
      filteredSubjects = subjects
          .where((s) => s.name.toLowerCase().contains(lower))
          .toList();
    }
    update();
  }
}
