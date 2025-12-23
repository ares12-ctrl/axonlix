import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/old%20exams/Midtermpage.dart';
import 'package:axonelix/view/questionspages/old%20exams/TPL&Flippedpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:axonelix/view/questionspages/old%20exams/finalspage.dart';

class FinalMidtermTplFlippedPage extends StatelessWidget {
  final int moduleId;
  final String source_type;
  final String modulename;

  const FinalMidtermTplFlippedPage({
    super.key,
    required this.moduleId,
    required this.source_type,
    required this.modulename,
  });

  @override
  Widget build(BuildContext context) {
     final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage("Old Exams", FinalMidtermTplFlippedPage(moduleId: moduleId, source_type:source_type, modulename: modulename,));
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: 
      (didPop, result) {
    if (didPop) {
      historyController.removePage("Old Exams");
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
              const Text(
                'OLD EXAMS',
                style: TextStyle(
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
              const SizedBox(height: 20),
              _buildOptionButton(
                title: 'Finals',
                onTap: () {
                  Get.to(
                    () => FinalsPage(
                      moduleId: moduleId,
                      source: source_type,
                      modulename: modulename,
                      examKind: 'final',
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildOptionButton(
                title: 'Mid Term',
                onTap: () {
                  Get.to(
                    () => Midtermoldpage(
                      moduleId: moduleId,
                      source: source_type,
                      modulename: modulename,
                      examKind: 'midterm',
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildOptionButton(
                title: 'TPL & Flipped',
                onTap: () {
                  Get.to(
                    () => TplFlippedPage(
                      moduleId: moduleId,
                      source: source_type,
                      modulename: modulename,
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

  Widget _buildOptionButton({
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF29C4B8),
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
