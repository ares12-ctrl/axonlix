import 'package:axonelix/controllers/task_controller.dart';
import 'package:axonelix/models/task.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class TaskPage extends StatefulWidget {
  @override
  _TaskPageState createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final TaskController taskController = Get.put(TaskController());

  // controllers for add-dialog (kept here so we can dispose)
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Palette from the image
  final Color bg = const Color(0xFFF3F6FA); // The background is white in the image
  final Color primaryBlue = const Color(
    0xFF007AFF,
  ); // A blue that matches the image
  final Color accentRed = const Color(0xFFFF3B30); // The red for selected items
  final Color darkText = const Color(0xFF333333); // A dark grey for text
  final Color lightText = Colors.grey.shade600;
  final Color iconColor = const Color(0xFF8E8E93);

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  

  Widget _buildCalendar() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12.0),
      child: TableCalendar(
        firstDay: DateTime.utc(2010, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: taskController.selectedDate.value,
        selectedDayPredicate: (day) =>
            isSameDay(taskController.selectedDate.value, day),
        onDaySelected: (selectedDay, focusedDay) {
          taskController.changeSelectedDate(selectedDay);
        },
        headerStyle: HeaderStyle(
          titleCentered: false,
          formatButtonVisible: false,
          leftChevronVisible: true,
          rightChevronVisible: true,
          leftChevronIcon: Icon(Icons.chevron_left, color: darkText),
          rightChevronIcon: Icon(Icons.chevron_right, color: darkText),
          titleTextStyle: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
          headerPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          titleTextFormatter: (date, locale) =>
              DateFormat.yMMMM(locale).format(date),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: TextStyle(color: lightText, fontSize: 12),
          weekendStyle: TextStyle(color: lightText, fontSize: 12),
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: TextStyle(color: darkText),
          defaultTextStyle: TextStyle(color: darkText),
          todayDecoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: primaryBlue, width: 1.5),
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(8),
          ),
          selectedDecoration: BoxDecoration(
            color: accentRed,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        calendarBuilders: CalendarBuilders(
          selectedBuilder: (context, day, focusedDay) {
            return Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: accentRed,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.day}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat.E('en').format(day).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            );
          },
          todayBuilder: (context, day, focusedDay) {
            return Container(
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryBlue.withOpacity(0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: primaryBlue.withOpacity(0.9),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: primaryBlue.darken(0.1),
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
          markerBuilder: (context, date, events) {
            final dateKey = DateFormat('yyyy-MM-dd').format(date);
            final dayEvents = taskController.allTasks.where((task) {
              return task.dueDate == dateKey;
            }).toList();

            if (dayEvents.isEmpty) return const SizedBox.shrink();

            List<Widget> dots = [];
            for (int i = 0; i < dayEvents.length && i < 3; i++) {
              final t = dayEvents[i];
              final color = t.isDone ? primaryBlue : accentRed;
              dots.add(
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }

            return Positioned(
              bottom: 6,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: dots,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    // display date in human readable form
    final parsed = DateTime.tryParse(task.dueDate);
    final displayDate = parsed == null
        ? task.dueDate
        : DateFormat('MMMM d, yyyy').format(parsed);

    final Color dotColor = task.isDone ? primaryBlue : accentRed;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // colored status dot
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),

          // title & date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                    decoration: task.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayDate,
                  style: TextStyle(fontSize: 13, color: lightText),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // "Done" / "Undo" button
          TextButton(
            onPressed: () {
              if (task.isDone) {
                taskController.markTaskAsUndone(task.id);
              } else {
                taskController.markTaskAsDone(task.id);
              }
            },
            style: TextButton.styleFrom(
              backgroundColor: task.isDone ? Colors.grey.shade400 : accentRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(
              task.isDone ? "Undo" : "Done",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // arrow button (dark)
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF333333),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_forward,
                size: 20,
                color: Colors.white,
              ),
              onPressed: () {
                _showTaskDetails(context, task);
              },
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(),
            ),
          ),

          const SizedBox(width: 6),

          // delete icon
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _confirmDelete(context, task),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            Text(
              "TRACKING",
              style: TextStyle(
                color: darkText,
                fontWeight: FontWeight.w900,
                fontSize: 24,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Check Your Progress",
              style: TextStyle(color: lightText, fontSize: 14),
            ),
           const SizedBox(height:6),

          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              taskController.fetchTasks();
            },
            icon: Icon(Icons.refresh, color: iconColor),
          ),
          Container(
            margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF333333),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              onPressed: () => _showAddTaskDialog(context),
              icon: const Icon(Icons.add, color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        // loading / error handling
        if (taskController.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(primaryBlue),
            ),
          );
        }
        if (taskController.error.value != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Something went wrong",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    taskController.error.value!,
                    style: TextStyle(color: Colors.red.shade600, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      taskController.fetchTasks();
                    },
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label: const Text(
                      "Try Again",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final tasksForSelected = taskController.tasks;

        // إزالة الهيدر من أعلى الـ body والاكتفاء بالـ AppBar
        return RefreshIndicator(
          onRefresh: () async {
            await taskController.fetchTasks();
          },
          color: primaryBlue,
          backgroundColor: Colors.white,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 6),
                _buildCalendar(),
                const SizedBox(height: 12),
                if (tasksForSelected.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        "No tasks for the selected date",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                  )
                else
                  ...tasksForSelected.map((t) => _buildTaskCard(t)).toList(),
              ],
            ),
          ),
        );
      }),
    );
  }

  // Confirm delete dialog
  void _confirmDelete(BuildContext context, Task task) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: accentRed.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.delete_outline, color: accentRed, size: 30),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  "Delete Task",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 8),

                // Content
                Text(
                  "Are you sure you want to delete \"${task.title}\"?",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: lightText),
                ),
                const SizedBox(height: 24),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        child: TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.grey.shade100,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              color: darkText,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 48,
                        child: TextButton(
                          onPressed: () async {
                            Navigator.of(ctx).pop();
                            await taskController.deleteTask(task.id);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: accentRed,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Delete",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Add dialog: server expects date only ("yyyy-MM-dd")
  void _showAddTaskDialog(BuildContext context) {
    _titleController.text = "";
    _notesController.text = "";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final selDate = taskController.selectedDate.value;
        final selDateStr = DateFormat('yyyy-MM-dd').format(selDate);

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 50,
          ),
          child: Container(
            width: double.maxFinite,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: primaryBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.add_task, color: primaryBlue, size: 26),
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    "Add New Task",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: "Task Title",
                        hintStyle: TextStyle(color: lightText),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(14),
                      ),
                      style: TextStyle(color: darkText),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Notes Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: _notesController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: "Notes (Optional)",
                        hintStyle: TextStyle(color: lightText),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(14),
                      ),
                      style: TextStyle(color: darkText),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Date Selection
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: primaryBlue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: primaryBlue.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: primaryBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Due Date: $selDateStr",
                            style: TextStyle(
                              color: darkText,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selDate,
                              firstDate: DateTime(2010),
                              lastDate: DateTime(2030),
                              builder: (BuildContext context, Widget? child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: ColorScheme.light(
                                      primary:
                                          primaryBlue, // اللون الأزرق للتاريخ المحدد
                                      onPrimary: Colors
                                          .white, // لون النص على الخلفية الزرقاء
                                      surface:
                                          Colors.white, // خلفية التقويم بيضاء
                                      onSurface: darkText, // لون النص العادي
                                    ),
                                    dialogBackgroundColor:
                                        Colors.white, // خلفية الـ dialog بيضاء
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              taskController.changeSelectedDate(picked);
                              setState(() {});
                            }
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: const Text(
                            "Change",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.grey.shade100,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                color: darkText,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 44,
                          child: TextButton(
                            onPressed: () async {
                              final title = _titleController.text.trim();
                              final notes = _notesController.text.trim();
                              if (title.isEmpty) {
                                return;
                              }

                              final selected =
                                  taskController.selectedDate.value;
                              final dueString = DateFormat(
                                'yyyy-MM-dd',
                              ).format(selected);

                              final ok = await taskController.createTask(
                                title,
                                notes,
                                dueString,
                              );
                              if (ok) {
                                Navigator.of(context).pop();
                              }
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: primaryBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Add Task",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Show task details dialog
  void _showTaskDetails(BuildContext context, Task task) {
    final parsed = DateTime.tryParse(task.dueDate);
    final displayDate = parsed == null
        ? task.dueDate
        : DateFormat('MMMM d, yyyy').format(parsed);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 60,
          ),
          child: Container(
            width: double.maxFinite,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with icon and status
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: task.isDone
                              ? primaryBlue.withOpacity(0.1)
                              : accentRed.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          task.isDone ? Icons.check_circle : Icons.pending,
                          color: task.isDone ? primaryBlue : accentRed,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Task Details",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: darkText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: task.isDone ? primaryBlue : accentRed,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                task.isDone ? "Completed" : "Pending",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Task Title
                  Text(
                    "Title",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: lightText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        color: darkText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Due Date
                  Text(
                    "Due Date",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: lightText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: primaryBlue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: primaryBlue.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: primaryBlue,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          displayDate,
                          style: TextStyle(
                            fontSize: 16,
                            color: darkText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notes
                  Text(
                    "Notes",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: lightText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      task.notes?.isNotEmpty == true
                          ? task.notes!
                          : "No notes available",
                      style: TextStyle(
                        fontSize: 15,
                        color: task.notes?.isNotEmpty == true
                            ? darkText
                            : lightText,
                        fontStyle: task.notes?.isNotEmpty == true
                            ? FontStyle.normal
                            : FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Close Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        backgroundColor: primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Close",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Extension to slightly darken a color (used for today's text contrast)
extension ColorUtils on Color {
  Color darken([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final h = (this.red * (1 - amount)).round();
    final s = (this.green * (1 - amount)).round();
    final b = (this.blue * (1 - amount)).round();
    return Color.fromARGB(this.alpha, h, s, b);
  }
}
