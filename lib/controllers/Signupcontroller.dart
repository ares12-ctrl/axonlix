import 'dart:convert';
import 'package:axonelix/view/loginpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;
  var isConfirmPasswordVisible = false.obs;

  // غيّر الـ baseUrl من هنا لو حابب
  final String baseUrl = "https://axonelix-medicalhub.online";

  // Controllers للـ TextFields
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  var selectedYear = "".obs;
  var isTermsAccepted = false.obs;

  // RegExp لفحص الايميل (بسيط وعملي)
  final RegExp _emailRegExp =
      RegExp(r"^[\w\.\-+%]+@([\w\-]+\.)+[A-Za-z]{2,}$");
  final RegExp _phoneRegExp = RegExp(r"^01\d{9}$");

  /// دالة التسجيل مع كل الفحوصات
  Future<void> register() async {
    // =================== فحص الحقول المطلوبة ===================
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneNumberController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;
    final year = selectedYear.value.trim();

    if (username.isEmpty) {
      _showAwesomeMessage(
          title: "Missing", message: "Username is required", type: ContentType.warning);
      return;
    }

    if (email.isEmpty) {
      _showAwesomeMessage(
          title: "Missing", message: "Email is required", type: ContentType.warning);
      return;
    }

    if (!_emailRegExp.hasMatch(email)) {
      _showAwesomeMessage(
          title: "Invalid", message: "Please enter a valid email address", type: ContentType.failure);
      return;
    }

    // Phone validation
    if (phone.isEmpty) {
      _showAwesomeMessage(
          title: "Missing", message: "Phone number is required", type: ContentType.warning);
      return;
    }
    if (!_phoneRegExp.hasMatch(phone)) {
      _showAwesomeMessage(
          title: "Invalid",
          message: "Phone must start with 01 and be 11 digits",
          type: ContentType.failure);
      return;
    }

    if (password.isEmpty) {
      _showAwesomeMessage(
          title: "Missing", message: "Password is required", type: ContentType.warning);
      return;
    }

    if (password.length < 8) {
      _showAwesomeMessage(
          title: "Weak Password",
          message: "Password must be at least 8 characters long",
          type: ContentType.failure);
      return;
    }

    if (confirmPassword.isEmpty) {
      _showAwesomeMessage(
          title: "Missing",
          message: "Confirm Password is required",
          type: ContentType.warning);
      return;
    }

    if (password != confirmPassword) {
      _showAwesomeMessage(
          title: "Mismatch", message: "Passwords do not match", type: ContentType.failure);
      return;
    }

    if (year.isEmpty) {
      _showAwesomeMessage(
          title: "Missing", message: "Please select your study year", type: ContentType.warning);
      return;
    }

    if (!isTermsAccepted.value) {
      _showAwesomeMessage(
          title: "Agreement",
          message: "You must agree to the terms and conditions",
          type: ContentType.warning);
      return;
    }

    // =================== إرسال الريكويست ===================
    try {
      isLoading.value = true;

      final url = Uri.parse("$baseUrl/api/auth/register/");
      final body = jsonEncode({
        "username": username,
        "email": email,
        "password": password,
        "study_year": year,
        "phone_number": phone,
      });

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      // حاول نفك الـ JSON لكن لو مافيش نحتفظ بالنص الخام
      dynamic data;
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        data = {"message": response.body};
      }

      // أي حالة 2xx نعتبرها نجاح
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _showAwesomeMessage(
            title: "Success",
            message: "Account Registered Successfully",
            type: ContentType.success);

        // مسح الحقول بعد النجاح
        usernameController.clear();
        emailController.clear();
        phoneNumberController.clear();
        passwordController.clear();
        confirmPasswordController.clear();
        selectedYear.value = "";
        Future.delayed(const Duration(seconds: 1), () {
          Get.offAll(() => LoginPage(), transition: Transition.leftToRight);
        });
      } else {
        // عرض رسالة الخطأ كما أتى من السيرفر (أو نص عام)
        String msg = (data != null) ? data.toString() : "Registration failed";
        _showAwesomeMessage(title: "Error", message: msg, type: ContentType.failure);
      }
    } catch (e) {
      _showAwesomeMessage(title: "Error", message: e.toString(), type: ContentType.failure);
    } finally {
      isLoading.value = false;
    }
  }

  // ======== دالة مساعدة لعرض الرسائل الجميلة باستخدام awesome_snackbar_content ========
  void _showAwesomeMessage({
    required String title,
    required String message,
    required ContentType type,
  }) {
    // نحاول نستخدم BuildContext من Get
    final ctx = Get.context;
    // نص الـ SnackBar
    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: title,
        message: message,
        contentType: type,
      ),
    );

    try {
      if (ctx != null) {
        final messenger = ScaffoldMessenger.of(ctx);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(snackBar);
      } else {
        // لو مفيش context متاح استخدم Get.snackbar كـ fallback
        // Get.snackbar أقل أناقة لكنه آمن على أي حال
        Get.snackbar(title, message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor:
                (type == ContentType.success) ? Colors.green : Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      // fallback نهائي لو حصل أي خطأ
      try {
        Get.snackbar(title, message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor:
                (type == ContentType.success) ? Colors.green : Colors.red,
            colorText: Colors.white);
      } catch (_) {}
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    emailController.dispose();
    phoneNumberController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
