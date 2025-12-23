import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/semester.dart';

class SemesterController extends GetxController {
  bool isLoading = false;
  String? error;
  List<Semester> semesters = [];
  
  @override
  void onInit() {
    super.onInit();
    fetchSemesters(); // ⬅️ أول ما الكنترولر يشتغل يجيب الـ semesters
  }

  

  Future<void> fetchSemesters() async {
    try {
      isLoading = true;
      error = null;
      update();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null) {
        error = "No access token found!";
        isLoading = false;
        update();
        return;
      }

      if (deviceId == null) {
        error = "No device ID found!";
        isLoading = false;
        update();
        return;
      }

      const baseUrl = "https://axonelix-medicalhub.online"; 
      final url = Uri.parse("$baseUrl/api/v1/edu/semesters");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
          "X-Device-Id": deviceId, // ✅ إضافة الهيدر
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        semesters = data.map((json) => Semester.fromJson(json)).toList();
      } else {
        try {
          // ✅ لو السيرفر رجع رسالة خطأ JSON نعرضها
          final body = jsonDecode(response.body);
          error = body["message"] ?? "Failed: ${response.statusCode}";
        } catch (_) {
          error = "Failed to fetch semesters: ${response.statusCode}";
        }
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  void onSemesterSelected(Semester semester) {
    // هنا هنجيب الموديولز بعدين
    print("Selected semester: ${semester.name}");
  }
}
