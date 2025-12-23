import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LearnNewSubjectCard extends StatelessWidget {
  final String title;
  final VoidCallback onGetStarted;

  const LearnNewSubjectCard({
    super.key,
    required this.title,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A3D91),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: onGetStarted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF46A9E0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            SvgPicture.asset(
              'images/semestericon.svg',
              height: 70,
              width: 70,
              color: const Color(0xFF46A9E0),
            ),
          ],
        ),
      ),
    );
  }
}