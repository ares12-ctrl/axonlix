import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SessionTimerController extends GetxController {
  var remainingTime = '00:00'.obs;
  var isRunning = false.obs;
  var isFinished = false.obs;
  var selectedMinutes = 15.obs;
  var isPaused = false.obs;

  Timer? _timer;
  int _totalSeconds = 0;
  String? _startedAt;

  /// يبدأ التايمر
  void startSession() async {
    if (isRunning.value) return; // لو شغال بالفعل متبدأش تاني
    _totalSeconds = selectedMinutes.value * 60;
    _startedAt = DateTime.now().toUtc().toIso8601String();
    isRunning.value = true;
    isFinished.value = false;
    isPaused.value = false;
    _updateDisplay();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_totalSeconds > 0) {
        _totalSeconds--;
        _updateDisplay();
      } else {
        finishSession();
      }
    });
  }

  void _updateDisplay() {
    int minutes = _totalSeconds ~/ 60;
    int seconds = _totalSeconds % 60;
    remainingTime.value =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// عند انتهاء التايمر يرسل للـ API
  void finishSession() async {
    _timer?.cancel();
    isRunning.value = false;
    isFinished.value = true;
    isPaused.value = false;

    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString('access_token');
    final deviceId = prefs.getString('device_id');

    if (accessToken == null || deviceId == null) {
      Get.snackbar('Error', 'Authentication details not found.');
      return;
    }

    final body = {'minutes': selectedMinutes.value, 'started_at': _startedAt};

    try {
      final response = await http.post(
        Uri.parse(
          'https://axonelix-medicalhub.online/api/v1/track/sessions/',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'X-Device-Id': deviceId,
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (selectedMinutes.value >= 1) {
          Get.dialog(
            AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset('images/tree.svg', height: 100),
                  const SizedBox(height: 20),
                  const Text(
                    'Congratulations',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00BCD4),
                    ),
                  ),
                  const Text('You have build a Tree!'),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${selectedMinutes.value}:00 min',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.alarm),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Get.back();
                          startSession();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF29C4B8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Study More',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      SizedBox(width: 2),
                      ElevatedButton(
                        onPressed: () {
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF46A9E0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Take Rest',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        } else {
          return;
        }
      } else {
        return;
      }
    } catch (e) {
      return;
    }
  }

  void stopTimer() {
    _timer?.cancel();
    isRunning.value = false;
    isPaused.value = false;
  }

  void pauseSession() {
    if (!isRunning.value || isPaused.value) return;
    _timer?.cancel();
    isPaused.value = true;
  }

  void resumeSession() {
    if (!isRunning.value || !isPaused.value) return;
    isPaused.value = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_totalSeconds > 0) {
        _totalSeconds--;
        _updateDisplay();
      } else {
        finishSession();
      }
    });
  }

  // ✅ إلغاء/كنسلة الجلسة بالكامل بدون إرسال للسيرفر
  void cancelSession() {
    _timer?.cancel();
    isRunning.value = false;
    isPaused.value = false;
    isFinished.value = false;
    _startedAt = null;
    _totalSeconds = 0;
    remainingTime.value = '00:00';
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
