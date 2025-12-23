import 'package:axonelix/controllers/Timercontroller.dart';
import 'package:axonelix/view/loginpage.dart';
import 'package:axonelix/view/mainpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:axonelix/view/ondoardingview.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();

  //await ScreenProtector.preventScreenshotOn();
  //await ScreenProtector.protectDataLeakageOn();
  Get.put(SessionTimerController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Axonical',
      debugShowCheckedModeBanner: false,
      home: InitialScreen(),
    );
  }
}

class InitialScreen extends StatefulWidget {
  @override
  _InitialScreenState createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('access_token');
    bool onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;

    if (accessToken != null) {
      Get.off(() => MainPage());
    } else {
      if (onboardingCompleted) {
        Get.off(() => LoginPage());
      } else {
        Get.off(() => OnboardingView());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
