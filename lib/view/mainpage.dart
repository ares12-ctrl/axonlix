import 'package:axonelix/controllers/Timercontroller.dart';
import 'package:axonelix/controllers/Usercontroller.dart';
import 'package:axonelix/controllers/maincontroller.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/learningpage.dart';
import 'package:axonelix/view/profilepage.dart';
import 'package:axonelix/view/semsterpage.dart';
import 'package:axonelix/view/task_page.dart';
import 'package:axonelix/view/history&favpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:circular_bottom_navigation/circular_bottom_navigation.dart';
import 'package:circular_bottom_navigation/tab_item.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final UserController userController = Get.put(UserController());
  final MainController mainController = Get.put(MainController());
  final timerController = Get.find<SessionTimerController>();

  late CircularBottomNavigationController _navController;

  // رتب الصفحات: Learning, Tracking, Home, History & Favorites, Profile
  final List<Widget> _pages = [
    // Learning
    LearningPage(),
    // Tracking
    TaskPage(),
    // Home (الصفحة الرئيسية)
    SemesterPage(),
    // History & Favorites
    HistoryFavoritesPage(),
    // Profile
    ProfilePage(),
  ];

  // عناصر الـ Bottom Navigation بنفس ترتيب الصورة، وHome في المنتصف
  final List<TabItem> _navItems = [
    TabItem(
      Icons.menu_book,
      "Learning",
      Colors.blue,
      labelStyle: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
    ),
    TabItem(
      Icons.pie_chart,
      "Tracking",
      Colors.blue,
      labelStyle: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
    ),
    TabItem(
      Icons.home,
      "Home",
      Colors.blue,
      labelStyle: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
    ),
    TabItem(
      Icons.history,
      "History & Favorites",
      Colors.blue,
      labelStyle: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
    ),
    TabItem(
      Icons.person,
      "Profile",
      Colors.blue,
      labelStyle: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize nav controller with current index (safe)
    final initialIndex = (mainController.selectedIndex >= 0 && mainController.selectedIndex < _navItems.length)
        ? mainController.selectedIndex
        : 0;
    _navController = CircularBottomNavigationController(initialIndex);

    // Fetch user info once after widget initialization
    // If you prefer to run after first frame: wrap with addPostFrameCallback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      userController.fetchUserInfo();
    });
  }

  @override
  void dispose() {
    _navController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder: (_) {
        // ensure selected index is inside bounds
        int safeIndex = mainController.selectedIndex;
        if (safeIndex < 0 || safeIndex >= _pages.length) {
          safeIndex = 0;
        }

        // keep nav controller in sync with main controller
        if (_navController.value != safeIndex) {
          // update controller value without causing unwanted side-effects
          _navController.value = safeIndex;
        }

        return Scaffold(
          appBar: AppBar(
  backgroundColor: Colors.transparent,
 title: TimerWidget(),
 centerTitle: true,
),

          backgroundColor: const Color(0xFFF3F6FA),
            body: Padding(
            padding: const EdgeInsets.only(bottom: 70),
            child: _pages[safeIndex],
          ),
          extendBody: true,
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.only(bottom: 45, left: 5, right: 5),
            child: IconTheme(
              data: const IconThemeData(color: Colors.blue,),
              child: CircularBottomNavigation(
                _navItems,
                controller: _navController,
                selectedPos: safeIndex,
                circleSize: 70,
                barHeight: 90,
                barBackgroundColor: Colors.white,
                backgroundBoxShadow: const <BoxShadow>[
                  BoxShadow(color: Colors.black45, blurRadius: 10.0),
                ],
                animationDuration: const Duration(milliseconds: 300),
                selectedCallback: (int? selectedPos) {
                  final pos = selectedPos ?? 0;
                  // keep both controller & main controller synced
                  if (pos >= 0 && pos < _pages.length) {
                    mainController.changeIndex(pos);
                    _navController.value = pos;
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------- Drawer (left unchanged except small safety) ----------
  

  

  

  }
