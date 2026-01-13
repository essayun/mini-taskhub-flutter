import 'package:mini_taskhub/core/supabase_client.dart';
import 'package:mini_taskhub/models/task_model.dart';

class TaskService {
  static Future<List<Task>> fetchTasks(String userId) async {
    try {
      final response = await SupabaseService.tasks
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final tasks = (response as List)
          .map((task) => Task.fromJson(task as Map<String, dynamic>))
          .toList();

      return tasks;
    } catch (e) {
      throw Exception('Failed to fetch tasks: $e');
    }
  }

  static Future<Task> addTask(String title, String userId) async {
    try {
      final response = await SupabaseService.tasks
          .insert({'title': title, 'user_id': userId, 'is_completed': false})
          .select()
          .single();

      return Task.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add task: $e');
    }
  }

  static Future<void> updateTaskCompletion(
    String taskId,
    bool isCompleted,
  ) async {
    try {
      await SupabaseService.tasks
          .update({'is_completed': isCompleted})
          .eq('id', taskId);
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  static Future<void> deleteTask(String taskId) async {
    try {
      await SupabaseService.tasks.delete().eq('id', taskId);
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }
}
