import 'package:axonelix/controllers/Navigationcontroller.dart';
import 'package:axonelix/view/mainpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HistoryQestionDrawer extends StatelessWidget {
  const HistoryQestionDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor:Color(0xFFF3F6FA) ,
      child: GetBuilder<NavigationHistoryController>(
        builder: (controller) {
          final history = controller.history;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                margin: const EdgeInsets.fromLTRB(16, 50, 16, 20), // Status bar margin
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4481EB), Color(0xFF04BEFE)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                 
                ),
                child: const Text(
                  'Question Bank',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: history.isEmpty
                    ? const Center(child: Text('No history yet'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: history.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          thickness: 1,
                          color: Colors.grey[200],
                          indent: 16,
                          endIndent: 16,
                        ),
                        itemBuilder: (context, index) {
                          final item = history[index];
                          return ListTile(
                            title: Center(
                              child: Text(
                                item['title'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF475569),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            onTap: () {
                              Get.back();
                              Get.off(item['page']);
                            },
                          );
                        },
                      ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () {
                  Get.back();
                  Get.offAll(() => const MainPage());
                },
                borderRadius: BorderRadius.circular(20),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.home, size: 40, color: Color(0xFF38BDF8)),
                    
                    Text(
                      'Home',
                      style: TextStyle(
                        color: Color(0xFF46A9E0),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height:18 ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          );
        },
      ),
    );
  }
}
