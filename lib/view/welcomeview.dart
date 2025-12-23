import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:axonelix/view/loginpage.dart';
import 'package:axonelix/view/signup_page.dart';

class WelcomeView extends StatefulWidget {
  const WelcomeView({super.key});

  @override
  State<WelcomeView> createState() => _WelcomeViewState();
}

class _WelcomeViewState extends State<WelcomeView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _bgTop;
  late Animation<double> _bgRadius;
  late Animation<double> _whiteLogoOpacity;
  late Animation<double> _colorLogoOpacity;
  late Animation<double> _colorLogoYOffsetPercent;
  late Animation<double> _contentOpacity;
  late Animation<double> _contentOffset;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2200),
      vsync: this,
    );

    _bgTop = Tween<double>(begin: 0.0, end: 0.48).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.70, curve: Curves.easeInOutCubic),
      ),
    );

    _bgRadius = Tween<double>(begin: 0.0, end: 50.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.70, curve: Curves.easeInOut),
      ),
    );

    _whiteLogoOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _colorLogoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.63, 0.86, curve: Curves.easeOut),
      ),
    );

    // سيبنا الشعار زي ما هو
    _colorLogoYOffsetPercent = Tween<double>(begin: 0.03, end: -0.07).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.63, 0.86, curve: Curves.easeOutBack),
      ),
    );

    _contentOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.80, 1.0, curve: Curves.easeIn),
      ),
    );

    _contentOffset = Tween<double>(begin: 40.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.80, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final double bgTop = _bgTop.value * size.height;
          final double logoTop =
              bgTop - 160 + size.height * _colorLogoYOffsetPercent.value;

          return Stack(
            children: [
              // الخلفية المتدرجة
              Positioned(
                top: bgTop,
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(_bgRadius.value),
                    topRight: Radius.circular(_bgRadius.value),
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0A3D91), Color(0xFF44D7E9)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Opacity(
                        opacity: _whiteLogoOpacity.value,
                        child: SvgPicture.asset(
                          'images/logowhite.svg',
                          width: 180,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // الشعار الملون
              Positioned(
                top: logoTop.clamp(0.0, size.height * 0.40),
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _colorLogoOpacity.value,
                  child: SvgPicture.asset(
                    'images/logocoloers.svg',
                    width: 160,
                  ),
                ),
              ),

              // المحتوى (الكلام والأزرار)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                top: bgTop - 130, // ✅ طلعنا الكلام والأزرار فوق شوية بس
                child: IgnorePointer(
                  ignoring: _contentOpacity.value == 0,
                  child: Opacity(
                    opacity: _contentOpacity.value,
                    child: Transform.translate(
                      offset: Offset(0, _contentOffset.value),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const SizedBox(height: 10),
                          const Text(
                            'Welcome',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'Here you will find any Medical Materials.\nQuestions, flash cards from any year you need',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 35),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: ElevatedButton(
                              onPressed: () => Get.to(() => LoginPage(),
                                  transition: Transition.fadeIn),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                                backgroundColor: const Color(0xFF46A9E0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: ElevatedButton(
                              onPressed: () => Get.to(() => SignUpPage(),
                                  transition: Transition.fadeIn),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Create New Account',
                                style: TextStyle(
                                  color: Color(0xFF0A3D91),
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 100), // كانت 90 زودناها عشان نطلعهم فوق سنة
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
