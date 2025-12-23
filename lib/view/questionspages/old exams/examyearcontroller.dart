import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ExamYearController extends GetxController {
  final String baseUrl = "https://axonelix-medicalhub.online";
  bool isLoading = false;
  String? error;
  List<String> examYears = [];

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

  Future<void> fetchExamYears({
    required int moduleId,
    required String source,
    required String examKind,
  }) async {
    try {
      isLoading = true;
      error = null;
      examYears = [];
      update();

      final url = Uri.parse(
          '$baseUrl/api/v1/edu/exam-years/?module_id=$moduleId&source_type=$source&exam_kind=$examKind');
      final headers = await _getHeaders();

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        examYears = data.map((e) => e.toString()).toList();
      } else {
        error = "Failed to fetch exam years: ${response.statusCode} ${response.body}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }
}