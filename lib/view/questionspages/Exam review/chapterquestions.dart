import 'package:axonelix/controllers/Chaptercontroller.dart';
import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/models/chapter.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/Exam%20review/lessonquestion.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChapterquestionviewPage extends StatefulWidget {
  final String source_type;
  final int subjectId;
  final String subjectName;
  final int moduleId;
  final String exam_year;
  final String partType;
  final String examKind;



  const ChapterquestionviewPage({
    super.key,
    required this.subjectId,
    required this.subjectName, required this.partType, required this.source_type, required this.moduleId, required this.exam_year, required this.examKind
  });

  @override
  State<ChapterquestionviewPage> createState() => _ChapterquestionviewPageState();
}

class _ChapterquestionviewPageState extends State<ChapterquestionviewPage> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ChapterController controller = Get.put(ChapterController());
    final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage(widget.partType, ChapterquestionviewPage(subjectId: widget.subjectId, subjectName:widget.subjectName, partType:widget.partType, source_type:widget.source_type, moduleId: widget.moduleId, exam_year:widget.exam_year, examKind:widget.examKind,));


    WidgetsBinding.instance.addPostFrameCallback((_) {
    controller.fetchChapters(widget.subjectId, widget.partType);
    });

    return PopScope(
       canPop: true,
  onPopInvokedWithResult: (didPop, result) {
    if (didPop) {
      historyController.removePage(widget.partType);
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
                widget.subjectName.toUpperCase(),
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
                'Choose what you want to study today',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        final ChapterController c = Get.find<ChapterController>();
                        c.applyFilter(value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search chapters...',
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
              Expanded(
                child: GetBuilder<ChapterController>(
                  builder: (chapterCtrl) {
                    if (chapterCtrl.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
      
                    if (chapterCtrl.error != null) {
                      return Center(
                        child: Text(
                          chapterCtrl.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
      
                    if (chapterCtrl.filteredChapters.isEmpty) {
                      return const Center(
                        child: Text(
                          "No chapters found.",
                          style: TextStyle(color: Colors.black54, fontSize: 16),
                        ),
                      );
                    }
      
                    return ListView.builder(
                      itemCount: chapterCtrl.filteredChapters.length,
                      itemBuilder: (context, index) {
                        final Chapter chapter = chapterCtrl.filteredChapters[index];
                        return GestureDetector(
                          onTap: () {
                            Get.to(() => LessonquestionexamviewPage(
          subjectId: widget.subjectId,
          chapterId: chapter.id,
          partType: widget.partType,
          chapterTitle: chapter.title,
          source_type:widget.source_type, moduleId: widget.moduleId, exam_year: widget.exam_year, examKind: widget.examKind,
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
                                chapter.title,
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
