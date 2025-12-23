import 'dart:async';
import 'package:axonelix/controllers/aicontroller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:axonelix/Services/db.dart';
import 'package:flutter/services.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class ChatPage extends StatefulWidget {
  final String? initialText;
  const ChatPage({super.key, this.initialText});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // Use existing controller (will create if not exists)
  final ChatController controller = Get.put(ChatController());

  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final RxBool _canSend = false.obs;

  // snapshot count to avoid animating old messages loaded from DB
  int _initialMessageCount = -1;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      _inputCtrl.text = widget.initialText!;
    }

    _inputCtrl.addListener(() {
      _canSend.value = _inputCtrl.text.trim().isNotEmpty;
    });

    // React to messages changes: capture initial count once, auto scroll
    ever(controller.messages, (_) {
      if (_initialMessageCount == -1) {
        _initialMessageCount = controller.messages.length;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNewest());
    });

    if (controller.messages.isNotEmpty) {
      _initialMessageCount = controller.messages.length;
    }
  }

  void _scrollToNewest() {
    if (!_scrollCtrl.hasClients) return;
    try {
      // keep original behaviour (reverse: true uses offset 0 for newest)
      _scrollCtrl.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (_) {}
  }

  void _showClearConfirmationDialog() {
    Get.defaultDialog(
      title: "Clear History",
      backgroundColor: Colors.white,
      titleStyle: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
      middleText: "Are you sure you want to delete all messages? This action cannot be undone.",
      middleTextStyle: const TextStyle(color: Colors.black),
      confirm: ElevatedButton(
        onPressed: () async {
          await MessagesDB.instance.clearAllMessages();
          controller.loadLocalMessages(); // Reload messages to update UI
          Get.back(); // Close dialog
        },
        child: const Text("Delete"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: const Text(
          "Cancel",
          style: TextStyle(color: Colors.grey),
        ),
      ),
      radius: 15,
    );
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();
    _canSend.value = false;

    await controller.sendMessage(text);
    _scrollToNewest();
  }

  Widget _blueCircleSvg({double size = 40}) {
    // reusable blue gradient circular background with the student-hat svg inside
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.18),
        child: SvgPicture.asset(
          'images/ai.svg',
          color: Colors.white,
          fit: BoxFit.contain,
          // don't force color; use original SVG colors (or override here if desired)
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // color palette (app identity)
    const bg = Color(0xFF0E141B);
    const card = Color(0xFF1C1F26);
    const accent = Color(0xFF0099FF);
    const white70 = Color(0xB3FFFFFF);

    return Scaffold(
      backgroundColor: bg,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0B1116), Color(0xFF0E141B)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Use the blue gradient circle + student-hat svg
                  _blueCircleSvg(size: 40),

                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Axonelix AI',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ready to help you study smarter',
                          style: TextStyle(color: white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _showClearConfirmationDialog();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.delete_outline, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // messages area
            Expanded(
              child: Obx(() {
                final msgs = controller.messages;
                if (msgs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // big svg logo (student-hat) inside blue circle
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: _blueCircleSvg(size: 120),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'I\'m here to help — ask anything about your study topics',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Use the chat to get explanations, summaries, or exam-style questions.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollCtrl,
                  reverse: true, // newest first
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  itemCount: msgs.length,
                  itemBuilder: (context, idx) {
                    // map index because reversed
                    final msg = msgs[msgs.length - 1 - idx];
                    final role = (msg['role'] ?? 'user').toString();
                    final parts = (msg['parts'] as List?) ?? [];
                    final text = (parts.isNotEmpty ? (parts.first['text'] ?? '') : '').toString();
                    final createdAt = msg['createdAt'];
                    String timeStr = '';
                    try {
                      if (createdAt != null) {
                        final dt = DateTime.fromMillisecondsSinceEpoch(
                            createdAt is int ? createdAt : int.parse(createdAt.toString()));
                        timeStr = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                      }
                    } catch (_) {}

                    final isUser = role == 'user';

                    // determine if existed at initial snapshot
                    final chronologicalIndex = msgs.length - 1 - idx;
                    final existedAtInit = _initialMessageCount == -1 || chronologicalIndex < _initialMessageCount;

                    // decide if we should show typewriter animation
                    final isModel = role == 'model';
                    final hasIsAnimatedKey = msg.containsKey('isAnimated');
                    final shouldTypewriter = isModel && (hasIsAnimatedKey && msg['isAnimated'] == false) && !existedAtInit;

                    // animation wrapper (fade + small slide)
                    return TweenAnimationBuilder<double>(
                      key: ValueKey(msg['id'] ?? '$idx-${msg.hashCode}'),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, child) {
                        return Opacity(
                          opacity: v,
                          child: Transform.translate(
                            offset: Offset(0, (1 - v) * 10),
                            child: child,
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (!isUser) ...[
                              // assistant avatar: small blue circle + svg
                              _blueCircleSvg(size: 36),
                              const SizedBox(width: 10),
                            ],

                            // bubble
                            Flexible(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isUser ? null : Colors.white, // model -> light bubble
                                  gradient: isUser
                                      ? const LinearGradient(
                                          colors: [accent, Color(0xFF00B4FF)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : null,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(18),
                                    topRight: const Radius.circular(18),
                                    bottomLeft: Radius.circular(isUser ? 18 : 6),
                                    bottomRight: Radius.circular(isUser ? 6 : 18),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                  border: isUser ? null : Border.all(color: Colors.white12, width: 1),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // typewriter or plain text
                                    if (shouldTypewriter)
                                      AnimatedTextKit(
                                        isRepeatingAnimation: false,
                                        animatedTexts: [
                                          TypewriterAnimatedText(
                                            text,
                                            speed: const Duration(milliseconds: 22),
                                            textStyle: TextStyle(
                                              color: isUser ? Colors.white : const Color(0xFF0F1720),
                                              fontSize: 15.0,
                                              height: 1.35,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                        onFinished: () {
                                          try {
                                            msg['isAnimated'] = true;
                                          } catch (_) {}
                                          controller.messages.refresh();
                                        },
                                      )
                                    else
                                      Text(
                                        text,
                                        style: TextStyle(
                                          color: isUser ? Colors.white : const Color(0xFF0F1720),
                                          fontSize: 15.0,
                                          height: 1.35,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),

                                    if (timeStr.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          timeStr,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isUser ? Colors.white70 : accent,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),

                            if (isUser) ...[
                              const SizedBox(width: 10),
                              // user avatar (simple circle)
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: accent.withOpacity(0.18),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Color(0xFFE6F3FF),
                                  child: Icon(Icons.person, color: accent, size: 20),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            // typing indicator (assistant typing)
            Obx(() {
              if (!controller.isLoading.value) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    // small blue circle svg used instead of image
                    SizedBox(width: 36, height: 36, child: _blueCircleSvg(size: 36)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white12),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 3)),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Assistant is typing', style: TextStyle(color: const Color(0xFF51606B), fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          const AnimatedTypingDots(),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

            // input area
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: bg,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, -6))],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white.withOpacity(0.03)),
                      ),
                      child: TextField(
                        controller: _inputCtrl,
                        textInputAction: TextInputAction.send,
                        minLines: 1,
                        maxLines: 5,
                        onSubmitted: (_) => _handleSend(),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Write your question...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.45)),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Obx(() {
                    final disabled = !_canSend.value || controller.isLoading.value;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: disabled
                            ? null
                            : const LinearGradient(colors: [Color(0xFF00A3FF), Color(0xFF0099FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        color: disabled ? Colors.grey.shade800 : null,
                        boxShadow: disabled
                            ? []
                            : [BoxShadow(color: accent.withOpacity(0.28), blurRadius: 12, offset: const Offset(0, 6))],
                      ),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.transparent,
                        child: controller.isLoading.value
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : IconButton(
                                onPressed: disabled ? null : _handleSend,
                                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                                tooltip: 'Send',
                              ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated typing dots (dark-theme friendly)
class AnimatedTypingDots extends StatefulWidget {
  const AnimatedTypingDots({super.key});

  @override
  State<AnimatedTypingDots> createState() => _AnimatedTypingDotsState();
}

class _AnimatedTypingDotsState extends State<AnimatedTypingDots> {
  late Timer _timer;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (t) {
      setState(() {
        _count = (_count + 1) % 4; // 0..3
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dots = List.generate(_count, (i) => '•').join(' ');
    return SizedBox(
      width: 30,
      child: Text(
        dots,
        textAlign: TextAlign.left,
        style: TextStyle(fontSize: 18, color: Colors.grey.shade700, fontWeight: FontWeight.bold, height: 1.0),
      ),
    );
  }
}

/// TypewriterText widget for model replies
class TypewriterText extends StatefulWidget {
  final String text;
  final Duration speed;
  final TextStyle? textStyle;
  final VoidCallback? onCompleted;

  const TypewriterText({
    super.key,
    required this.text,
    this.speed = const Duration(milliseconds: 40),
    this.textStyle,
    this.onCompleted,
  });

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  String _displayed = '';
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    if (widget.text.isEmpty) {
      widget.onCompleted?.call();
      return;
    }
    _timer = Timer.periodic(widget.speed, (t) {
      if (!mounted) return;
      if (_index < widget.text.length) {
        setState(() {
          _displayed += widget.text[_index];
          _index++;
        });
      } else {
        _timer?.cancel();
        widget.onCompleted?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _displayed,
      style: widget.textStyle ?? const TextStyle(fontSize: 15.5, color: Colors.black87),
    );
  }
}
