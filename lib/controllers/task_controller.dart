import 'dart:convert';
import 'package:axonelix/models/task.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TaskController extends GetxController {
  var allTasks = <Task>[].obs;
  var isLoading = true.obs;        // Converted to Rx
  var error = RxnString();         // Converted to Rx nullable String
  var selectedDate = DateTime.now().obs;

  final String baseUrl = "https://axonelix-medicalhub.online";

  @override
  void onInit() {
    fetchTasks();
    super.onInit();
  }

  void changeSelectedDate(DateTime date) {
    selectedDate.value = date;
  }

  /// Returns tasks for the selectedDate (compare by year/month/day)
  List<Task> get tasks {
    final sel = selectedDate.value;
    return allTasks.where((task) {
      try {
        final due = DateTime.tryParse(task.dueDate);
        if (due == null) return false;
        final localDue = due.toLocal();
        return localDue.year == sel.year &&
            localDue.month == sel.month &&
            localDue.day == sel.day;
      } catch (e) {
        return false;
      }
    }).toList();
  }

  // Returns a map of tasks for the calendar events
  Map<DateTime, List<Task>> get events {
    final Map<DateTime, List<Task>> events = {};
    for (var task in allTasks) {
      try {
        final due = DateTime.tryParse(task.dueDate)?.toLocal();
        if (due != null) {
          final day = DateTime.utc(due.year, due.month, due.day);
          if (events[day] == null) {
            events[day] = [];
          }
          events[day]!.add(task);
        }
      } catch (e) {
        // Ignore parsing errors
      }
    }
    return events;
  }

  Future<void> fetchTasks() async {
    try {
      isLoading.value = true;
      error.value = null;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error.value = "Missing credentials!";
        isLoading.value = false;
        return;
      }

      final url = Uri.parse("$baseUrl/api/v1/edu/planner/tasks/");
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        allTasks.value = data.map((task) => Task.fromJson(task)).toList();
      } else {
        error.value = "Failed to fetch tasks: ${response.statusCode}";
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createTask(String title, String? notes, String dueDate) async {
    try {
      error.value = null;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error.value = "Missing credentials!";
        return false;
      }

      final url = Uri.parse("$baseUrl/api/v1/edu/planner/tasks/");
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': title,
          'notes': notes,
          'due_date': dueDate,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        // refresh tasks from server
        await fetchTasks();
        return true;
      } else {
        error.value = "Failed to create task: ${response.statusCode}";
        return false;
      }
    } catch (e) {
      error.value = e.toString();
      return false;
    }
  }

  Future<bool> markTaskAsDone(int taskId) async {
    try {
      error.value = null;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error.value = "Missing credentials!";
        return false;
      }

      final url =
          Uri.parse("$baseUrl/api/v1/edu/planner/tasks/$taskId/done/");
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode == 200) {
        final idx = allTasks.indexWhere((t) => t.id == taskId);
        if (idx != -1) {
          allTasks[idx].isDone = true;
          allTasks.refresh(); // notify observers
        }
        return true;
      } else {
        error.value = "Failed to mark task as done: ${response.statusCode}";
        return false;
      }
    } catch (e) {
      error.value = e.toString();
      return false;
    }
  }

  Future<bool> markTaskAsUndone(int taskId) async {
    try {
      error.value = null;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error.value = "Missing credentials!";
        return false;
      }

      final url =
          Uri.parse("$baseUrl/api/v1/edu/planner/tasks/$taskId/undone/");
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode == 200) {
        final idx = allTasks.indexWhere((t) => t.id == taskId);
        if (idx != -1) {
          allTasks[idx].isDone = false;
          allTasks.refresh();
        }
        return true;
      } else {
        error.value =
            "Failed to mark task as undone: ${response.statusCode}";
        return false;
      }
    } catch (e) {
      error.value = e.toString();
      return false;
    }
  }

  Future<bool> deleteTask(int taskId) async {
    try {
      error.value = null;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final deviceId = prefs.getString("device_id");

      if (token == null || deviceId == null) {
        error.value = "Missing credentials!";
        return false;
      }

      final url = Uri.parse("$baseUrl/api/v1/edu/planner/tasks/$taskId/");
      final response = await http.delete(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "X-Device-Id": deviceId,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        allTasks.removeWhere((t) => t.id == taskId);
        return true;
      } else {
        error.value = "Failed to delete task: ${response.statusCode}";
        return false;
      }
    } catch (e) {
      error.value = e.toString();
      return false;
    }
  }
}
