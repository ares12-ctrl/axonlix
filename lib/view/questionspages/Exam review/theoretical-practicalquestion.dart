import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/Exam%20review/chapterquestions.dart';
import 'package:axonelix/view/questionspages/old%20exams/mcq&writtenpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TheoPracticalviewPage extends StatelessWidget {
  final int subjectId;
  final String subjectName;
  final String source_type;
  final int moduleId;
  final String exam_year;
  final String examKind;



  const TheoPracticalviewPage(
      {super.key, required this.subjectId, required this.subjectName, required this.source_type, required this.moduleId, required this.exam_year, required this.examKind});
      

  @override
  Widget build(BuildContext context) {
    final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage(subjectName, TheoPracticalviewPage(subjectId: subjectId, subjectName: subjectName, source_type:source_type, moduleId: moduleId, exam_year: exam_year, examKind:examKind,));

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
    if (didPop) {
      historyController.removePage(subjectName);
    }
  },
      child: Scaffold(
        drawer: const HistoryQestionDrawer(),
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
                subjectName.toUpperCase(),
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
              }
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Choose what you want to do Today',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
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
                    label: const Text('Filter', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Get.to(() => ChapterquestionviewPage(
                        subjectId: subjectId,
                        subjectName: subjectName,
                        partType: 'theoretical', source_type: source_type, moduleId: moduleId, exam_year:exam_year, examKind:examKind,
                      ));
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00AEEF), Color(0xFF0072B5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Theoretical',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.book, color: Colors.white, size: 40),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Get.to(() => McqAndWrittenfinalPage(
                        subjectId: subjectId,
                        subjectName: subjectName,
                        partType: 'practical',
                       source_type: source_type, moduleId: moduleId, exam_year:exam_year, examKind:examKind,
                      ));
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6F86D6), Color(0xFF48C6EF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Practical',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.science, color: Colors.white, size: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}