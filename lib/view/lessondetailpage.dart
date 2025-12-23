import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/chataipage.dart';
import 'package:axonelix/view/add_flashcardpage.dart';
import 'package:axonelix/view/questionspages/exams/mcq&writtenpage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:axonelix/controllers/lessondetailcontroller.dart';

class LessonDetailsPage extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;

  const LessonDetailsPage({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  State<LessonDetailsPage> createState() => _LessonDetailsPageState();
}

class _LessonDetailsPageState extends State<LessonDetailsPage> {
  final LessonDetailsController controller = Get.put(LessonDetailsController());
  final WebViewController webViewController = WebViewController();

  @override
  void initState() {
    super.initState();

    controller.fetchLessonDetails(widget.lessonId).then((_) {
      if (controller.lessonDetails != null) {
        final String desktopStyledHtml =
            """
          <html>
            <head>
              <!-- نخلي الصفحة تعتبر نفسها كمبيوتر -->
              <meta name="viewport" content="width=1280, initial-scale=0.4, minimum-scale=0.2, maximum-scale=3.0, user-scalable=yes">
              <style>
                html, body {
                  width: 1280px; /* عرض كمبيوتر */
                  margin: 0 auto;
                  font-family: Arial, sans-serif;
                  background-color: #fff;
                  color: #000;
                  overflow-x: auto; /* ✅ السماح بالتمرير الأفقي */
                  overflow-y: visible;
                  zoom: 1.0;
                }

                img, video, iframe {
                  max-width: 100%;
                  height: auto;
                }

                * {
                  box-sizing: border-box;
                }
              </style>
            </head>
            <body>
              ${controller.lessonDetails!.content}
            </body>
          </html>
        """;

        webViewController
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setUserAgent(
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) "
            "Chrome/120.0.0.0 Safari/537.36",
          )
          ..enableZoom(true)
          ..loadHtmlString(desktopStyledHtml);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.error.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.error.value,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            controller.fetchLessonDetails(widget.lessonId),
                        child: const Text('ٌRetry'),
                      ),
                    ],
                  ),
                );
              }

              if (controller.lessonDetails == null) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        "لا توجد بيانات",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              return WebViewWidget(controller: webViewController);
            }),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios, color: Colors.blue[800]),
        onPressed: () => Get.back(),
      ),
      title: Column(
        children: [
          TimerWidget(),
          Text(
            widget.lessonTitle.toUpperCase(),
            style: TextStyle(
              color: Colors.blue[800],
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          
        ],
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: Icon(Icons.more_vert, color: Colors.blue[800]),
          onPressed: () => _showOptionsBottomSheet(context),
        ),
      ],
    );
  }

  void _showOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // Make background transparent
      builder: (context) {
        return Obx(
          () => Container(
            height: 250, // Set a fixed height to make it taller
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(25),
              ), // Rounded corners only at the top
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceAround, // Distribute items evenly
                children: [
                  _buildBottomSheetItemWithSvg('images/ai.svg', 'Ask AI', () {
                    Get.to(
                      () => ChatPage(
                        initialText:
                            'My question is about the lesson: ${widget.lessonTitle}',
                      ),
                    );
                  }),
                  _buildBottomSheetItem(Icons.sd_card, 'Add Card', () {
                    Get.to(() => AddFlashcardPage(lessonId: widget.lessonId));
                  }),
                  _buildBottomSheetItemWithSvg(
                    'images/gotoexam.svg',
                    'Go to Exam',
                    () {
                       Get.to(() => McqAndWrittenPage(
                   lessonId: widget.lessonId,
                   lessonTitle: widget.lessonTitle, source_type: 'qbank',
                    ));
                    },
                  ),
                  _buildBottomSheetItem(
                    controller.isMarkedDone.value
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                    'Done Reading',
                    () {
                      controller.markLessonAsDone(widget.lessonId);
                    },
                    isActive: controller.isMarkedDone.value,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isActive = false,
  }) {
    final color = isActive ? Colors.green : Colors.blue[800];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color!.withOpacity(0.1),
            child: Icon(icon, size: 30, color: color),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildBottomSheetItemWithSvg(
    String assetName,
    String label,
    VoidCallback onTap,
  ) {
    final bool isAi = assetName.contains('ai');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isAi
                  ? const LinearGradient(
                      colors: [Color(0xFF44D7E9), Color(0xFF7750E3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isAi ? null : Colors.blue,
            ),
            child: Center(
              child: SvgPicture.asset(
                assetName,
                width: 30,
                height: 30,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: Colors.blue[800], fontSize: 12)),
        ],
      ),
    );
  }
}
