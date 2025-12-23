import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/Exam%20review/examsmcqcontroller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:axonelix/view/chataipage.dart';
import 'package:axonelix/view/mainpage.dart';

class McqexamviewPage extends StatefulWidget {
  final String source_type;
  final int subjectId;
  final int moduleId;
  final String exam_year;
  final String partType;
  final String examKind;
  final int lessonId;
  final String lessonTitle;
  final int chapterId;




  const McqexamviewPage({Key? key, required this.source_type, required this.subjectId, required this.moduleId, required this.exam_year, required this.partType, required this.examKind, required this.lessonId, required this.lessonTitle, required this.chapterId, }) : super(key: key);

  @override
  _McqQuestionsPageState createState() => _McqQuestionsPageState();
}

class _McqQuestionsPageState extends State<McqexamviewPage> {
  late final ExamsMcqexamreviewController controller;
  final PageController pageController = PageController();
  final currentPageIndex = 0.obs;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ExamsMcqexamreviewController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLimitDialog();
    });
  }

  @override
  void dispose() {
    Get.delete<ExamsMcqexamreviewController>();
    pageController.dispose();
    super.dispose();
  }

  Future<void> _showLimitDialog() async {
    int limit = 10; // قيمة افتراضية
    int offset = 0; // قيمة افتراضية
    bool incorrectOnly = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.list_alt, color: const Color(0xFF46A9E0), size: 40),
                  const SizedBox(height: 8),
                  const Text(
                    'MCQ Questions',
                    style: TextStyle(
                      color: Color(0xFF46A9E0),
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'choose the number of questions',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 16),

                  // عداد الـ limit
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF7FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF46A9E0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$limit Q.',
                          style: const TextStyle(
                            color: Color(0xFF46A9E0),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () => setState(() => limit++),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF46A9E0),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => setState(() {
                            if (limit > 1) limit--;
                          }),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF46A9E0),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.remove, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // عداد الـ offset
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF7FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF46A9E0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Offset: $offset',
                          style: const TextStyle(
                            color: Color(0xFF46A9E0),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () => setState(() => offset++),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF46A9E0),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => setState(() {
                            if (offset > 0) offset--;
                          }),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF46A9E0),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.remove, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Incorrect Answers checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: incorrectOnly,
                        onChanged: (v) => setState(() => incorrectOnly = v ?? false),
                        activeColor: const Color(0xFF46A9E0),
                      ),
                      const Text(
                        'Incorrect Answers',
                        style: TextStyle(color: Colors.black54),
                      )
                    ],
                  ),

                  const SizedBox(height: 8),
                ],
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    controller.setLimit(limit);
                    controller.setInitialOffset(offset);
                    currentPageIndex.value = 0;
                    if (pageController.hasClients) {
                      pageController.jumpToPage(0);
                    }
                    controller.fetchQuestions(
                      widget.lessonId,
                      subjectId: widget.subjectId,
                      moduleId: widget.moduleId,
                      chapterId: widget.chapterId,
                      examYear: widget.exam_year,
                      sourceType: widget.source_type,
                      partType: widget.partType,
                      examKind: widget.examKind,
                      );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF29C4B8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  ),
                  child: const Text(
                    'Start Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0F4F8),
        elevation: 0,
        toolbarHeight: kToolbarHeight + 40, // تمديد ارتفاع الـ AppBar
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF3A3A3A)),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TimerWidget(),
            const SizedBox(height: 2),
            Text(
              widget.lessonTitle,
              style: const TextStyle(
                color: Color(0xFF3A3A3A),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF3A3A3A)),
            onPressed: () {},
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.questions.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }
        if (controller.error.value != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${controller.error.value}'),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    currentPageIndex.value = 0;
                    if (pageController.hasClients) {
                      pageController.jumpToPage(0);
                    }
                    controller.resetAndFetch(
                      null,
                      subjectId: widget.subjectId,
                      moduleId: widget.moduleId,
                      examYear: widget.exam_year,
                      sourceType: widget.source_type,
                      partType: widget.partType,
                      examKind: widget.examKind,
                    );
                  },
                  child: Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (controller.questions.isEmpty) {
          return Center(child: Text('No questions found.'));
        }

        return Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: controller.questions.length + 1,
                onPageChanged: (index) {
                  currentPageIndex.value = index;
                },
                itemBuilder: (context, index) {
                  if (index == controller.questions.length) {
                    // صفحة الـ Overview
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildOverviewChart(),
                          const SizedBox(height: 50), // كانت 24 لخفض الأزرار أكثر
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  final total = controller.questions.length;
                                  final lastViewedLocalIndex = total == 0
                                      ? -1
                                      : (currentPageIndex.value >= total
                                          ? total - 1
                                          : currentPageIndex.value);
                                  final newOffset = controller.initialOffset.value +
                                      (lastViewedLocalIndex + 1);
                                  controller.setInitialOffset(newOffset);
                              
                                  currentPageIndex.value = 0;
                                  if (pageController.hasClients) {
                                    pageController.jumpToPage(0);
                                  }
                                  controller.fetchQuestions(
                                    null,
                                    sourceType: widget.source_type,
                                    moduleId: widget.moduleId,
                                    examYear: widget.exam_year,
                                    subjectId: widget.subjectId,
                                    partType: widget.partType,
                                    examKind: widget.examKind,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF29C4B8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                ),
                                child: const Text(
                                  'More Questions',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: () {
                                  Get.offAll(() => const MainPage());
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF46A9E0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                ),
                                child: const Text(
                                  'Home',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }
                  final question = controller.questions[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1} - ${question.text}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3A3A3A),
                          ),
                        ),
                        if (question.image != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Container(
                              height: 200,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4AA5F7),
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: NetworkImage(question.image!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        Obx(() => Column(
                          children: question.options.map((option) {
                            final isSelected = controller.selectedOptionIds[question.id] == option.id;
                            final isCorrect = question.correctOptionId == option.id;
                            final revealed = question.correctOptionId != null;

                            // ألوان مطابقة للصورة
                            const blue  = Color(0xFF4AA5F7);
                            const green = Color(0xFF22C55E);
                            const red   = Color(0xFFDC3545);

                            Color bg = Colors.white;
                            Color border = Colors.grey.shade300;
                            Color textColor = const Color(0xFFFFFFFF);

                            // حالات اللون
                            if (revealed) {
                              if (isCorrect) {
                                bg = green;
                                border = green;
                                textColor = Colors.white;
                              } else if (isSelected) {
                                bg = red;
                                border = red;
                                textColor = Colors.white;
                              } else {
                                bg = Colors.white;
                                border = Colors.grey.shade300;
                                textColor = const Color(0xFF0F1720);
                              }
                            } else {
                              if (isSelected) {
                                bg = blue;
                                border = blue;
                                textColor = Colors.white;
                              } else {
                                bg = Colors.white;
                                border = Colors.grey.shade300;
                                textColor = const Color(0xFF0F1720);
                              }
                            }

                            // دائرة الحالة على اليسار
                            Widget leadingCircle;
                            if (!revealed && isSelected) {
                              // قبل الكشف: دائرة بيضاء فقط
                              leadingCircle = Container(
                                width: 24, height: 24,
                                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                              );
                            } else if (revealed && isCorrect) {
                              // صحيح: دائرة بيضاء مع صح خضراء
                              leadingCircle = Container(
                                width: 24, height: 24,
                                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                                alignment: Alignment.center,
                                child: const Icon(Icons.check_rounded, color: green, size: 18),
                              );
                            } else if (revealed && isSelected && !isCorrect) {
                              // خاطئ (المحدد): دائرة بيضاء مع خطأ حمراء
                              leadingCircle = Container(
                                width: 24, height: 24,
                                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                                alignment: Alignment.center,
                                child: const Icon(Icons.close_rounded, color: red, size: 18),
                              );
                            } else {
                              // الافتراضي: دائرة بلون أبيض/حدود رمادية خفيفة
                              leadingCircle = Container(
                                width: 24, height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey.shade300, width: 1.4),
                                ),
                              );
                            }

                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: revealed ? null : () => controller.selectOption(question.id, option.id),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeInOut,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: border, width: 1.4),
                                  ),
                                  child: Row(
                                    children: [
                                      leadingCircle,
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          option.text,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: textColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        )),
                        Obx(() {
                           final currentQuestion = controller.questions[index];
                           if (currentQuestion.explanation != null && currentQuestion.correctOptionId != null) {
                             return Padding(
                               padding: const EdgeInsets.only(top: 16.0),
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   const Text('Explanation:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                   const SizedBox(height: 8),
                                   Html(data: currentQuestion.explanation!),
                                 ],
                               ),
                             );
                           }
                           return const SizedBox.shrink();
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Bottom Navigation and Progress Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 46), // ارفع الحاوية 30px للأعلى
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Obx(() {
                      final total = controller.questions.length;
                      final isOverview = currentPageIndex.value == total;
                      final progressValue = (total == 0)
                          ? 0.0
                          : (isOverview ? 1.0 : ((currentPageIndex.value + 1) / total).clamp(0.0, 1.0));

                      return Column(
                        children: [
                          LinearProgressIndicator(
                            value: progressValue,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF29C4B8)),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isOverview
                                ? 'Exam Overview'
                                : 'Question ${currentPageIndex.value + 1} of ${controller.questions.length}',
                            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.grey),
                          onPressed: () {
                            if (pageController.hasClients && currentPageIndex.value > 0) {
                              pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeIn,
                              );
                            }
                          },
                        ),
                        // استبدال زر All Answers بـ Ask AI مع تمرير نص السؤال
                        Obx(() {
                          final total = controller.questions.length;
                          final isOverview = currentPageIndex.value == total;
                          if (isOverview) {
                            return const SizedBox.shrink();
                          }
                          final question = controller.questions[currentPageIndex.value];
                          final questionText = question.text;
                          final revealed = question.correctOptionId != null;

                          return Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  Get.to(() => ChatPage(initialText: questionText));
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF29C4B8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                ),
                                child: const Text('Ask AI', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                              ElevatedButton(
                                onPressed: revealed ? null : () => controller.revealAnswer(question.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF007BFF),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                ),
                                child: const Text('Show Answer', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                              Obx(() => ElevatedButton(
                                onPressed: controller.allAnswersRevealed.value ? null : () => controller.revealAllAnswers(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF007BFF),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                ),
                                child: const Text('Reveal All', style: TextStyle(color: Colors.white, fontSize: 12)),
                              )),
                            ],
                          );
                        }),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                          onPressed: () {
                            if (pageController.hasClients &&
                                currentPageIndex.value < controller.questions.length) {
                              pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeIn,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
          ],
        );
      }),
    );
  }

  Color _colorForScore(double ratio) {
    if (ratio < 0.4) return const Color(0xFFDC3545);    // red
    if (ratio < 0.7) return const Color(0xFFFF9800);    // orange
    return const Color(0xFF29C4B8);                     // teal (primary)
  }

  String _gradeTextForScore(double ratio) {
    if (ratio >= 0.9) return 'Excellent';
    if (ratio >= 0.7) return 'Good';
    return 'Keep Trying';
  }

    Widget _buildOverviewChart() {
    final total = controller.questions.length;
    final correct = controller.questions.where((q) =>
      q.correctOptionId != null &&
      controller.selectedOptionIds[q.id] == q.correctOptionId
    ).length;
    final ratio = total == 0 ? 0.0 : correct / total;

    final scoreColor = _colorForScore(ratio);
    final gradeText = _gradeTextForScore(ratio);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 0,
                  centerSpaceRadius: 70,
                  startDegreeOffset: -90,
                  sections: [
                    PieChartSectionData(
                      value: correct.toDouble(),
                      color: scoreColor,
                      showTitle: false,
                      radius: 70,
                    ),
                    PieChartSectionData(
                      value: (total - correct).toDouble(),
                      color: scoreColor.withOpacity(0.2),
                      showTitle: false,
                      radius: 70,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('MCQ', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(
                    '$correct / $total',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: scoreColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(gradeText, style: const TextStyle(color: Colors.black)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}