import 'dart:async';
import 'dart:developer';

import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_list/bloc/todo_bloc.dart';
import 'package:todo_list/model/todo_model.dart';
import 'package:todo_list/views/widgets/app_input_text_field_widget.dart';
import 'package:todo_list/views/widgets/custom_delete_confirm_dialog%20.dart';
import 'package:todo_list/views/widgets/todo_list_widget.dart';

import 'widgets/show_app_snack_bar.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  TextEditingController searchController = TextEditingController();
  TextEditingController titleController = TextEditingController();

  late TodoModel todoItem = TodoModel(
    id: '',
    title: '',
    description: "",
    isCompleted: false,
  );
  List<TodoModel> todoList = [];
  late Timer _searchTime;
  bool isEdit = false;

  @override
  void initState() {
    super.initState();
    _searchTime = Timer(const Duration(milliseconds: 10), () {});
  }

  @override
  void dispose() {
    _searchTime.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TodoBloc()..add(LoadTodos()),
      child: BlocConsumer<TodoBloc, TodoState>(
        listener: (context, state) {
          // TODO: implement listener
        },
        builder: (context, state) {
          if (state is TodoError) {
            /// bloc load todo list error
            return Center(child: Text(state.message));
          } else if (state is TodoDoublicatData) {
            /// bloc doublicat data
          } else if (state is TodoFiltered) {
            /// bloc search filter success
            todoList = state.filteredTodos;
          } else if (state is TodoLoaded) {
            /// bloc load todo list success
            todoList = state.todos;
          }
          return Listener(
            onPointerDown: (_) => FocusScope.of(context).unfocus(),
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Todos (BLoC)'),
                centerTitle: true,
              ),
              body: Container(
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
            
                    /// bloc add or update
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppInputTextFieldWidget(
                              controller: titleController,
                              hintText: 'Input title',
                              onChange: (String value) {},
                              onSubmitted: (String value) {},
                            ),
                          ),
            
                          GestureDetector(
                            onTap: () {
                              /// bloc no text input
                              if (titleController.text.trim().isEmpty) {
                                return;
                              }
                              if (isEdit) {
                                context.read<TodoBloc>().add(
                                  UpdateTodoEvent(
                                    id: todoItem.id,
                                    title: titleController.text.trim(),
                                    description: todoItem.description ?? '',
                                  ),
                                );
                              } else {
                                /// bloc add todo list
                                context.read<TodoBloc>().add(
                                  AddTodoEvent(
                                    titleController.text.trim(),
                                    'From BLoC',
                                  ),
                                );
                              }
                              titleController.clear();
                              todoItem = TodoModel(
                                id: '',
                                title: '',
                                description: "",
                                isCompleted: false,
                              );
                              isEdit = false;
                            },
                            child: Container(
                              margin: EdgeInsets.only(left: 10),
                              decoration: BoxDecoration(
                                color: isEdit ? Colors.blue : Colors.green,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(6),
                                ),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                              child: Text(
                                isEdit ? "Update" : 'Add',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            
                    /// bloc todo list
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          if (state is TodoLoading) {
                            /// bloc loading todo list
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
            
                          if (todoList.isEmpty) {
                            return const Center(child: Text('No todos'));
                          }
                          return TodoListWidget(
                            todoList: todoList,
                            onChangeCheckbox: (bool? value, String id) {
                              context.read<TodoBloc>().add(
                                ToggleTodoEvent(id, value ?? false),
                              );
                            },
                            onUpdateTodo: (TodoModel data) {
                              todoItem = data;
                              titleController.text = data.title;
                              isEdit = true;
                              setState(() {});
                            },
                            onDeleteTodo: (String id) {
                              CustomDeleteConfirmDialog.show(
                                context: context,
                                onConfirm: () {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  if (isEdit &&
                                      todoItem.id.isNotEmpty &&
                                      todoItem.id == id) {
                                    titleController.clear();
                                    todoItem = TodoModel(
                                      id: '',
                                      title: '',
                                      description: "",
                                      isCompleted: false,
                                    );
                                    isEdit = false;
                                  }
                                  context.read<TodoBloc>().add(
                                    DeleteTodoEvent(id),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
