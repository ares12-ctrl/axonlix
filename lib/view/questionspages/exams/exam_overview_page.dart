import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExamOverviewPage extends StatelessWidget {
  final String title;
  final int total;
  final int correct;

  const ExamOverviewPage({
    super.key,
    required this.title,
    required this.total,
    required this.correct,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : correct / total;
    final gradeText = ratio >= 0.9
        ? 'Excellent'
        : ratio >= 0.7
            ? 'Good'
            : 'Keep Trying';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            TimerWidget(),
            Text(title.toUpperCase(),
            style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Exam Overview',
                style: TextStyle(color: Colors.blueGrey, fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: ratio.clamp(0.0, 1.0),
                      strokeWidth: 18,
                      backgroundColor: const Color(0xFF29C4B8).withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF29C4B8)),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'MCQ',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$correct / $total',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF29C4B8)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          gradeText,
                          style: const TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF29C4B8),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: const Text('All Answers', style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: const Text('Return to lessons', style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: const Text('Return Home', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}