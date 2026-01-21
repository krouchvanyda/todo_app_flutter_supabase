import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:todo_list/model/todo_model.dart';
class TodoRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<TodoModel>> fetchTodos() async {
    final res = await _client
        .from('todos')
        .select()
        .order('created_at', ascending: false);

    return (res as List).map((e) => TodoModel.fromJson(e)).toList();
  }

  Future<void> addTodo(String title, String description) async {
    await _client.from('todos').insert({
      'title': title,
      'description': description,
      'is_completed': false,
    });
  }

  Future<void> updateTodo({
    required String id,
    required String title,
    required String description,
  }) async {
    await _client.from('todos').update({
      'title': title,
      'description': description,
    }).eq('id', id);
  }

  Future<void> toggleTodo(String id, bool isCompleted) async {
    await _client
        .from('todos')
        .update({'is_completed': isCompleted})
        .eq('id', id);
  }

  Future<void> deleteTodo(String id) async {
    await _client.from('todos').delete().eq('id', id);
  }
}
