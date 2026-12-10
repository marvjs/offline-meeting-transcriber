import 'package:local_database_client/local_database_client.dart';
import 'package:todo_repository/todo_repository.dart';

class TodoRepository {
  TodoRepository({
    required LocalDatabaseClient localDatabaseClient,
    storage,
  }) : _localDatabaseClient = localDatabaseClient;

  final LocalDatabaseClient _localDatabaseClient;

  static const _collection = 'todos';

  Future<List<Todo>> fetchTodos() async {
    try {
      final rawData = await _localDatabaseClient.readAll(
        collection: _collection,
      );

      return rawData.map(Todo.fromJson).toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        FetchTodosFailure(error),
        stackTrace,
      );
    }
  }

  Future<void> saveTodo(Todo todo) async {
    try {
      await _localDatabaseClient.insert(
        collection: _collection,
        data: todo.toJson(),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        SaveTodoFailure(error),
        stackTrace,
      );
    }
  }

  Future<void> deleteTodo(String id) async {
    try {
      await _localDatabaseClient.delete(
        collection: _collection,
        id: id,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        DeleteTodoFailure(error),
        stackTrace,
      );
    }
  }
}