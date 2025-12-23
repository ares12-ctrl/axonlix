import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/controllers/medulecontroller.dart';
import 'package:axonelix/models/medule.dart';
import 'package:axonelix/view/Widgets/questionnavigation.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:axonelix/view/questionspages/Exam&oldexams&examreview.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ModulesquestionsPage extends StatelessWidget {
  final int semesterId;
  final String semestername;

  const ModulesquestionsPage({super.key, required this.semesterId, required this.semestername});

  @override
  Widget build(BuildContext context) {
    final ModulesController controller = Get.put(ModulesController());
    final historyController = Get.find<NavigationHistoryController>();
    historyController.addPage(semestername, ModulesquestionsPage(semesterId: semesterId, semestername: semestername));

    WidgetsBinding.instance.addPostFrameCallback((_) {
    controller.fetchModules(semesterId);
   });
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: 
      (didPop, result) {
    if (didPop) {
      historyController.removePage(semestername);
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
              Text(
                semestername.toUpperCase(),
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
                child: GetBuilder<ModulesController>(
                  builder: (modulesCtrl) {
                    if (modulesCtrl.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
      
                    if (modulesCtrl.error != null) {
                      return Center(child: Text(modulesCtrl.error!));
                    }
      
                    if (modulesCtrl.modules.isEmpty) {
                      return const Center(
                        child: Text(
                          "No modules found.",
                          style: TextStyle(color: Colors.black54, fontSize: 16),
                        ),
                      );
                    }
      
                    return ListView.builder(
                      itemCount: modulesCtrl.modules.length,
                      itemBuilder: (context, index) {
                        final Module module = modulesCtrl.modules[index];
                        return GestureDetector(
                          onTap: () {
                            Get.to(() => ExamAndReviewPage(moduleId: module.id, modulename: module.name,));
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
                                module.name,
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
