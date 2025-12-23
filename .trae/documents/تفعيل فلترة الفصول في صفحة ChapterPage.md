## الهدف
- جعل زر `Filter` يفلتر قائمة الفصول بناءً على النص المُدخل في حقل البحث.

## التغييرات المطلوبة
- إضافة حالة بحث وقائمة نتائج مفلترة داخل `ChapterController`.
- ربط حقل البحث بـ `TextEditingController` في الصفحة للاحتفاظ بالقيمة حتى بعد إعادة البناء.
- تعديل منطقي عرض القائمة ليستخدم `filteredChapters` بدلًا من `chapters` عند وجود فلترة.
- استدعاء الفلترة عند الضغط على زر `Filter` فقط (وليس أثناء الكتابة).

## خطوات التنفيذ
1. تحديث `Chaptercontroller.dart`:
   - إضافة `List<Chapter> filteredChapters = [];` و `String searchQuery = ""`.
   - في نهاية `fetchChapters(...)` تعيين `filteredChapters = chapters`.
   - إضافة دالة `applyFilter(String query)`:
     - تنظيف المدخل `trim`.
     - إن كان فارغًا: `filteredChapters = chapters`.
     - غير ذلك: تصفية بـ `title.toLowerCase().contains(query.toLowerCase())`.
     - استدعاء `update()` بعد التعديل.

2. تحديث `Chapterpage.dart`:
   - تحويل `ChapterPage` من `StatelessWidget` إلى `StatefulWidget` للاحتفاظ بـ `TextEditingController`.
   - إنشاء `final TextEditingController searchController = TextEditingController();` داخل الحالة.
   - تمرير `searchController` إلى `TextField` عبر `controller:`.
   - ربط زر `Filter` باستدعاء: `controller.applyFilter(searchController.text);`.
   - في `GetBuilder` عرض `chapterCtrl.filteredChapters` بدل `chapterCtrl.chapters` في `ListView.builder` واحتساب `itemCount`.
   - إبقاء باقي السلوك كما هو.

3. الحالات الخاصة
- إن كانت القائمة فارغة بعد الفلترة، إظهار رسالة "No chapters found." الحالية.
- إن كان البحث فارغًا، إعادة القائمة الكاملة.

## التحقق
- فتح الصفحة بعد جلب الفصول، كتابة نص في البحث والضغط على `Filter`.
- التأكد من أن النتائج المعروضة تُطابق العناوين المحتوية على النص (بدون حساسية لحالة الأحرف).
- تجربة نص غير موجود لتظهر رسالة عدم وجود نتائج.

هل ترغب بالمضي قدمًا لتنفيذ هذه التغييرات؟