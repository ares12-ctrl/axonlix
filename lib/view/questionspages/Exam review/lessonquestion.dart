import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/controllers/lessoncontroller.dart';
import 'package:axonelix/models/lesson.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/Exam%20review/mcq&writtenpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LessonquestionexamviewPage extends StatefulWidget {
  final int subjectId;
  final int chapterId;
  final String partType;
  final String chapterTitle;
  final String source_type;
  final int moduleId;
  final String exam_year;
  final String examKind;

  const LessonquestionexamviewPage({
    super.key,
    required this.subjectId,
    required this.chapterId,
    required this.partType,
    required this.chapterTitle, required this.source_type, required this.moduleId, required this.exam_year, required this.examKind,
  });

  @override
  State<LessonquestionexamviewPage> createState() => _LessonquestionexamviewPageState();
}

class _LessonquestionexamviewPageState extends State<LessonquestionexamviewPage> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LessonController controller = Get.put(LessonController());
    final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage(widget.chapterTitle, LessonquestionexamviewPage(subjectId: widget.subjectId, chapterId: widget.chapterId, partType: widget.partType, chapterTitle:widget.chapterTitle, source_type: widget.source_type, moduleId: widget.moduleId, exam_year:widget.exam_year, examKind: widget.examKind,));

   WidgetsBinding.instance.addPostFrameCallback((_) {
    controller.fetchLessons(
      subjectId: widget.subjectId,
      chapterId: widget.chapterId,
      partType: widget.partType,
    );
    });

    return PopScope(
      canPop: true,
  onPopInvokedWithResult: (didPop, result) {
    if (didPop) {
      historyController.removePage(widget.chapterTitle);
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
                widget.chapterTitle.toUpperCase(),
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
                'Choose your lesson for today',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        final LessonController c = Get.find<LessonController>();
                        c.applyFilter(value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search lessons...',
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
                child: GetBuilder<LessonController>(
                  builder: (lessonCtrl) {
                    if (lessonCtrl.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
    
                    if (lessonCtrl.error != null) {
                      return Center(
                        child: Text(
                          lessonCtrl.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
    
                    if (lessonCtrl.filteredLessons.isEmpty) {
                      return const Center(
                        child: Text(
                          "No lessons found.",
                          style: TextStyle(color: Colors.black54, fontSize: 16),
                        ),
                      );
                    }
    
                    return ListView.builder(
                      itemCount: lessonCtrl.filteredLessons.length,
                      itemBuilder: (context, index) {
                        final Lesson lesson = lessonCtrl.filteredLessons[index];
                        return GestureDetector(
                          onTap: () {
                             Get.to(() => McqAndWrittenviewPage(
          lessonId: lesson.id,
          lessonTitle: lesson.title, 
          source_type:widget.source_type, subjectId: widget.subjectId, moduleId: widget.moduleId, exam_year:widget.exam_year, partType:widget.partType, examKind:widget.examKind, chapterId: widget.chapterId,));
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xFF46A9E0),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    lesson.title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    lesson.isFavorite ? Icons.favorite : Icons.favorite_border,
                                    color: lesson.isFavorite ? Colors.red : Colors.white,
                                  ),
                                  onPressed: () {
                                    if (lesson.isFavorite) {
                                      lessonCtrl.removeLessonFromFavorites(lesson.id);
                                    } else {
                                      lessonCtrl.addLessonToFavorites(lesson.id);
                                    }
                                  },
                                ),
                              ],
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
