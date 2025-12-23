import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/controllers/semestercontroller.dart';
import 'package:axonelix/view/Widgets/flashcardnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/flashcard%20pages/modules_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FlashSemesterLearningPage extends StatelessWidget {
  final SemesterController semesterController = Get.put(SemesterController());
  

  FlashSemesterLearningPage({super.key});

  @override
  Widget build(BuildContext context) {
    final historyController = Get.put(NavigationHistoryController());
    historyController.addPage("Materials", FlashSemesterLearningPage());
    return PopScope(
      canPop: true,

      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          historyController.removePage("Materials");
        }
      },
      child: Scaffold(
        drawer: Flashcardnavigation(),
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
                'MATERIALS',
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
              Expanded(
                child: GetBuilder<SemesterController>(
                  builder: (controller) {
                    if (controller.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.error != null) {
                      return Center(child: Text(controller.error!));
                    }
                    if (controller.semesters.isEmpty) {
                      return const Center(child: Text('No semesters found.'));
                    }
                    return ListView.builder(
                      itemCount: controller.semesters.length,
                      itemBuilder: (context, index) {
                        final semester = controller.semesters[index];
                        return GestureDetector(
                          onTap: () => Get.to(
                        () => FlashModulesPage(semesterId: semester.id,semestername: semester.name),
                        transition: Transition.fadeIn,
                      ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF29C4B8), Color(0xFF0E7760)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                semester.name,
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