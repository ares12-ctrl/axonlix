import 'package:get/get.dart';

class MainController extends GetxController {
  int selectedIndex = 2;

  void changeIndex(int idx) {
    selectedIndex = idx;
    update(); // يحدث واجهة GetBuilder
  }
}
