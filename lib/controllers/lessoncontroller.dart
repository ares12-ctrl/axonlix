import 'dart:convert';
import 'package:axonelix/models/lesson.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LessonProgressItem {
  final int id;
  final Lesson lesson;
  final DateTime completedAt;
  final ChapterInfo chapter;

  LessonProgressItem({
    required this.id,
    required this.lesson,
    required this.completedAt,
    required this.chapter,
  });
}

class LessonController extends GetxController {
  bool isLoading = false;
  String? error;
  List<Lesson> lessons = [];
  List<Lesson> filteredLessons = [];
  String searchQuery = "";
  List<int> favoriteLessonIds = [];
  List<Lesson> favoriteLessons = [];
  List<Lesson> filteredFavoriteLessons = [];
  int favoritesTotal = 0;

  // عناصر تاريخ الدروس الـ done
  List<LessonProgressItem> completedLessons = [];
  List<LessonProgressItem> filteredCompletedLessons = [];
  int completedTotal = 0;

  Future<void> fetchLessons({
    required int subjectId,
    required int chapterId,
    required String partType,
  }) async {
    try {
      isLoading = true;
      error = null;
      update();

      await fetchFavoriteLessonIds();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error = "Missing credentials!";
        isLoading = false;
        update();
        return;
      }

      const baseUrl = "https://medical-ai-4vdk.onrender.com";
      final url = Uri.parse(
          "$baseUrl/api/v1/edu/lessons?subject_id=$subjectId&chapter_id=$chapterId&part_type=$partType");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        lessons = data.map((json) {
          final lesson = Lesson.fromJson(json);
          lesson.isFavorite = favoriteLessonIds.contains(lesson.id);
          return lesson;
        }).toList();
        filteredLessons = lessons;
      } else {
        error = "Failed to fetch lessons: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  void applyFilter(String query) {
    final q = query.trim();
    searchQuery = q;
    if (q.isEmpty) {
      filteredLessons = lessons;
    } else {
      final lower = q.toLowerCase();
      filteredLessons = lessons
          .where((l) => l.title.toLowerCase().contains(lower))
          .toList();
    }
    update();
  }

  Future<void> fetchFavoriteLessonIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        return;
      }

      const baseUrl = "https://medical-ai-4vdk.onrender.com";
      final url = Uri.parse("$baseUrl/api/v1/edu/favorites/lessons/ids");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        favoriteLessonIds = List<int>.from(data['ids']);
      } else {
        print("Failed to fetch favorite lesson IDs: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching favorite lesson IDs: $e");
    }
  }

  Future<void> fetchFavoriteLessons({int limit = 50, int offset = 0}) async {
    try {
      isLoading = true;
      error = null;
      update();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error = "Missing credentials!";
        isLoading = false;
        update();
        return;
      }

      const baseUrl = "https://medical-ai-4vdk.onrender.com";
      final url = Uri.parse("$baseUrl/api/v1/edu/favorites/lessons/?limit=$limit&offset=$offset");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        favoritesTotal = data["total"] ?? 0;

        final List items = (data["items"] as List?) ?? [];
        favoriteLessons = items.map((item) {
          final lessonJson = item["lesson"] as Map<String, dynamic>;
          final lesson = Lesson.fromJson(lessonJson);
          lesson.isFavorite = true;
          return lesson;
        }).toList();

        // اختياري: تحدّيث قائمة الـ IDs لتبقى متزامنة
        favoriteLessonIds = favoriteLessons.map((l) => l.id).toList();
        filteredFavoriteLessons = favoriteLessons;
      } else {
        error = "Failed to fetch favorite lessons: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> addLessonToFavorites(int lessonId) async {
    final lesson = lessons.firstWhere((l) => l.id == lessonId);
    lesson.isFavorite = true;
    update();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        lesson.isFavorite = false;
        update();
        return;
      }

      const baseUrl = "https://medical-ai-4vdk.onrender.com";
      final url = Uri.parse("$baseUrl/api/v1/edu/favorites/lessons/add/");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'lesson': lessonId}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        lesson.isFavorite = false;
        update();
        print("Failed to add lesson to favorites: ${response.statusCode}");
      }
    } catch (e) {
      lesson.isFavorite = false;
      update();
      print("Error adding lesson to favorites: $e");
    }
  }

  Future<void> removeLessonFromFavorites(int lessonId) async {
    final lesson = lessons.firstWhere((l) => l.id == lessonId);
    lesson.isFavorite = false;
    update();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        lesson.isFavorite = true; // Revert on error
        update();
        return;
      }

      const baseUrl = "https://medical-ai-4vdk.onrender.com";
      final url = Uri.parse("$baseUrl/api/v1/edu/favorites/lessons/remove/?lesson=$lessonId");

      final response = await http.delete(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode != 200) {
        final responseBody = jsonDecode(response.body);
        if (responseBody['deleted'] != true) {
          lesson.isFavorite = true; // Revert if not deleted
          update();
          print("Failed to remove lesson from favorites: ${response.statusCode}");
        }
      }
    } catch (e) {
      lesson.isFavorite = true; // Revert on error
      update();
      print("Error removing lesson from favorites: $e");
    }
  }

  // الدالة المطلوبة: جلب تاريخ الدروس الـ done
  Future<void> fetchCompletedLessons({int limit = 50, int offset = 0}) async {
    try {
      isLoading = true;
      error = null;
      update();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error = "Missing credentials!";
        isLoading = false;
        update();
        return;
      }

      const baseUrl = "https://medical-ai-4vdk.onrender.com";
      final url = Uri.parse("$baseUrl/api/v1/edu/lessons/progress/?limit=$limit&offset=$offset");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        completedTotal = data["total"] ?? 0;

        final List items = (data["items"] as List?) ?? [];
        completedLessons = items.map((item) {
          final int id = item["id"] as int;
          final lessonJson = item["lesson"] as Map<String, dynamic>;
          final lesson = Lesson.fromJson(lessonJson);

          final completedAtStr = item["completed_at"] as String?;
          final completedAt = completedAtStr != null
              ? DateTime.parse(completedAtStr)
              : DateTime.now();

          return LessonProgressItem(
            id: id,
            lesson: lesson,
            completedAt: completedAt,
            chapter: lesson.chapter,
          );
        }).toList();
        filteredCompletedLessons = completedLessons;
      } else {
        error = "Failed to fetch completed lessons: ${response.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  void applyFavoritesFilter(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      filteredFavoriteLessons = favoriteLessons;
    } else {
      filteredFavoriteLessons = favoriteLessons
          .where((l) => l.title.toLowerCase().contains(q) ||
              l.chapter.title.toLowerCase().contains(q))
          .toList();
    }
    update();
  }

  void applyHistoryFilter(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      filteredCompletedLessons = completedLessons;
    } else {
      filteredCompletedLessons = completedLessons
          .where((item) => item.lesson.title.toLowerCase().contains(q) ||
              item.chapter.title.toLowerCase().contains(q))
          .toList();
    }
    update();
  }

  // يعثر على الدرس سواء في قائمة الدروس أو المفضلة
  Lesson? _findLessonById(int lessonId) {
    for (final l in lessons) {
      if (l.id == lessonId) return l;
    }
    for (final l in favoriteLessons) {
      if (l.id == lessonId) return l;
    }
    return null;
  }

  Future<void> removeFavoriteByLessonId(int lessonId) async {
    final lesson = _findLessonById(lessonId);
    if (lesson != null) {
      lesson.isFavorite = false; // تحديث متفائل
    }
    update();
  
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");
  
      if (token == null || deviceId == null) {
        if (lesson != null) lesson.isFavorite = true;
        update();
        return;
      }
  
      const baseUrl = "https://axonelix-medicalhub.online";
      final url = Uri.parse("$baseUrl/api/v1/edu/favorites/lessons/remove/?lesson=$lessonId");
  
      final res = await http.delete(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
          "Content-Type": "application/json",
        },
        body: jsonEncode({"lesson": lessonId}), // نرسل id الدرس نفسه
      );
  
      if (res.statusCode == 200 || res.statusCode == 204) {
        // تأكيد النجاح (لو رجّع JSON فيه deleted=true أو 204 بدون جسم)
        try {
          final js = jsonDecode(res.body);
          final ok = js["deleted"] == true || js["success"] == true;
          if (!ok && res.statusCode != 204) {
            throw Exception("Server did not confirm deletion");
          }
        } catch (_) {
          // 204 بدون جسم
        }
  
        favoriteLessonIds.remove(lessonId);
        favoriteLessons.removeWhere((l) => l.id == lessonId);
        if (favoritesTotal > 0) favoritesTotal -= 1;
        update();
      } else {
        if (lesson != null) lesson.isFavorite = true;
        update();
        print("Failed to remove lesson from favorites: ${res.statusCode}");
      }
    } catch (e) {
      if (lesson != null) lesson.isFavorite = true;
      update();
      print("removeFavoriteByLessonId error: $e");
    }
  }
}
