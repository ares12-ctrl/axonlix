import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TreeWidget extends StatelessWidget {
  final int treeCount;
  final VoidCallback onStartPressed;
  final Color treeColor;
  final Color textColor;
  final Color buttonColor;
  final Color buttonTextColor;

  const TreeWidget({
    super.key,
    required this.treeCount,
    required this.onStartPressed,
    this.treeColor = const Color(0xFF1E9E85),
    this.textColor = const Color(0xFF2E5AAC),
    this.buttonColor = const Color(0xFF7B8AF9),
    this.buttonTextColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Tree SVG image
          SvgPicture.asset(
            'images/tree.svg',
            height: 120,
            width: 120,
            color: treeColor,
          ),
          const SizedBox(width: 16),
          // Tree count and text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      treeCount.toString(),
                      style: TextStyle(
                        fontSize: 58,
                        fontWeight: FontWeight.bold,
                        color: treeColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Trees',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                Container(
  height: 48,
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      colors: [Color(0xFF7750E3), Color(0xFF44D7E9)],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ),
    borderRadius: BorderRadius.circular(12.0),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF5A85F7).withOpacity(0.25),
        spreadRadius: 1,
        blurRadius: 5,
        offset: const Offset(0, 2),
      ),
    ],
  ),
  alignment: Alignment.center, // ✅ يخلي الزر نفسه في النص
  child: ElevatedButton(
    onPressed: onStartPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      padding: EdgeInsets.zero, // ✅ يدي تحكم كامل لـ Center
    ),
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: const [
          Icon(
            Icons.alarm_rounded,
            color: Colors.white,
            size: 26,
          ),
          SizedBox(width: 8),
          Text(
            'Start Now !',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
        ],
      ),
    ),
  ),
)

              ],
            ),
          ),

          // Start button
        ],
      ),
    );
  }
}
