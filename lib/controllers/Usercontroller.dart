import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserController extends GetxController {
  final String baseUrl = "https://axonelix-medicalhub.online";

  // بيانات المستخدم (غير reactive — سنستخدم update() مع GetBuilder)
  int? id;
  String username = "";
  String email = "";
  String studyYear = "";
  String plan = "none";
  bool isActiveSubscription = false;
  String? activatedAt;
  String? expiresAt;

  bool isLoading = false;
  String? error;

  /// جلب بيانات المستخدم من /api/auth/me
  Future<void> fetchUserInfo() async {
    isLoading = true;
    error = null;
    update(); // يحدث الـ GetBuilder

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || token.isEmpty) {
        error = "No access token saved.";
        isLoading = false;
        update();
        return;
      }

      final url = Uri.parse("$baseUrl/api/auth/me");
      final resp = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId ?? "",
        },
      );

      if (resp.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(resp.body);

        id = data["id"];
        username = data["username"] ?? "";
        email = data["email"] ?? "";
        studyYear = data["study_year"] ?? "";
        plan = data["plan"] ?? "none";
        isActiveSubscription = data["is_active_subscription"] == true;
        activatedAt = data["activated_at"]?.toString();
        expiresAt = data["expires_at"]?.toString();

        error = null;
      } else {
        error = "Failed to load user info (status ${resp.statusCode})";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("access_token");
    await prefs.remove("refresh_token");
    await prefs.remove("device_id");
  }

  int currentStreak = 0;
  String streakMessage = "";
  bool isStreakLoading = false;

  Future<void> fetchStreak() async {
    isStreakLoading = true;
    update();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || token.isEmpty) {
        error = "No access token saved.";
        isStreakLoading = false;
        update();
        return;
      }

      final url = Uri.parse("$baseUrl/api/v1/edu/streak/message");
      final resp = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId ?? "",
        },
      );

      if (resp.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(resp.body);
        currentStreak = data["current_streak"] ?? 0;
        streakMessage = data["message"] ?? "";
        error = null;
      } else {
        try {
          final Map<String, dynamic> body = jsonDecode(resp.body);
          error = body["message"] ?? "Failed to load streak (status ${resp.statusCode})";
        } catch (_) {
          error = "Failed to load streak (status ${resp.statusCode})";
        }
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isStreakLoading = false;
      update();
    }
  }
}
