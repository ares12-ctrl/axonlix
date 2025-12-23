import 'dart:convert';
import 'package:axonelix/models/medule.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ModulesController extends GetxController {
  bool isLoading = false;
  String? error;
  List<Module> modules = [];

  Future<void> fetchModules(int semesterId) async {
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
      final url = Uri.parse("$baseUrl/api/v1/edu/modules/?semester_id=$semesterId");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        modules = data.map((json) => Module.fromJson(json)).toList();
      } else {
        try {
          final body = jsonDecode(response.body);
          error = body["message"] ?? "Failed: ${response.statusCode}";
        } catch (_) {
          error = "Failed to fetch modules: ${response.statusCode}";
        }
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }
}
