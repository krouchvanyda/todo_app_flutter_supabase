part of 'todo_bloc.dart';

@immutable
sealed class TodoEvent {}

class LoadTodos extends TodoEvent {}

class AddTodoEvent extends TodoEvent {
  final String title;
  final String description;

  AddTodoEvent(this.title, this.description);
}

class UpdateTodoEvent extends TodoEvent {
  final String id;
  final String title;
  final String description;

  UpdateTodoEvent({
    required this.id,
    required this.title,
    required this.description,
  });
}

class ToggleTodoEvent extends TodoEvent {
  final String id;
  final bool isCompleted;

  ToggleTodoEvent(this.id, this.isCompleted);
}

class DeleteTodoEvent extends TodoEvent {
  final String id;

  DeleteTodoEvent(this.id);
}

class SearchTodoEvent extends TodoEvent {
  final String query;
  SearchTodoEvent(this.query);
}
