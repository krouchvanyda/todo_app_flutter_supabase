import 'dart:async';
import 'dart:developer';

import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_list/bloc/todo_bloc.dart';
import 'package:todo_list/model/todo_model.dart';
import 'package:todo_list/views/widgets/app_input_text_field_widget.dart';
import 'package:todo_list/views/widgets/custom_delete_confirm_dialog%20.dart';

import 'widgets/show_app_snack_bar.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  TextEditingController searchController = TextEditingController();
  List<TodoModel> todoList = [];
  late Timer _searchTime;

  @override
  void initState() {
    super.initState();
    _searchTime = Timer(const Duration(milliseconds: 0), () {});
  }

  @override
  void dispose() {
    _searchTime.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todos (BLoC)')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTodoDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading) {
            /// bloc loading todo list
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodoError) {
            /// bloc load todo list error
            return Center(child: Text(state.message));
          } else if (state is TodoDoublicatData) {
            /// bloc doublicat data
            // ShowAppSnackBar.showSnakeBar(
            //   context: context,
            //   title: state.message,
            // );
          } else if (state is TodoFiltered) {
            /// bloc search filter success
            todoList = state.filteredTodos;
          } else if (state is TodoLoaded) {
            /// bloc load todo list success
            todoList = state.todos;
          }
          return Container(
            margin: EdgeInsets.all(10),
            child: Column(
              children: [
                /// bloc search filter
                AppInputTextFieldWidget(
                  controller: searchController,
                  hintText: 'Search',
                  leftIcon: true,
                  onChange: (String value) {
                    _searchTime
                        .cancel(); // Cancel the previous timer when the text changes
                    _searchTime = Timer(const Duration(seconds: 1), () {
                      context.read<TodoBloc>().add(SearchTodoEvent(value));
                    });
                  },
                  onSubmitted: (String value) {},
                ),

                /// bloc todo list
                Expanded(
                  child: ListView.builder(
                    itemCount: todoList.length,
                    itemBuilder: (context, index) {
                      final todo = todoList[index];

                      return ListTile(
                        title: Text(todo.title),
                        // subtitle: Text(todo.description ?? ''),
                        leading: Checkbox(
                          value: todo.isCompleted,
                          onChanged: (val) {
                            context.read<TodoBloc>().add(
                              ToggleTodoEvent(todo.id, val ?? false),
                            );
                          },
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                _showTodoDialog(
                                  context,
                                  isUpdate: true,
                                  todo: todo,
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                CustomDeleteConfirmDialog.show(
                                  context: context,
                                  onConfirm: () {
                                    context.read<TodoBloc>().add(
                                      DeleteTodoEvent(todo.id),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// bloc show todo dialog add or update
  void _showTodoDialog(
    BuildContext context, {
    bool isUpdate = false,
    TodoModel? todo,
  }) {
    final todoController = TextEditingController(
      text: isUpdate && todo != null ? todo.title : '',
    );
    bool isTextFieldEmpty = false;
    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isUpdate ? "Update Task" : 'Add Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: todoController,
                    decoration: InputDecoration(
                      labelText: 'Task title',
                      errorText: isTextFieldEmpty
                          ? 'Please enter a task title'
                          : null,
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty) {
                        setStateDialog(() {
                          isTextFieldEmpty = false;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.blue),
                  child: Text(isUpdate ? 'Update' : 'Create'),
                  onPressed: () {
                    /// bloc no text input
                    if (todoController.text.trim().isEmpty) {
                      setStateDialog(() {
                        isTextFieldEmpty = true;
                      });
                      return;
                    }
                    if (isUpdate) {
                      context.read<TodoBloc>().add(
                        UpdateTodoEvent(
                          id: todo!.id,
                          title: todoController.text.trim(),
                          description: todo.description ?? '',
                        ),
                      );
                    } else {
                      /// bloc add todo list
                      context.read<TodoBloc>().add(
                        AddTodoEvent(todoController.text.trim(), 'From BLoC'),
                      );
                    }
                    todoController.clear();
                    Navigator.pop(context);
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
