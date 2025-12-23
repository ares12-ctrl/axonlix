import 'dart:convert';
import 'dart:io';
import 'package:axonelix/view/mainpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;

  final String baseUrl = "https://axonelix-medicalhub.online";

  // Controllers للـ TextFields
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  /// =========================
  /// جلب الـ Device ID
  /// =========================
  Future<String> _getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString("device_id");
    if (savedId != null && savedId.isNotEmpty) {
      debugPrint("📂 Using saved Device ID: $savedId");
      return savedId;
    }
    final deviceInfo = DeviceInfoPlugin();
    String deviceId;

   if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    deviceId = androidInfo.id;
    debugPrint("📱 Android ID: ${androidInfo.id}");
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    debugPrint("📱 iOS Model Name: ${iosInfo.modelName}");
    deviceId = iosInfo.modelName ;
  } else {
    deviceId = "unknown_device";
  }
  await prefs.setString("device_id", deviceId);
    return deviceId;
}

  /// =========================
  /// تسجيل الدخول
  /// =========================
  Future<void> login(BuildContext context) async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty) {
      _showMessage(context, "Error", "Username is required", ContentType.failure);
      return;
    }
    if (password.isEmpty) {
      _showMessage(context, "Error", "Password is required", ContentType.failure);
      return;
    }

    try {
      isLoading.value = true;

      final deviceId = await _getDeviceId();
      final url = Uri.parse("$baseUrl/api/auth/login/");
      final body = jsonEncode({
        "username": username,
        "password": password,
        "device_id": deviceId,
      });

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      dynamic data;
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        data = {"message": response.body};
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final access = data["access"];
        final refresh = data["refresh"];
        debugPrint("🔑 Access Token: $access");

         
        // حفظ التوكنات
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("access_token", access);
        await prefs.setString("refresh_token", refresh);

        _showMessage(
          context,
          "Success",
          "Login Successful",
          ContentType.success,
        );

        // هنا ممكن تروح للصفحة الرئيسية بعد اللوجين
         Get.offAll(() =>  MainPage());
      } else {
        _showMessage(
          context,
          "Error",
          data["detail"]?.toString() ?? "Login failed",
          ContentType.failure,
        );
      }
    } catch (e) {
      _showMessage(context, "Error", e.toString(), ContentType.failure);
    } finally {
      isLoading.value = false;
    }
  }

  /// =========================
  /// عرض رسالة بشكل جميل
  /// =========================
  void _showMessage(
      BuildContext context, String title, String msg, ContentType type) {
    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: title,
        message: msg,
        contentType: type,
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
