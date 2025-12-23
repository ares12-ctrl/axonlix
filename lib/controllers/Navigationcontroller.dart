import 'package:get/get.dart';

class NavigationHistoryController extends GetxController {
  final List<Map<String, dynamic>> _history = [];

  List<Map<String, dynamic>> get history => _history;

  /// 🟢 إضافة صفحة جديدة للهيستوري
  void addPage(String title, dynamic page) {
    if (_history.any((item) => item['title'] == title)) return;
    _history.add({'title': title, 'page': page});
    update(); // علشان GetBuilder يعرف إن فيه تحديث
  }

  /// 🔴 حذف صفحة معينة من الهيستوري بالعنوان
  void removePage(String title) {
    _history.removeWhere((item) => item['title'] == title);
    update();
  }

  /// 🧹 مسح كل الصفحات من الهيستوري
  void clearHistory() {
    _history.clear();
    update();
  }
}
