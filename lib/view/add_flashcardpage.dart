import 'package:axonelix/controllers/flashcard_controller.dart';
import 'package:axonelix/view/Widgets/timerwidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddFlashcardPage extends StatefulWidget {
  final int lessonId;

  const AddFlashcardPage({Key? key, required this.lessonId}) : super(key: key);

  @override
  _AddFlashcardPageState createState() => _AddFlashcardPageState();
}

class _AddFlashcardPageState extends State<AddFlashcardPage> {
  final FlashcardController controller = Get.put(FlashcardController());
  final TextEditingController frontCardController = TextEditingController();
  final TextEditingController backCardController = TextEditingController();
  int cardIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F6FA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Column(
          children: [
            TimerWidget(),
            const Text(
              'FLASHCARDS',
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
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: GetBuilder<FlashcardController>(
        init: controller,
        builder: (c) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildTextField(
                    frontCardController,
                    'Front Card',
                    'Put the content of the card here',
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    backCardController,
                    'Back Card',
                    'Put the content of the card here',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton(
                      onPressed: c.isLoading
                          ? null
                          : () async {
                              final question = frontCardController.text.trim();
                              final answer = backCardController.text.trim();
                              if (question.isEmpty || answer.isEmpty) {
                                _showCustomDialog(
                                  'Missing Fields',
                                  'Please fill in both the front and back of the card.',
                                );
                                return;
                              }
                              await controller.createFlashcard(
                                question,
                                answer,
                                widget.lessonId,
                              );
                              if (controller.error == null) {
                                _showCustomDialog(
                                  'Card Added',
                                  'Your flashcard has been successfully saved.',
                                  onConfirm: () {
                                    Get.back(); // Close dialog
                                    Get.back(); // Close page
                                  },
                                );
                              } else {
                                _showCustomDialog(
                                  'Error',
                                  controller.error!,
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF29C4B8),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 50,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: c.isLoading
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Add New Card',
                              style: TextStyle(fontSize: 18 ,fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    frontCardController.dispose();
    backCardController.dispose();
    super.dispose();
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint, {
    int maxLines = 3,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(20.0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: const BorderSide(color: Color(0xFF46A9E0)),
            ),
          ),
        ),
      ],
    );
  }

  void _showCustomDialog(String title, String content, {VoidCallback? onConfirm}) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(content, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: onConfirm ?? () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF29C4B8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}