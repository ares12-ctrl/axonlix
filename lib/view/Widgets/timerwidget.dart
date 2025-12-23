import 'package:axonelix/controllers/Timercontroller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TimerWidget extends StatelessWidget {
  final SessionTimerController timerController = Get.find<SessionTimerController>();

  TimerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return InkWell(
        onTap: () {
          if (timerController.isRunning.value) {
            showDialog(
              context: context,
              builder: (_) {
                final paused = timerController.isPaused.value;
                return AlertDialog(
                  backgroundColor: Colors.white,
                  title: Text(
                    paused ? 'Session Paused' : 'Session Running',
                    style: const TextStyle(color: Color(0xFF0A3D91), fontWeight: FontWeight.bold),
                  ),
                  content: Text(
                    paused
                        ? 'Do you want to resume the session?'
                        : 'Do you want to pause the session?',
                    style: const TextStyle(color: Colors.black87),
                  ),
                  actions: [
                    if (!paused)
                      TextButton(
                        onPressed: () {
                          timerController.pauseSession();
                          Navigator.pop(context);
                        },
                        child: const Text('Pause', style: TextStyle(color: Color(0xFF29C4B8))),
                      ),
                    if (paused)
                      TextButton(
                        onPressed: () {
                          timerController.resumeSession();
                          Navigator.pop(context);
                        },
                        child: const Text('Resume', style: TextStyle(color: Color(0xFF29C4B8))),
                      ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // تأكيد الإلغاء
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: Colors.white,
                            title: const Text('Cancel Session', style: TextStyle(color: Color(0xFF0A3D91), fontWeight: FontWeight.bold)),
                            content: const Text('Are you sure you want to cancel the current session?', style: TextStyle(color: Colors.black87)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Keep Running', style: TextStyle(color: Colors.grey)),
                              ),
                              TextButton(
                                onPressed: () {
                                  timerController.cancelSession();
                                  Navigator.pop(context);
                                },
                                child: const Text('Cancel Session', style: TextStyle(color: Color(0xFF29C4B8))),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text('Cancel', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                );
              },
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: const LinearGradient(
              colors: [Color(0xFF4DD0E1), Color(0xFF7E57C2)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.alarm, color: Colors.white, size: 18),
              const SizedBox(width: 5),
              Text(
                timerController.remainingTime.value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
