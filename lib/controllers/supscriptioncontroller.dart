import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:axonelix/controllers/Usercontroller.dart';
import '../models/plan.dart';

class SubscriptionController extends GetxController {
  final plans = <Plan>[].obs;
  final isLoading = false.obs;
  final isTrialLoading = false.obs; // لمتابعة حالة طلب التجربة
  final errorMessage = ''.obs;

  final String baseUrl = "https://axonelix-medicalhub.online";

  @override
  void onInit() {
    super.onInit();
    fetchPlans();
  }

  Future<void> fetchPlans() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? '';
      final deviceId = prefs.getString('device_id') ?? '';

      final headers = {
        'Authorization': 'Bearer $token',
        'X-Device-Id': deviceId,
        'Content-Type': 'application/json',
      };

      final url = Uri.parse('$baseUrl/api/plans');
      final res = await http.get(url, headers: headers);

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final List list = data['plans'] ?? [];
        plans.value = list.map((e) => Plan.fromJson(e)).toList();
      } else {
        errorMessage.value = 'Failed to get plans :  (${res.statusCode})';
      }
    } catch (e) {
      errorMessage.value = 'Error : $e';
    } finally {
      isLoading.value = false;
    }
  }

  List<String> featuresFor(Plan plan) {
    switch (plan.code.toLowerCase()) {
      case 'basic':
        return [
          ' Duration: ${plan.durationDays} days',
          ' Access to QBank questions only',
          ' AI daily limit: 10',
          ' Can create personal flashcards',
          ' No access to Exam Review, TBL, Flipped, or Old Exams',
          'Cannot view admin flashcards',
        ];
      case 'premium':
        return [
          ' Duration: ${plan.durationDays} days',
          ' Access to QBank and Exam Review questions',
          'AI daily limit: 30',
          'Can view admin flashcards',
          'Can create personal flashcards',
          'No access to TBL, Flipped, or Old Exams',
        ];
      case 'advanced':
        return [
          ' Duration: ${plan.durationDays} days',
          ' Access to all question sources:',
          'QBank',
          'Exam Review',
          'TBL',
          'Flipped',
          'Old Exams',
          'AI daily limit: 100',
          'Can view admin flashcards',
          'Can create personal flashcards',
          'Full lesson content access',
        ];
      default:
        return [' Duration: ${plan.durationDays} days'];
    }
  }

  Color accentColorFor(String code) {
    switch (code.toLowerCase()) {
      case 'basic':
        return const Color(0xFF46A9E0);
      case 'premium':
        return const Color(0xFF29C4B8);
      case 'advanced':
        return const Color(0xFF0A3D91);
      default:
        return const Color(0xFF46A9E0);
    }
  }

  Future<void> startTrial(String planCode) async {
    isTrialLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? '';
      final deviceId = prefs.getString('device_id') ?? '';

      final headers = {
        'Authorization': 'Bearer $token',
        'X-Device-Id': deviceId,
        'Content-Type': 'application/json',
      };

      final url = Uri.parse('$baseUrl/api/subscriptions/start-trial/');
      final body = jsonEncode({'plan_code': planCode});

      final res = await http.post(url, headers: headers, body: body);

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        final msg = data['message'] ?? 'Free trial activated successfully.';
        final endsAt = data['ends_at'] ?? '';

        _showActivationDialog(
          title: 'Trial Activated',
          message: '$msg\nEnds at: $endsAt',
          isSuccess: true,
        );

        if (Get.isRegistered<UserController>()) {
          await Get.find<UserController>().fetchUserInfo();
        }
      } else {
        final data = jsonDecode(res.body);
        final msg = data['message'] ?? 'Failed to activate trial.';
        _showActivationDialog(
          title: 'Activation Failed',
          message: '$msg (Status: ${res.statusCode})',
          isSuccess: false,
        );
      }
    } catch (e) {
      _showActivationDialog(
        title: 'Activation Error',
        message: e.toString(),
        isSuccess: false,
      );
    } finally {
      isTrialLoading.value = false;
    }
  }

  void _showActivationDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: isSuccess ? const Color(0xFF0E7760) : const Color(0xFFD32F2F),
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            color: Color(0xFF475569),
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSuccess ? const Color(0xFF29C4B8) : const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => Get.back(),
              child: const Text(
                'OK',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  final isCouponLoading = false.obs;
  final isPaymentLoading = false.obs;

  // حالة الكوبون بعد التحقق
  final lastCouponValid = false.obs;
  final lastCouponPercent = 0.0.obs; // كنسبة مئوية
  final lastCouponCode = ''.obs;
  final lastCouponMessage = ''.obs;

  // بيانات الدفع الأخيرة
  final lastInstapayLink = ''.obs;
  final lastPaymentId = ''.obs;

  Future<void> validateCoupon({required String code, required String planCode}) async {
    isCouponLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? '';
      final deviceId = prefs.getString('device_id') ?? '';

      final headers = {
        'Authorization': 'Bearer $token',
        'X-Device-Id': deviceId,
        'Content-Type': 'application/json',
      };

      final url = Uri.parse('$baseUrl/api/coupons/validate').replace(
        queryParameters: {
          'code': code,
          'plan_code': planCode,
        },
      );

      final res = await http.get(url, headers: headers);

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final bool valid = data['valid'] == true;
        final String message = data['message']?.toString() ??
            (valid ? 'Coupon is valid.' : 'Invalid or expired coupon.');
        final String? percentStr = data['percent']?.toString();
        final double percent = double.tryParse(percentStr ?? '') ?? 0.0;
        final String codeNormalized = data['code']?.toString() ?? code;

        lastCouponValid.value = valid;
        lastCouponPercent.value = valid ? percent : 0.0;
        lastCouponCode.value = valid ? codeNormalized : '';
        lastCouponMessage.value = message;

        if (valid) {
          _showCouponDialog(
            title: 'تم التحقق من الكوبون',
            message: 'الكوبون صالح\nنسبة الخصم: ${percent.toStringAsFixed(2)}%',
            isSuccess: true,
          );
        } else {
          _showCouponDialog(
            title: 'كوبون غير صالح',
            message: message,
            isSuccess: false,
          );
        }
      } else {
        _showCouponDialog(
          title: 'فشل التحقق',
          message: 'تعذر التحقق من الكوبون (Status: ${res.statusCode})',
          isSuccess: false,
        );
        lastCouponValid.value = false;
        lastCouponPercent.value = 0.0;
        lastCouponCode.value = '';
      }
    } catch (e) {
      _showCouponDialog(
        title: 'خطأ أثناء التحقق',
        message: e.toString(),
        isSuccess: false,
      );
      lastCouponValid.value = false;
      lastCouponPercent.value = 0.0;
      lastCouponCode.value = '';
    } finally {
      isCouponLoading.value = false;
    }
  }

  Future<void> createPayment({
    required String planCode,
    required double finalPrice,
    required String notesCode,
    String paymentMethod = 'instapay',
    required DateTime paidAt,
    String? discountCode,
  }) async {
    isPaymentLoading.value = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? '';
      final deviceId = prefs.getString('device_id') ?? '';

      final headers = {
        'Authorization': 'Bearer $token',
        'X-Device-Id': deviceId,
        'Content-Type': 'application/json',
      };

      final url = Uri.parse('$baseUrl/api/payments/create/');
      final body = jsonEncode({
        'plan_code': planCode,
        'final_price': finalPrice.toStringAsFixed(2),
        'notes_code': notesCode,
        'payment_method': paymentMethod,
        'paid_at': paidAt.toUtc().toIso8601String(),
        if (discountCode != null && discountCode.trim().isNotEmpty)
          'discount_code': discountCode.trim(),
      });

      final res = await http.post(url, headers: headers, body: body);

      if (res.statusCode == 200 || res.statusCode == 201 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        lastPaymentId.value = data['payment_id']?.toString() ?? '';
        final String link = data['instapay_link']?.toString() ?? '';
        lastInstapayLink.value = link;

        _showPaymentDialog(
          title: 'تم استلام طلبك بنجاح',
          message:
              'تم استلام طلب الدفع الخاص بك وسيتم مراجعته من الإدارة، وسيتم تفعيل اشتراكك فور إتمام الفحص.',
          isSuccess: true,
        );
      } else {
        String msg = 'فشل إنشاء الدفع (Status: ${res.statusCode})';
        try {
          final data = jsonDecode(res.body);
          msg = data['message']?.toString() ?? msg;
        } catch (_) {}
        _showPaymentDialog(
          title: 'فشل الدفع',
          message: msg,
          isSuccess: false,
        );
      }
    } catch (e) {
      _showPaymentDialog(
        title: 'خطأ أثناء إنشاء الدفع',
        message: e.toString(),
        isSuccess: false,
      );
    } finally {
      isPaymentLoading.value = false;
    }
  }

  void _showCouponDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            color: isSuccess ? const Color(0xFF0E7760) : const Color(0xFFD32F2F),
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: Color(0xFF475569),
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => Get.back(),
              child: const Text(
                'حسناً',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showPaymentDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            color: isSuccess ? const Color(0xFF0E7760) : const Color(0xFFD32F2F),
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: Color(0xFF475569),
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => Get.back(),
              child: const Text(
                'حسناً',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
}