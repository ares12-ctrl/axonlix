import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/Exam%20review/final&midterm&tplflipped.dart';
import 'package:axonelix/view/questionspages/exams/Subjectsquestions.dart';
import 'package:axonelix/view/questionspages/old%20exams/final&midterm&tplflipped.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExamAndReviewPage extends StatelessWidget {
  final int moduleId;
  final String modulename;
  const ExamAndReviewPage({
    super.key,
    required this.moduleId,
    required this.modulename,
  });

  @override
  Widget build(BuildContext context) {
    final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage(modulename, ExamAndReviewPage(moduleId: moduleId, modulename:modulename,));

    return PopScope(
       canPop: true,
      onPopInvokedWithResult: 
      (didPop, result) {
    if (didPop) {
      historyController.removePage(modulename);
    }
  },
      child: Scaffold(
        drawer: HistoryQestionDrawer(),
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Get.back(),
          ),
          title: Column(
            children: [
              TimerWidget(),
              Text(
                modulename.toUpperCase(),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            Builder(
              builder: (context) {
                return IconButton(
                  icon: const Icon(Icons.menu, color: Colors.black),
                  onPressed: () {
                     Scaffold.of(context).openDrawer();
                  },
                );
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose what you want to do Today',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
      
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search to study',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[200],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.filter_list, color: Colors.white),
                    label: const Text(
                      'Filter',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              _buildOptionButton(context, 'Exams', const Color(0xFF46A9E0), () {
                Get.to(
                  () => SubjectsquestionPage(
                    moduleId: moduleId,
                    modulename: modulename,
                    source_type: 'qbank',
                  ),
                );
              }),
              const SizedBox(height: 20),
              _buildOptionButton(
                context,
                'Old Exams',
                const Color(0xFF29C4B8),
                () {
                  Get.to(
                    () => FinalMidtermTplFlippedPage(
                      moduleId: moduleId,
                      source_type: 'old_exam', modulename:modulename,
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildOptionButton(
                context,
                'Exam Review',
                const Color(0xFFE0C146),
                () {
                  Get.to(
                    () => FinalMidtermTplFlippedreviewPage(
                      moduleId: moduleId,
                      source_type: 'exam_review', modulename:modulename,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(
    BuildContext context,
    String title,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size(double.infinity, 80),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
