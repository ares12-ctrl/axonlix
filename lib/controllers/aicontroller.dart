import 'dart:convert';
import 'package:axonelix/Services/db.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ChatController extends GetxController {
  var messages = <Map<String, dynamic>>[].obs;
  var animatedmessages = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadLocalMessages();
  }

  Future<void> loadLocalMessages() async {
    final rows = await MessagesDB.instance.getAllMessages();
    messages.assignAll(
      rows
          .map(
            (r) => {
              'id': r['id'],
              'role': r['role'],
              'parts': r['parts'],
              'createdAt': r['createdAt'],
            },
          )
          .toList(),
    );
  }

  // ---------------------------
  // إرسال رسالة
  // ---------------------------
  Future<void> sendMessage(String userText) async {
    if (userText.trim().isEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final userParts = [
      {'text': userText},
    ];

    // 1) حفظ رسالة اليوزر محلياً
    await MessagesDB.instance.insertMessage(
      role: 'user',
      parts: userParts,
      createdAt: now,
    );
    messages.add({'role': 'user', 'parts': userParts, 'createdAt': now});

    isLoading.value = true;

    try {
      // 2) جيب كل الرسائل السابقة (سياق)
      final context = await MessagesDB.instance.getMessagesAsPayload(limit: 15);

      // 3) التوكين والـ device id من shared prefs
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('access_token') ?? '';
      final deviceId = prefs.getString('device_id') ?? '';

      // 4) بناء الـ body
      final body = jsonEncode({"q": context.toString()});
      print(context.toString());
      const baseUrl = "https://axonelix-medicalhub.online";
      final url = Uri.parse("$baseUrl/api/v1/ask/simple/");

      // 5) call API
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
          "X-Device-Id": deviceId,
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["error"] != null) {
          // ⚠️ فيه Error جاي من السيرفر
          final errorMsg =
              data["error"]["message"]?.toString() ?? "Unknown error";
          messages.add({
            'role': 'model',
            'parts': [
              {'text': errorMsg},
            ],
            'createdAt': DateTime.now().millisecondsSinceEpoch,
          });
        } else if (data["answer"] != null) {
          // ✅ رد سليم
          String replyText = data["answer"].toString();
          replyText = replyText.replaceAll('*', '');

          final partsList = [
            {'text': replyText},
          ];

          // خزنه في SQLite
          await MessagesDB.instance.insertMessage(
            role: 'model',
            parts: partsList,
          );
          messages.add({
            'role': 'model',
            'parts': partsList,
            'createdAt': DateTime.now().millisecondsSinceEpoch,
            'isAnimated': false,
          });
        } else {
          // رد مش مفهوم
          final errorMsg = "Unexpected server response.";
          messages.add({
            'role': 'model',
            'parts': [
              {'text': errorMsg},
            ],
            'createdAt': DateTime.now().millisecondsSinceEpoch,
          });
        }
      } else {
        // ⚠️ Error من الـ status code (مثلاً 402 أو 500)
        String serverMsg;
        try {
          final data = jsonDecode(response.body);
          serverMsg = data["error"]?["message"]?.toString() ?? response.body;
        } catch (_) {
          serverMsg = response.body;
        }

        final errorMsg = serverMsg;
        messages.add({
          'role': 'model',
          'parts': [
            {'text': errorMsg},
          ],
          'createdAt': DateTime.now().millisecondsSinceEpoch,
          'isTemporary': true,
        });
      }
    } catch (e) {
      final errText = 'There is a problem, try again!';
      messages.add({
        'role': 'model',
        'parts': [
          {'text': errText},
        ],
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'isTemporary': true,
      });
    } finally {
      isLoading.value = false;
    }
  }

  // ---------------------------
  // Utilities
  // ---------------------------
  Future<void> clearLocalMessages() async {
    await MessagesDB.instance.clearAllMessages();
    messages.clear();
  }
}
