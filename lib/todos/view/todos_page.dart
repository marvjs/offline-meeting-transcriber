import '../../meeting/strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/todos/bloc/todos_bloc.dart';
import 'package:offline_meeting_transcriber/todos/view/edit_todo_page.dart';

class TodosPage extends StatelessWidget {
  const TodosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TodosBloc(todoRepository: context.read())
            ..add(const TodosSubscriptionRequested()),
      child: const TodosView(),
    );
  }
}

class TodosView extends StatelessWidget {
  const TodosView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(EditTodoPage.route(todosBloc: context.read<TodosBloc>())),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<TodosBloc, TodosState>(
        builder: (context, state) {
          if (state.status == TodosStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == TodosStatus.failure) {
            return Center(child: Text(tr(context, 'todoError')));
          }
          if (state.todos.isEmpty) {
            return Center(child: Text(tr(context, 'todoEmpty')));
          }

          return ListView.builder(
            itemCount: state.todos.length,
            itemBuilder: (context, index) {
              final todo = state.todos[index];
              return ListTile(
                title: Text(
                  todo.title,
                  style: TextStyle(
                    decoration: todo.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: todo.description.isNotEmpty
                    ? Text(todo.description)
                    : null,
                leading: Checkbox(
                  value: todo.isCompleted,
                  onChanged: (value) {
                    if (value != null) {
                      context.read<TodosBloc>().add(
                        TodoCompletionToggled(todo: todo, isCompleted: value),
                      );
                    }
                  },
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () =>
                      context.read<TodosBloc>().add(TodoDeleted(todo)),
                ),
                onTap: () => Navigator.of(context).push(
                  EditTodoPage.route(
                    initialTodo: todo,
                    todosBloc: context.read<TodosBloc>(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
