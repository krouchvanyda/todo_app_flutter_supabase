class TodoModel {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;

  TodoModel({
    required this.id,
    required this.title,
    this.description,
    required this.isCompleted,
  });

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isCompleted: json['is_completed'] ?? false,
    );
  }
}
