import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:axonelix/controllers/Usercontroller.dart';
import 'package:axonelix/view/loginpage.dart';
import 'package:axonelix/view/planspage.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UserController>(
      init: UserController(),
      initState: (_) {
        Get.find<UserController>().fetchUserInfo();
      },
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC), // Light background color
          appBar: AppBar(
            backgroundColor: const Color(0xFFF8FAFC),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onPressed: () => Get.back(),
            ),
            title: Column(
              children: [
                const Text(
                  'PROFILE',
                  style: TextStyle(
                    color: const Color(0xFF333333), // Dark Blue
                    fontWeight: FontWeight.w900,
                fontSize: 24,
                letterSpacing: 1.5,
                  ),
                ),
                const Text(
                  'My information',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.menu, color:  Color(0xFF333333)),
                onPressed: () {
                  // Handle menu action
                },
              ),
              // زر تسجيل الخروج الجديد
              IconButton(
                icon: const Icon(Icons.logout, color:  Color(0xFF333333)),
                onPressed: () {
                  _showLogoutConfirmationDialog(context);
                },
              ),
            ],
          ),
          body: controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : controller.error != null
                  ? Center(child: Text('Error: ${controller.error}'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 30),
                          // Profile Picture
                          CircleAvatar(
                            
                            radius: 60,
                            backgroundColor: const Color(0xFFC2DAF0), // Lighter blue
                            child: SvgPicture.asset(
                              'images/student-hat-svgrepo-com.svg',
                              width: 90,
                              height: 90,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF0C4295), // Brighter blue
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),

                          // User Info Section
                          _buildInfoRow('Name', controller.username),
                          _buildInfoRow('Email', controller.email),
                          _buildSubscriptionRow(
                            'Subscription',
                            controller.plan,
                            () {
                              Get.to(() =>  PlansPage(
                                isActiveSubscription: controller.isActiveSubscription, subscriptionPlan: controller.plan,
                              )); // الانتقال لصفحة الخطط مع تمرير حالة الاشتراك
                            },
                            true, // إظهار زر "الخطط" دائمًا
                          ),

                          const SizedBox(height: 50),

                          // Edit Profile Button
                          ElevatedButton(
                            onPressed: () {
                              // TODO: Implement Edit Profile functionality
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF29C4B8), // Teal color from image
                              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Edit Profile info',
                              style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
        );
      },
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    Get.defaultDialog(
      title: "Logout",
      backgroundColor: Colors.white,
      titleStyle: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
      middleText: "Are you sure you want to logout?",
      middleTextStyle: const TextStyle(color: Colors.black),
      confirm: ElevatedButton(
        onPressed: () async {
          await Get.find<UserController>().logout();
          Get.offAll(() => LoginPage());
        },
        child: const Text("Logout"),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B82F6),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: const Text(
          "Cancel",
          style: TextStyle(color: Colors.grey),
        ),
      ),
      radius: 15,
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF6B7280), // Grayish color
                fontSize: 16,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFF3B82F6), // Blue color
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionRow(
    String title,
    String value,
    VoidCallback onUpgrade,
    bool showUpgrade,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 16,
              ),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF3B82F6),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (showUpgrade)
            const SizedBox(width: 15),
          if (showUpgrade)
            GestureDetector(
              onTap: onUpgrade,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444), // Red color
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Plans',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}