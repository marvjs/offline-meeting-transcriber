import 'package:equatable/equatable.dart';

abstract class TodoFailure with EquatableMixin implements Exception {
  const TodoFailure(this.error);
  final Object error;

  @override
  List<Object> get props => [error];
}

class FetchTodosFailure extends TodoFailure {
  const FetchTodosFailure(super.error);
}

class SaveTodoFailure extends TodoFailure {
  const SaveTodoFailure(super.error);
}

class DeleteTodoFailure extends TodoFailure {
  const DeleteTodoFailure(super.error);
}