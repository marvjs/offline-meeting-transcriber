import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_repository/todo_repository.dart';

part 'todos_event.dart';
part 'todos_state.dart';

class TodosBloc extends Bloc<TodosEvent, TodosState> {
  TodosBloc({
    required TodoRepository todoRepository,
  })  : _todoRepository = todoRepository,
        super(const TodosState()) {
    on<TodosSubscriptionRequested>(_onSubscriptionRequested);
    on<TodoSaved>(_onTodoSaved);
    on<TodoDeleted>(_onTodoDeleted);
    on<TodoCompletionToggled>(_onTodoCompletionToggled);
  }

  final TodoRepository _todoRepository;

  Future<void> _onSubscriptionRequested(
    TodosSubscriptionRequested event,
    Emitter<TodosState> emit,
  ) async {
    emit(state.copyWith(status: TodosStatus.loading));
    try {
      final todos = await _todoRepository.fetchTodos();
      emit(state.copyWith(status: TodosStatus.success, todos: todos));
    } catch (e, stackTrace) {
      emit(state.copyWith(status: TodosStatus.failure));
      addError(e, stackTrace);
    }
  }

  Future<void> _onTodoSaved(TodoSaved event, Emitter<TodosState> emit) async {
    try {
      await _todoRepository.saveTodo(event.todo);
      add(const TodosSubscriptionRequested()); // Refresh list
    } catch (e, stackTrace) {
      addError(e, stackTrace);
    }
  }

  Future<void> _onTodoDeleted(TodoDeleted event, Emitter<TodosState> emit) async {
    try {
      await _todoRepository.deleteTodo(event.todo.id);
      add(const TodosSubscriptionRequested()); // Refresh list
    } catch (e, stackTrace) {
      addError(e, stackTrace);
    }
  }

  Future<void> _onTodoCompletionToggled(
    TodoCompletionToggled event,
    Emitter<TodosState> emit,
  ) async {
    try {
      final updatedTodo = event.todo.copyWith(isCompleted: event.isCompleted);
      await _todoRepository.saveTodo(updatedTodo);
      add(const TodosSubscriptionRequested()); // Refresh list
    } catch (e, stackTrace) {
      addError(e, stackTrace);
    }
  }
}