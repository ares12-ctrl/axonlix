import 'package:axonelix/controllers/Usercontroller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/supscriptioncontroller.dart'; // استخدام الكنترولر
import 'package:axonelix/view/instapay_payment_page.dart';

class PlansPage extends StatelessWidget {
  final bool isActiveSubscription;
  final String? subscriptionPlan; // البراميتر لتحديد الخطة الحالية

  const PlansPage({
    super.key,
    required this.isActiveSubscription,
    required this.subscriptionPlan, // هنا البراميتر الأساسي اللي بيحدد الخطة
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SubscriptionController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: const Text(
          'Subscription',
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

      // الزرار السفلي لو المستخدم مش مشترك
      bottomNavigationBar: GetBuilder<UserController>(
        builder: (userCtrl) {
          if (userCtrl.isActiveSubscription) {
            return const SizedBox.shrink(); // إخفاء الزر إذا كان الاشتراك نشطًا
          }
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Obx(() {
                return SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: controller.accentColorFor('basic'),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: controller.isTrialLoading.value
                        ? null
                        : () => controller.startTrial('basic'),
                    child: controller.isTrialLoading.value
                        ? const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          )
                        : const Text(
                            'Free Trial (3 days)',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                  ),
                );
              }),
            ),
          );
        },
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.isNotEmpty) {
          return Center(child: Text(controller.errorMessage.value));
        }

        // تحديد الخطة الحالية حسب البراميتر القادم
        final int currentIndex = (isActiveSubscription && subscriptionPlan != null)
            ? controller.plans.indexWhere(
                (p) => p.code.toLowerCase() == subscriptionPlan!.toLowerCase(),
              )
            : -1;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            children: [
              ...controller.plans.asMap().entries.map((entry) {
                final int index = entry.key;
                final plan = entry.value;
                final accent = controller.accentColorFor(plan.code);
                final features = controller.featuresFor(plan);

                final bool isCurrent = currentIndex != -1 && index == currentIndex;
                final bool isBefore = currentIndex != -1 && index < currentIndex;
                final bool isUpgradable = currentIndex != -1 && index > currentIndex;

                final String ctaLabel =
                    isCurrent ? 'الخطة الحالية' : (isUpgradable ? 'ترقية' : 'اشتراك');

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: PlanCard(
                    title: plan.name.toUpperCase(),
                    priceLabel: '${plan.priceEgp.toStringAsFixed(0)} EGP',
                    features: features,
                    accentColor: accent,
                    isDisabled: isBefore,
                    isCurrent: isCurrent,
                    ctaLabel: ctaLabel,
                    onSubscribe: () {
                      if (isCurrent || isBefore) return;
                      Get.to(() => InstapayPaymentPage(
                            planCode: plan.code,
                            planName: plan.name,
                            basePrice: plan.priceEgp,
                          ));
                    },
                  ),
                );
              }).toList(),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }
}

class PlanCard extends StatelessWidget {
  final String title;
  final String priceLabel;
  final List<String> features;
  final Color accentColor;
  final bool isDisabled; // يجعل البطاقة باهتة وغير قابلة للضغط عند الحاجة
  final bool isCurrent; // لإظهار علامة "Current"
  final String ctaLabel; // 'Subscribe' أو 'Upgrade' أو 'Current'
  final VoidCallback onSubscribe;

  const PlanCard({
    super.key,
    required this.title,
    required this.priceLabel,
    required this.features,
    required this.accentColor,
    required this.isDisabled,
    required this.isCurrent,
    required this.ctaLabel,
    required this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isDisabled && !isCurrent ? 0.55 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: isCurrent ? accentColor.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent ? accentColor : const Color(0xFFE2E8F0),
            width: isCurrent ? 2.5 : 1.5,
          ),
          boxShadow: [
            if (isCurrent)
              BoxShadow(
                color: accentColor.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              )
            else
              BoxShadow(
                color: const Color(0xFF1E293B).withOpacity(0.05),
                spreadRadius: 1,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(height: 6),
                      // شارة الخطة الحالية كبادج أنيق
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: accentColor, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, color: accentColor, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'الخطة الحالية',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    ...features.map((feature) => Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text(
                            feature,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color: Color(0xFF475569),
                            ),
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: isDisabled ? null : onSubscribe, // تعطيل الضغط عند الحاجة
                child: Container(
                  width: 90,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isDisabled
                        ? accentColor.withOpacity(0.75)
                        : accentColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        priceLabel,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ctaLabel, // الخطة الحالية / ترقية / اشتراك
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
