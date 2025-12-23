import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:axonelix/controllers/supscriptioncontroller.dart';
import 'package:url_launcher/url_launcher.dart';

class InstapayPaymentPage extends StatefulWidget {
  final String planCode;
  final String planName;
  final double basePrice;

  const InstapayPaymentPage({
    super.key,
    required this.planCode,
    required this.planName,
    required this.basePrice,
  });

  @override
  State<InstapayPaymentPage> createState() => _InstapayPaymentPageState();
}

class _InstapayPaymentPageState extends State<InstapayPaymentPage> {
  late final SubscriptionController controller =
      Get.isRegistered<SubscriptionController>()
          ? Get.find<SubscriptionController>()
          : Get.put(SubscriptionController());

  final couponController = TextEditingController();
  final notesController = TextEditingController();
  final instapayRefController = TextEditingController();
  final notesCodeController = TextEditingController();
  late final String generatedNotesCode;

  @override
  void initState() {
    super.initState();
    generatedNotesCode = _generateNotesCode();
    controller.lastCouponValid.value = false;
  }

  String _generateNotesCode() {
    final rnd = Random.secure();
    final num = rnd.nextInt(9000000) + 1000000; // 7 digits
    return 'AXONELIX_TRX_$num';
  }

  double _finalPrice() {
    final percent = controller.lastCouponValid.value
        ? controller.lastCouponPercent.value
        : 0.0;
    final discounted = widget.basePrice * (1 - (percent / 100.0));
    return double.parse(discounted.toStringAsFixed(2));
  }

  void _showAppDialog({
    required String title,
    required String message,
    bool isSuccess = false,
  }) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: isSuccess ? const Color(0xFF0E7760) : const Color(0xFF1E293B),
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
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

  Future<void> _launchInstapay() async {
    final Uri url = Uri.parse('https://ipn.eg/S/mohammadalqady/instapay/8fREG1');
    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok) {
      _showAppDialog(title: 'خطأ', message: 'تعذر فتح Instapay. حاول لاحقاً.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: const Text(
          'Instapay Payment',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF475569)),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPlanSummaryCard(),
            const SizedBox(height: 20),
            _buildInstapayActionCard(),
            const SizedBox(height: 20),
            _buildNotesCodeCard(),
            const SizedBox(height: 20),
            _buildCouponCard(),
            const SizedBox(height: 20),
            _buildHowItWorksCard(),
            const SizedBox(height: 20),
            _buildConfirmationForm(),
            const SizedBox(height: 46),
          ],
        ),
      ),
    );
  }

  Widget _buildInstapayActionCard() {
    return _buildStyledCard(
      child: Row(
        children: [
          // استخدم الشعار الصحيح من الأصول المسجلة
          Image.asset('images/insta.png', height: 40),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _launchInstapay,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A99D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Open Instapay to Pay',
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
    );
  }

  Widget _buildPlanSummaryCard() {
    return _buildStyledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Plan Summary',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.planName,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  color: Color(0xFF475569),
                ),
              ),
              Obx(() {
                final price = _finalPrice();
                return Text(
                  '${price.toStringAsFixed(2)} EGP',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCodeCard() {
    return _buildStyledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Instapay Notes Code',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Copy this code and paste it exactly in the "Notes" field on Instapay.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  generatedNotesCode,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: generatedNotesCode));
                    _showAppDialog(
                      title: 'تم النسخ',
                      message: 'تم نسخ رمز الملاحظات. قم بالذهاب إلى تطبيق Instapay وألصق الرمز في حقل "الملاحظات" عند إتمام عملية الدفع.',
                    );
                  },
                  child: const Icon(Icons.copy,
                      color: Color(0xFF475569), size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCouponCard() {
    return _buildStyledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Have a coupon? (Optional)',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: couponController,
                  decoration: _inputDecoration('Enter coupon code'),
                ),
              ),
              const SizedBox(width: 12),
              Obx(() => ElevatedButton(
                    onPressed:
                        controller.isCouponLoading.value ? null : () async {
                          final code = couponController.text.trim();
                          if (code.isEmpty) {
                            _showAppDialog(title: 'تنبيه', message: 'من فضلك أدخل كوبون أولاً.');
                            return;
                          }
                          await controller.validateCoupon(
                            code: code,
                            planCode: widget.planCode,
                          );
                          setState(() {});
                        },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                    ),
                    child: controller.isCouponLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Apply',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                  )),
            ],
          ),
          Obx(() {
            if (!controller.lastCouponValid.value) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Applied: ${controller.lastCouponCode.value} (${controller.lastCouponPercent.value.toStringAsFixed(2)}%)',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.green,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHowItWorksCard() {
    return _buildStyledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How it works',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          _buildStep('1', 'Open Instapay to go to the merchant account.'),
          _buildStep('2', 'Transfer the required amount.'),
          _buildStep('3', 'In Instapay Notes, copy & paste the code shown above.'),
          _buildStep(
              '4', 'After the transfer, fill the confirmation form below.'),
        ],
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationForm() {
    return _buildStyledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Confirm your transfer',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Provide transfer details to speed up verification.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: instapayRefController,
            decoration: _inputDecoration('Instapay reference number*'),
          ),
          // حذف حقل لصق رمز الملاحظات — سنرسله تلقائيًا
          const SizedBox(height: 20),
          Obx(() => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isPaymentLoading.value
                      ? null
                      : () {
                          final ref = instapayRefController.text.trim();

                          if (ref.isEmpty) {
                            _showAppDialog(title: 'مطلوب', message: 'رقم مرجع Instapay مطلوب.');
                            return;
                          }

                          final price = _finalPrice();
                          final discountCode = controller.lastCouponValid.value
                              ? controller.lastCouponCode.value
                              : null;

                          controller.createPayment(
                            planCode: widget.planCode,
                            finalPrice: price,
                            // إرسال الرمز المولّد تلقائيًا بدون أن يكتبه المستخدم
                            notesCode: generatedNotesCode,
                            paymentMethod: 'instapay',
                            paidAt: DateTime.now().toUtc(),
                            discountCode: discountCode,
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: controller.isPaymentLoading.value
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Submit Confirmation',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              )),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontFamily: 'Poppins',
        color: Color(0xFF475569),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _buildStyledCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E293B).withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}