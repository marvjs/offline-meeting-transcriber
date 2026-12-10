import '../../meeting/strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_repository/todo_repository.dart';
import 'package:offline_meeting_transcriber/todos/bloc/todos_bloc.dart';

class EditTodoPage extends StatefulWidget {
  const EditTodoPage({this.initialTodo, super.key});

  /// The route for this page. Pass a [Todo] to edit, or null to create a new one.
  static Route<void> route({Todo? initialTodo, required TodosBloc todosBloc}) {
    return MaterialPageRoute(
      builder: (context) => BlocProvider.value(
        value: todosBloc,
        child: EditTodoPage(initialTodo: initialTodo),
      ),
    );
  }

  final Todo? initialTodo;

  @override
  State<EditTodoPage> createState() => _EditTodoPageState();
}

class _EditTodoPageState extends State<EditTodoPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.initialTodo?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialTodo?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTodo != null;

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, isEditing ? 'todoEdit' : 'todoNew'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final todo =
              widget.initialTodo?.copyWith(
                title: _titleController.text,
                description: _descriptionController.text,
              ) ??
              Todo(
                title: _titleController.text,
                description: _descriptionController.text,
              );

          context.read<TodosBloc>().add(TodoSaved(todo));
          Navigator.of(context).pop();
        },
        child: const Icon(Icons.check),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: tr(context, 'todoTitle')),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: tr(context, 'todoDescription')),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
