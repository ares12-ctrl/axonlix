import 'package:axonelix/controllers/Signupcontroller.dart';
import 'package:axonelix/view/loginpage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class SignUpPage extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());

  SignUpPage({super.key});

  final List<Map<String, String>> studyYears = [
    {"title": "Year 1", "value": "y1"},
    {"title": "Year 2", "value": "y2"},
    {"title": "Year 3", "value": "y3"},
    {"title": "Year 4", "value": "y4"},
    {"title": "Year 5", "value": "y5"},
  ];

  final double fieldWidth = 320;
  final double fieldHeight = 48;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // الجزء الأخضر في الأعلى + العنوان + اللوجو + السهم (مطابق للصورة)
          Container(
            height: 200,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top , // رفع بسيط وآمن
              left: 16,
              right: 16,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF0E7760), // تم تغيير الدرجة هنا
              
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Get.offAll(() => LoginPage(), transition: Transition.leftToRight);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_left, // شكل السهم كما في الصورة
                      color: Color(0xFF2A2A2A),
                      size: 22,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      "New Account",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,            // الحجم مثل التصميم
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SvgPicture.asset(
                  "images/Logo Hor.svg",
                  height: 62,                  // حجم الشعار مثل الصورة
                  fit: BoxFit.contain,
                  color: Colors.white,
                ),
              ],
            ),
          ),
          // White card with inputs
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.only(top: 160),
              padding: const EdgeInsets.all(20),
              constraints: const BoxConstraints(maxWidth: 540),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(48),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 18,),
                    // Name
                    SizedBox(
                      width: fieldWidth,
                      height: fieldHeight,
                      child: TextField(
                        controller: authController.usernameController,
                        decoration: _inputDecoration("Username"),
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Phone Number
                    SizedBox(
                      width: fieldWidth,
                      height: fieldHeight,
                      child: TextField(
                        controller: authController.phoneNumberController,
                        keyboardType: TextInputType.phone,
                        decoration: _inputDecoration("Phone Number"),
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Email
                    SizedBox(
                      width: fieldWidth,
                      height: fieldHeight,
                      child: TextField(
                        controller: authController.emailController,
                        decoration: _inputDecoration("Email Address"),
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Academic year
                    SizedBox(
                      width: fieldWidth,
                      height: fieldHeight,
                      child: Obx(
                        () => DropdownButtonFormField<String>(
                          initialValue: authController.selectedYear.value.isEmpty
                              ? null
                              : authController.selectedYear.value,
                          decoration: _inputDecoration("Academic year"),
                          items: studyYears
                              .map(
                                (year) => DropdownMenuItem<String>(
                                  value: year["value"],
                                  child: Text(
                                    year["title"]!,
                                    style: const TextStyle(color: Colors.black87),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            authController.selectedYear.value = val!;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Password
                    SizedBox(
                      width: fieldWidth,
                      height: fieldHeight,
                      child: Obx(
                        () => TextField(
                          controller: authController.passwordController,
                          decoration: _inputDecoration("Password").copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                authController.isPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey[600],
                              ),
                              onPressed: () {
                                authController.isPasswordVisible.value =
                                    !authController.isPasswordVisible.value;
                              },
                            ),
                          ),
                          obscureText: !authController.isPasswordVisible.value,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Confirm Password
                    SizedBox(
                      width: fieldWidth,
                      height: fieldHeight,
                      child: Obx(
                        () => TextField(
                          controller: authController.confirmPasswordController,
                          decoration:
                              _inputDecoration("Confirm Password").copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                authController.isConfirmPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.grey[600],
                              ),
                              onPressed: () {
                                authController.isConfirmPasswordVisible.value =
                                    !authController.isConfirmPasswordVisible.value;
                              },
                            ),
                          ),
                          obscureText:
                              !authController.isConfirmPasswordVisible.value,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                    ),
                    SizedBox(height: 16,),
                     Obx(
                      () => Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: authController.isTermsAccepted.value,
                            onChanged: (val) =>
                                authController.isTermsAccepted.value = val ?? false,
                            activeColor: const Color(0xFF0E7760), // الدرجة الجديدة
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(color: Colors.grey[700]),
                                children: const [
                                  TextSpan(
                                      text:
                                          "By creating an account, you agree to our "),
                                  TextSpan(
                                    text: "terms and conditions.",
                                    style: TextStyle(
                                      color: Color(0xFF29C4B8), // الدرجة الجديدة
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Create New Account Button
                    SizedBox(
                      width: fieldWidth,
                      height: fieldHeight,
                      child: Obx(
                        () => ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF29C4B8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: authController.isLoading.value
                              ? null
                              : () => authController.register(),
                          child: authController.isLoading.value
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "Create New Account",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),


                   


                    

                    const SizedBox(height: 12),

                    // Bottom link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already have an account? ",
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.offAll(() => LoginPage(),
                                transition: Transition.leftToRight);
                          },
                          child: const Text(
                            "Log in",
                            style: TextStyle(
                              color: Color(0xFF29C4B8), // الدرجة الجديدة
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF707070)),
      filled: true,
      fillColor: const Color(0x408C8C8C),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF0E7760)),
      ),
    );
  }
}
