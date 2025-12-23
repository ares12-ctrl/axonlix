import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/old%20exams/examyearcontroller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:axonelix/view/questionspages/old%20exams/Subjectsquestions.dart';

class Midtermviewpage extends StatefulWidget {
  final int moduleId;
  final String source;
  final String modulename;
  final String examKind;



  const Midtermviewpage({super.key, required this.moduleId, required this.source, required this.modulename, required this.examKind});

  @override
  State<Midtermviewpage> createState() => _FinalsPageState();
}

class _FinalsPageState extends State<Midtermviewpage> {
  final ExamYearController controller = Get.put(ExamYearController());

  @override
  void initState() {
    super.initState();
    // Fetch data when the page is initialized
    controller.fetchExamYears(
      moduleId: widget.moduleId,
      source: widget.source,
      examKind: widget.examKind, // exam_kind is 'final' for this page
    );
  }

  @override
  Widget build(BuildContext context) {
    final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage("Midterm", Midtermviewpage(moduleId: widget.moduleId, source:widget.source, modulename:widget.modulename, examKind:widget.examKind,));
    return PopScope(
       canPop: true,
      onPopInvokedWithResult: 
      (didPop, result) {
    if (didPop) {
      historyController.removePage("Midterm");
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
                'MIDTERM',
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
            Builder(builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu, color: Colors.black),
                onPressed: () {
                  // Scaffold.of(context).openDrawer();
                },
              );
            }),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Choose the exam year',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search by year',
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
                    label:
                        const Text('Filter', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GetBuilder<ExamYearController>(
                  builder: (controller) {
                    if (controller.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
      
                    if (controller.error != null) {
                      return Center(child: Text('Error: ${controller.error}'));
                    }
      
                    if (controller.examYears.isEmpty) {
                      return const Center(child: Text('No  MIDTERM Exams found.'));
                    }
      
                    return ListView.builder(
                      itemCount: controller.examYears.length,
                      itemBuilder: (context, index) {
                        final year = controller.examYears[index];
                        return _buildOptionButton(
                          title: year.toString(),
                          onTap: () {
                            Get.to(
                              () => SubjectsfinalPage(
                                moduleId: widget.moduleId,
                                modulename: widget.modulename,
                                source_type: widget.source,
                                exam_year: year.toString(), examKind:widget.examKind,
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton({required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 20),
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