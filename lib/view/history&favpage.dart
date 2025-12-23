import 'package:axonelix/controllers/lessoncontroller.dart';
import 'package:axonelix/view/lessondetailpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HistoryFavoritesPage extends StatefulWidget {
  const HistoryFavoritesPage({super.key});

  @override
  State<HistoryFavoritesPage> createState() => _HistoryFavoritesPageState();
}

class _HistoryFavoritesPageState extends State<HistoryFavoritesPage> {
  late final LessonController controller;
  final TextEditingController historySearchController = TextEditingController();
  final TextEditingController favoritesSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.put(LessonController(), permanent: true);
    // تحميل البيانات
    controller.fetchCompletedLessons(limit: 50, offset: 0);
    controller.fetchFavoriteLessons(limit: 50, offset: 0);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F6FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF3F6FA),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Get.back(),
          ),
          title: Column(
            children: const [
              Text(
                'HISTORY',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                fontSize: 24,
                letterSpacing: 1.5,
                ),
              ),
              Text(
                'History & Favorites',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.black),
              onPressed: () {},
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.black54,
            indicatorColor: Colors.blue,
            tabs: [
              Tab(text: 'History'),
              Tab(text: 'Favorites'),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: TabBarView(
            children: [
              _buildHistoryTab(context),
              _buildFavoritesTab(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchRow(BuildContext context, {
    required TextEditingController searchController,
    required void Function(String) onChanged,
    required VoidCallback onReset,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,
            onChanged: onChanged,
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
          onPressed: onReset,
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
    );
  }

  Widget _buildHistoryTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSearchRow(
          context,
          searchController: historySearchController,
          onChanged: (value) => controller.applyHistoryFilter(value),
          onReset: () => controller.applyHistoryFilter(""),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: GetBuilder<LessonController>(
            builder: (ctrl) {
              if (ctrl.isLoading && ctrl.completedLessons.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (ctrl.error != null && ctrl.error!.isNotEmpty && ctrl.completedLessons.isEmpty) {
                return Center(
                  child: Text(ctrl.error!, style: const TextStyle(color: Colors.red)),
                );
              }
              if (ctrl.filteredCompletedLessons.isEmpty) {
                return const Center(
                  child: Text("No history yet.", style: TextStyle(color: Colors.black54)),
                );
              }
              return ListView.separated(
                itemCount: ctrl.filteredCompletedLessons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = ctrl.filteredCompletedLessons[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.lesson.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.chapter.title,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Get.to(() => LessonDetailsPage(
                                  lessonId: item.lesson.id,
                                  lessonTitle: item.lesson.title,
                                ));
                          },
                          child: const Icon(Icons.chevron_right, color: Colors.blue),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSearchRow(
          context,
          searchController: favoritesSearchController,
          onChanged: (value) => controller.applyFavoritesFilter(value),
          onReset: () => controller.applyFavoritesFilter(""),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: GetBuilder<LessonController>(
            builder: (ctrl) {
              if (ctrl.isLoading && ctrl.favoriteLessons.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (ctrl.error != null && ctrl.error!.isNotEmpty && ctrl.favoriteLessons.isEmpty) {
                return Center(
                  child: Text(ctrl.error!, style: const TextStyle(color: Colors.red)),
                );
              }
              if (ctrl.filteredFavoriteLessons.isEmpty) {
                return const Center(
                  child: Text("No favorites yet.", style: TextStyle(color: Colors.black54)),
                );
              }
              return ListView.separated(
                itemCount: ctrl.filteredFavoriteLessons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final lesson = ctrl.filteredFavoriteLessons[index];
                  return InkWell(
                    onTap: () {
                      Get.to(() => LessonDetailsPage(
                            lessonId: lesson.id,
                            lessonTitle: lesson.title,
                          ));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.blue[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lesson.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lesson.chapter.title,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            onPressed: () async {
                              await ctrl.removeFavoriteByLessonId(lesson.id);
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
    );
  }
}