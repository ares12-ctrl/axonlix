import 'package:axonelix/controllers/Timercontroller.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:axonelix/controllers/semestercontroller.dart';
import 'package:axonelix/controllers/Usercontroller.dart';
import 'package:axonelix/controllers/homecontroller.dart';
import 'package:axonelix/view/Widgets/continuelearning.dart';
import 'package:axonelix/view/Widgets/learn_new_subject_card.dart';
import 'package:axonelix/view/Widgets/treewidget.dart';
import 'package:axonelix/view/Widgets/widgethome.dart';
import 'package:axonelix/view/chataipage.dart';
import 'package:axonelix/view/modules_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class SemesterPage extends StatefulWidget {
  const SemesterPage({super.key});

  @override
  State<SemesterPage> createState() => _SemesterPageState();
}

class _SemesterPageState extends State<SemesterPage> {
  // الكنترولرز موجودين كما في مشروعك — لم أغير المنطق
  final SemesterController semesterController = Get.put(SemesterController());
  final UserController userController = Get.put(UserController());
  final HomeController homeController = Get.put(HomeController());
  final timerController = Get.find<SessionTimerController>();

  @override
  void initState() {
    super.initState();
    // نفس استدعاءات الفيتش (من الكود الأصلي)
    userController.fetchUserInfo();
    userController.fetchStreak();
    semesterController.fetchSemesters();
    homeController.fetchHomeData();
  }

  @override
  Widget build(BuildContext context) {
    // لكون الصفحة جزء من Navigation موجود بالفعل في المشروع، لم أضف Scaffold
    return Stack(
      children: [
        RefreshIndicator(
          backgroundColor: Colors.white,
          color: Colors.black,
          onRefresh: () async {
            await userController.fetchUserInfo();
            await userController.fetchStreak();
            await semesterController.fetchSemesters();
            await homeController.fetchHomeData();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 20.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GetBuilder<UserController>(
                  builder: (controller) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Avatar - Larger and using the specified SVG
                        SizedBox(
                          width: 160,
                          height: 160,
                          child: ClipOval(
                            child: Container(
                              color: const Color(0xFFC2DAF0),
                              padding: const EdgeInsets.all(18),
                              child: SvgPicture.asset(
                                'images/student-hat-svgrepo-com.svg',
                                fit: BoxFit.contain,
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFF0C4295),
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              // Streak Number and Icon
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    '${controller.currentStreak}',
                                    style: const TextStyle(
                                      color: Color(0xFFFF7A00),
                                      fontSize: 36,
                                      fontWeight: FontWeight.w900, // Very bold
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4.0),
                                    child: Icon(
                                      Icons.local_fire_department,
                                      color: Color(0xFFFF7A00),
                                      size: 30,
                                    ),
                                  ),
                                ],
                              ),

                              // Plan Badge - Moved before 'Study Streak'
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF29C4B8),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  controller.plan.isNotEmpty
                                      ? controller.plan
                                      : 'Basic sub.',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),

                              // Study Streak Text
                              const Text(
                                'Study Streak',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0A3D91),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Welcome Message
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: const Color(0xFFC2DAF0),
                                ),
                                height: 28,
                                child: Row(
                                  children: [
                                    Text(
                                      ' Welcome, ${controller.username.isNotEmpty ? controller.username : 'User'}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF0A3D91),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.waving_hand,
                                      size: 16,
                                      color: Color(0xFF0A3D91),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Last Lesson Section
                              const Text(
                                'Last lesson session:',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              InkWell(
                                onTap: () {},
                                child: Row(
                                  children: const [
                                    Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: Colors.blue,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Lesson 1',
                                      style: TextStyle(
                                        color: Colors.black54,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Spacer(),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 14,
                                      color: Colors.black54,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // باقي الصفحة فاضي كما طلبت — اتركت مساحة كبيرة للـ content اللى هنعملها بعدين
                Obx(() {
                  if (homeController.isLoading.value) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Expanded(child: ShimmerInfoCard()),
                        SizedBox(width: 8),
                        Expanded(child: ShimmerInfoCard()),
                        SizedBox(width: 8),
                        Expanded(child: ShimmerInfoCard()),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: InfoCard(
                              value: homeController.solvedQs.value.toString(),
                              text: 'Solved questions',
                              icon: Icons.list_sharp,
                              color: const Color(0xFF0A3D91),
                              color2: const Color(0xFF44D7E9),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InfoCard(
                              value: homeController.studyTodayMin.value
                                  .toString(),
                              text: 'Study Minutes',
                              icon: Icons.watch_later_rounded,
                              color: const Color(0xFF0E7760),
                              color2: const Color(0xFF29C4B8),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InfoCard(
                              value: homeController.favLessonsTotal.value
                                  .toString(),
                              text: 'Fav lessons',
                              icon: Icons.favorite,
                              color: const Color(0xFF0A3D91),
                              color2: const Color(0xFF44D7E9),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // إضافة ويدجت الشجرة
                      TreeWidget(
                        treeCount: homeController.treesToday.value,
                        onStartPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              final List<int> durationOptions = [
                                15,
                                25,
                                30,
                                45
                              ];
                              int selectedValue =
                                  timerController.selectedMinutes.value;
                              if (!durationOptions.contains(selectedValue)) {
                                selectedValue = 25; // Default to 25
                              }

                              return StatefulBuilder(
                                builder: (context, setState) {
                                  return AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    backgroundColor: Colors.white,
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'images/clockstart.svg',
                                          color:  const Color(0xFF46A9E0),
                                          height: 100,
                                        ),
                                        const SizedBox(height: 20),
                                        const Text(
                                          'Select Study Time',
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF00B8D4),
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        const Text(
                                          'each 25 min build a tree',
                                          style: TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        GestureDetector(
                                          onTap: () async {
                                            final result = await showDialog<int>(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return AlertDialog(
                                                  backgroundColor: Colors.white,
                                                  title: const Text('Select Duration',style: TextStyle(color:Color(0xFF0A3D91) ),),
                                                  content: SizedBox(
                                                    width: double.minPositive,
                                                    child: ListView.builder(
                                                      shrinkWrap: true,
                                                      itemCount: durationOptions.length,
                                                      itemBuilder: (BuildContext
                                                          context,
                                                          int index) {
                                                        return ListTile(
                                                          title: Text(
                                                              '${durationOptions[index]} minutes'),
                                                          onTap: () {
                                                            Navigator.of(context).pop(
                                                                durationOptions[
                                                                    index]);
                                                          },
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                );
                                              },
                                            );

                                            if (result != null) {
                                              setState(() {
                                                selectedValue = result;
                                              });
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 20, vertical: 15),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                  color: const Color(0xFF00B8D4),
                                                  width: 1),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  '$selectedValue:00 min',
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                const Icon(Icons.alarm,
                                                    color: Color(0xFF00B8D4)),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        ElevatedButton(
                                          onPressed: () {
                                            if (timerController.isRunning.value) {
                                              Navigator.pop(context);
                                              showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    AlertDialog(
                                                  backgroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16),
                                                  ),
                                                  title: const Text(
                                                    'Session Active',
                                                    style: TextStyle(
                                                      color: Color(0xFF0A3D91),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  content: const Text(
                                                    'A study session is already running.',
                                                    style: TextStyle(
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context),
                                                      child: const Text(
                                                        'OK',
                                                        style: TextStyle(
                                                          color: Color(
                                                            0xFF29C4B8,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                              return;
                                            }
                                            timerController.selectedMinutes
                                                .value = selectedValue;
                                            timerController.startSession();
                                            Navigator.pop(context);
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF29C4B8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 50,
                                                    vertical: 15),
                                          ),
                                          child: const Text(
                                            'Start Now',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  );
                }),

                const SizedBox(height: 24),

                const ContinueLearningCard(),
                const SizedBox(height: 24),
                GetBuilder<SemesterController>(
                  builder: (controller) {
                    if (controller.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (controller.error != null) {
                      return Center(
                        child: Text(
                          controller.error!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                        ),
                      );
                    }

                    if (controller.semesters.isEmpty) {
                      return const Center(child: Text("No semesters found."));
                    }

                    return SizedBox(
                      height: 180, // ارتفاع مناسب للكارتس
                      child: PageView.builder(
                        itemCount: controller.semesters.length,
                        controller: PageController(viewportFraction: 0.9),
                        itemBuilder: (context, index) {
                          final semester = controller.semesters[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            child: LearnNewSubjectCard(
                              title: semester.name,
                              onGetStarted: () {
                                Get.to(
                                  () => ModulesPage(
                                    semesterId: semester.id,
                                    semestername: semester.name,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 84,
          left: 20,
          child: GestureDetector(
            onTap: () => Get.to(() => const ChatPage()),
            child: Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF44D7E9), Color(0xFF7750E3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: SvgPicture.asset('images/ai.svg', color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ShimmerInfoCard extends StatelessWidget {
  const ShimmerInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 105,
        height: 75,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(width: 36, height: 36, color: Colors.white),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 40, height: 20, color: Colors.white),
                  const SizedBox(height: 4),
                  Container(width: 60, height: 12, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
