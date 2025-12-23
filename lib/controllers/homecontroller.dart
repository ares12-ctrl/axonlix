import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HomeController extends GetxController {
  final String baseUrl = "https://axonelix-medicalhub.online";

  // 🔹 Observable variables
  var me = {}.obs;
  var streak = {}.obs;

  var studyTodayMin = 0.obs;
  var studyMonthMin = 0.obs;
  var treesToday = 0.obs;
  var solvedQs = 0.obs;
  var accuracy = 0.0.obs;
  var favLessonsTotal = 0.obs;
  var flashcardsReviewed = 0.obs;

  var isLoading = false.obs;
  var hasError = false.obs;

  String? token;
  String? deviceId;

  // ⚙️ Load token and device ID automatically
  @override
  void onInit() {
    super.onInit();
    _loadCredentials();
  }

  Future<void> _loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('access_token');
    deviceId = prefs.getString('device_id');

    if (token != null) {
      await fetchHomeData();
    } else {
      print("⚠️ No token found in SharedPreferences");
    }
  }

  Map<String, String> get headers => {
        "Authorization": "Bearer $token",
        "X-Device-ID": deviceId ?? "unknown_device",
        "Content-Type": "application/json",
      };

  // 🔄 Fetch all data in parallel
  Future<void> fetchHomeData() async {
    if (token == null) return;
    isLoading.value = true;
    hasError.value = false;

    try {
      await Future.wait([
        fetchStudyToday(),
        fetchStudyMonth(),
        fetchQuestionsStats(),
        fetchFavorites(),
      ]);
    } catch (e) {
      hasError.value = true;
      _setFallbackData();
    } finally {
      isLoading.value = false;
    }
  }

  // 🧩 Default fallback data (if offline or error)
  void _setFallbackData() {
    me.value = {"name": "User"};
    streak.value = {"current_streak": 0, "message": "No data"};
    studyTodayMin.value = 0;
    studyMonthMin.value = 0;
    treesToday.value = 0;
    solvedQs.value = 0;
    accuracy.value = 0.0;
    favLessonsTotal.value = 0;
  }

  // 👤 /auth/me
  

  // 🔥 /v1/edu/streak/message
  

  // ⏱️ /v1/track/sessions/?period=today
  Future<void> fetchStudyToday() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/v1/track/sessions/?period=today"), headers: headers);
      if (res.statusCode == 200) {
        final js = json.decode(res.body);
        studyTodayMin.value = js["total_minutes"] ?? 0;
        treesToday.value = studyTodayMin.value ~/ 25;
      } else {
        studyTodayMin.value = 0;
        treesToday.value = 0;
      }
    } catch (e) {
      studyTodayMin.value = 0;
      treesToday.value = 0;
    }
  }

  // 🗓️ /v1/track/sessions/?period=month
  Future<void> fetchStudyMonth() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/v1/track/sessions/?period=month"), headers: headers);
      if (res.statusCode == 200) {
        final js = json.decode(res.body);
        studyMonthMin.value = js["total_minutes"] ?? 0;
      } else {
        studyMonthMin.value = 0;
      }
    } catch (e) {
      studyMonthMin.value = 0;
    }
  }

  // 📊 /v1/edu/questions/attempts/stats/?period=all
  Future<void> fetchQuestionsStats() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/v1/edu/questions/attempts/stats/?period=all"), headers: headers);
      if (res.statusCode == 200) {
        final js = json.decode(res.body);
        solvedQs.value = js["total"] ?? 0;
        accuracy.value = js["accuracy"]?.toDouble() ?? 0.0;
      } else {
        solvedQs.value = 0;
        accuracy.value = 0.0;
      }
    } catch (e) {
      solvedQs.value = 0;
      accuracy.value = 0.0;
    }
  }

  // ⭐ /v1/edu/favorites/lessons/?limit=1&offset=0
  Future<void> fetchFavorites() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/api/v1/edu/favorites/lessons/?limit=1&offset=0"), headers: headers);
      if (res.statusCode == 200) {
        final js = json.decode(res.body);
        favLessonsTotal.value = js["total"] ?? 0;
      } else {
        favLessonsTotal.value = 0;
      }
    } catch (e) {
      print("Error fetchFavorites: $e");
      favLessonsTotal.value = 0;
    }
  }
}
