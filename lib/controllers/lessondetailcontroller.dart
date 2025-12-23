import 'dart:convert';
import 'package:axonelix/models/lessondetail.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LessonDetailsController extends GetxController {
  var isLoading = false.obs;
  var error = ''.obs;
  LessonDetails? lessonDetails;
  var isMarkedDone = false.obs;
  var isMarkingDone = false.obs;
  var markAsDoneError = ''.obs;

  Future<void> fetchLessonDetails(int lessonId) async {
    isLoading.value = true;
    error.value = '';
    lessonDetails = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      final deviceId = prefs.getString('device_id');

      final response = await http.get(
        Uri.parse('https://axonelix-medicalhub.online/api/v1/edu/lessons/$lessonId'),
        headers: {
          'Authorization': 'Bearer $token',
          'X-Device-Id': deviceId ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        lessonDetails = LessonDetails.fromJson(data);
        // You might want to get the initial status from the lesson details
        // For example: isMarkedDone.value = lessonDetails?.isCompleted ?? false;
      } else {
        error.value = 'Failed to load lesson details (${response.statusCode})';
      }
    } catch (e) {
      error.value = 'Error: $e';
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> markLessonAsDone(int lessonId) async {
    // Optimistic UI update
    isMarkedDone.value = true;
    markAsDoneError.value = '';

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      final deviceId = prefs.getString('device_id');

      final response = await http.post(
        Uri.parse('https://medical-ai-4vdk.onrender.com/api/v1/edu/lessons/$lessonId/progress/done/'),
        headers: {
          'Authorization': 'Bearer $token',
          'X-Device-Id': deviceId ?? '',
        },
      );

      if (response.statusCode != 200) {
        // Revert the change if the API call fails
        isMarkedDone.value = false;
        markAsDoneError.value = 'Failed to mark as done: ${response.body}';
      }
      // Success case is already handled by the optimistic update
    } catch (e) {
      // Revert the change in case of an exception
      isMarkedDone.value = false;
      markAsDoneError.value = 'Error: $e';
    }
  }
}
