import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/controllers/subjectcontroller.dart';
import 'package:axonelix/models/subject.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/Exam%20review/theoretical-practicalquestion.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubjectsviewPage extends StatefulWidget {
  final int moduleId;
  final String modulename;
  final String source_type;
  final String exam_year;
  final String examKind;



  const SubjectsviewPage(
      {super.key, required this.moduleId, required this.modulename, required this.source_type, required this.exam_year, required this.examKind});

  @override
  State<SubjectsviewPage> createState() => _SubjectsviewPageState();
}

class _SubjectsviewPageState extends State<SubjectsviewPage> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SubjectController controller = Get.put(SubjectController());
    final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage(widget.modulename, SubjectsviewPage(moduleId: widget.moduleId, modulename: widget.modulename, source_type:widget.source_type, exam_year:widget.exam_year, examKind:widget.examKind,));


    WidgetsBinding.instance.addPostFrameCallback((_) {
    controller.fetchSubjects(widget.moduleId);
    
    });
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: 
       (didPop, result) {
    if (didPop) {
      historyController.removePage(widget.modulename);
    }
  }
      ,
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
                widget.modulename.toUpperCase(),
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
              const Text(
                'Choose what you want to do Today',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        final SubjectController c = Get.find<SubjectController>();
                        c.applyFilter(value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search to study',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: null,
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
                    onPressed: () {
                      controller.applyFilter(searchController.text);
                    },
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
              Expanded(
                child: GetBuilder<SubjectController>(
                  builder: (subjectsCtrl) {
                    if (subjectsCtrl.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
      
                    if (subjectsCtrl.error != null) {
                      return Center(
                        child: Text(
                          subjectsCtrl.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
      
                    if (subjectsCtrl.filteredSubjects.isEmpty) {
                      return const Center(
                        child: Text(
                          "No subjects found.",
                          style: TextStyle(color: Colors.black54, fontSize: 16),
                        ),
                      );
                    }
      
                    return ListView.builder(
                      itemCount: subjectsCtrl.filteredSubjects.length,
                      itemBuilder: (context, index) {
                        final Subject subject = subjectsCtrl.filteredSubjects[index];
                        return GestureDetector(
                          onTap: () {
                            Get.to(() => TheoPracticalviewPage(
                                  subjectId: subject.id,
                                  subjectName: subject.name,
                                  source_type:widget.source_type,
                                  moduleId: widget.moduleId,
                                  exam_year: widget.exam_year,
                                  examKind: widget.examKind,
                                ));
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xFF46A9E0),
                            ),
                            child: Center(
                              child: Text(
                                subject.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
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
}
