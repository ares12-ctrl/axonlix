import 'package:flutter/material.dart';

class InfoCard extends StatelessWidget {
  final String value;
  final String text;
  final IconData icon;
  final Color color;
  final Color color2;


  const InfoCard({
    super.key,
    required this.value,
    required this.text,
    required this.icon,
    required this.color,
    required this.color2,

  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 105, // ✅ عرض ثابت
      height: 75, // ✅ ارتفاع ثابت
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [
            color,
            color2,
          ],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 36, // حجم الأيقونة مناسب للارتفاع ده
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 2, // ✅ ينزل سطر جديد لو النص طويل
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.2,
                      fontWeight:FontWeight.bold ,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
