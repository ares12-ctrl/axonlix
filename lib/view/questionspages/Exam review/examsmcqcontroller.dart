import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/mcqmodel.dart';

class ExamsMcqexamreviewController extends GetxController {
  final String baseUrl = "https://axonelix-medicalhub.online";
  var isLoading = true.obs;
  var questions = <McqQuestion>[].obs;
  var total = 0.obs;
  var currentOffset = 0.obs;
  var limit = 20.obs; // Default limit
  var initialOffset = 0.obs;
  var error = RxnString();
  var allAnswersRevealed = false.obs;

  var selectedOptionIds = <int, int>{}.obs; // questionId -> selectedOptionId

  void setLimit(int newLimit) {
    limit.value = newLimit;
  }

  void setInitialOffset(int newOffset) {
    initialOffset.value = newOffset;
  }

  void selectOption(int questionId, int optionId) {
    selectedOptionIds[questionId] = optionId;
  }

  Future<void> recordAttempt(int questionId, int optionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      final deviceId = prefs.getString('device_id');

      if (token == null) return; // No token, can't record

      final url = Uri.parse('$baseUrl/api/v1/edu/questions/$questionId/attempt/');

      await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'X-Device-Id': deviceId ?? '',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'option_id': optionId}),
      );
      // We don't do anything with the response, just fire and forget
    } catch (e) {
      // Log error silently if needed, but don't block the user
      print("Failed to record attempt: $e");
    }
  }

  Future<void> revealAnswer(int questionId) async {
    final questionIndex = questions.indexWhere((q) => q.id == questionId);
    if (questionIndex == -1 || questions[questionIndex].correctOptionId != null) {
      return; // Question not found or answer already revealed
    }

    // Record the attempt before revealing the answer
    if (selectedOptionIds.containsKey(questionId)) {
      await recordAttempt(questionId, selectedOptionIds[questionId]!);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      final deviceId = prefs.getString('device_id');

      if (token == null) {
        error.value = 'Authentication token not found.';
        return;
      }

      final url = Uri.parse('$baseUrl/api/v1/edu/questions/$questionId/reveal');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'X-Device-Id': deviceId ?? '',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final updatedQuestion = questions[questionIndex].copyWith(
          correctOptionId: data['correct_option_id'],
          explanation: data['explanation'],
        );
        questions[questionIndex] = updatedQuestion;
      } else {
        error.value = 'Failed to reveal answer: ${response.statusCode}';
      }
    } catch (e) {
      error.value = 'An error occurred while revealing the answer: $e';
    }
  }

  Future<void> fetchQuestions(
    int? lessonId, {
    bool loadMore = false,
    int? subjectId,
    int? moduleId,
    int? chapterId,
    String? questionType, // mcq | written
    String? partType,     // theoretical | practical
    String? sourceType,   // qbank | exam_review | old_exam
    int? tbl,             // 0 | 1
    int? flipped,         // 0 | 1
    String? examKind,     // final | midterm
    String? examYear,     // e.g. 2024
    int? limitOverride,   // override default limit
    int? offsetOverride,  // override current offset
  }) async {
    if (!loadMore) {
      isLoading.value = true;
      currentOffset.value = initialOffset.value;
      questions.clear();
      error.value = null;
      selectedOptionIds.clear();
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      final deviceId = prefs.getString('device_id');

      if (token == null) {
        error.value = 'Authentication token not found.';
        isLoading.value = false;
        return;
      }

      // Build query parameters dynamically based on provided values
      final params = <String, String>{
        'limit': (limitOverride ?? limit.value).toString(),
        'offset': (offsetOverride ?? currentOffset.value).toString(),
        'question_type': (questionType ?? 'mcq'),
        'full': '1',
      };
      if (lessonId != null) params['lesson_id'] = lessonId.toString();
      if (subjectId != null) params['subject_id'] = subjectId.toString();
      if (moduleId != null) params['module_id'] = moduleId.toString();
      if (chapterId != null) params['chapter_id'] = chapterId.toString();
      if (partType != null) params['part_type'] = partType;
      if (sourceType != null) params['source_type'] = sourceType;
      if (tbl != null) params['tbl'] = tbl.toString();
      if (flipped != null) params['flipped'] = flipped.toString();
      if (examKind != null) params['exam_kind'] = examKind;
      if (examYear != null) params['exam_year'] = examYear;

      final url = Uri.parse('$baseUrl/api/v1/edu/questions').replace(queryParameters: params);

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'X-Device-Id': deviceId ?? '',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final items = data['items'] as List;
        total.value = data['total'];

        if (loadMore) {
          questions.addAll(items.map((item) => McqQuestion.fromJson(item)).toList());
        } else {
          questions.value = items.map((item) => McqQuestion.fromJson(item)).toList();
        }

        currentOffset.value = questions.length + initialOffset.value;
      } else {
        error.value = 'Failed to fetch questions: ${response.statusCode}';
      }
    } catch (e) {
      error.value = 'An error occurred: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void loadMore(
    int? lessonId, {
    int? subjectId,
    int? moduleId,
    int? chapterId,
    String? questionType,
    String? partType,
    String? sourceType,
    int? tbl,
    int? flipped,
    String? examKind,
    String? examYear,
    int? limitOverride,
    int? offsetOverride,
  }) {
    if (isLoading.value) return; // منع التحميل أثناء انشغال الطلب الحالي
    if (questions.length < total.value) {
      fetchQuestions(
        lessonId,
        loadMore: true,
        subjectId: subjectId,
        moduleId: moduleId,
        chapterId: chapterId,
        questionType: questionType,
        partType: partType,
        sourceType: sourceType,
        tbl: tbl,
        flipped: flipped,
        examKind: examKind,
        examYear: examYear,
        limitOverride: limitOverride,
        offsetOverride: offsetOverride,
      );
    }
  }

  void resetAndFetch(
    int? lessonId, {
    int? subjectId,
    int? moduleId,
    int? chapterId,
    String? questionType,
    String? partType,
    String? sourceType,
    int? tbl,
    int? flipped,
    String? examKind,
    String? examYear,
    int? limitOverride,
    int? offsetOverride,
  }) {
    fetchQuestions(
      lessonId,
      loadMore: false,
      subjectId: subjectId,
      moduleId: moduleId,
      chapterId: chapterId,
      questionType: questionType,
      partType: partType,
      sourceType: sourceType,
      tbl: tbl,
      flipped: flipped,
      examKind: examKind,
      examYear: examYear,
      limitOverride: limitOverride,
      offsetOverride: offsetOverride,
    );
  }

  int get correctCount {
    return questions.where((q) =>
        q.correctOptionId != null &&
        selectedOptionIds[q.id] == q.correctOptionId).length;
  }

  Future<void> revealAllAnswers() async {
    allAnswersRevealed.value = true;
    for (final q in questions) {
      if (q.correctOptionId == null) {
        await revealAnswer(q.id);
      }
    }
  }
}