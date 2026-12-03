import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'db_helper.dart';
import 'todo_model.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodos extends TodoEvent {
  const LoadTodos();
}

class AddTodo extends TodoEvent {
  const AddTodo(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

class ToggleTodo extends TodoEvent {
  const ToggleTodo(this.todo);

  final Todo todo;

  @override
  List<Object?> get props => [todo];
}

class DeleteTodo extends TodoEvent {
  const DeleteTodo(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

abstract class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object?> get props => [];
}

class TodoLoading extends TodoState {
  const TodoLoading();
}

class TodoLoaded extends TodoState {
  const TodoLoaded(this.todos);

  final List<Todo> todos;

  @override
  List<Object?> get props => [todos];
}

class TodoError extends TodoState {
  const TodoError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc(this.repository) : super(const TodoLoading()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<ToggleTodo>(_onToggleTodo);
    on<DeleteTodo>(_onDeleteTodo);
  }

  final TodoRepository repository;

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    await _loadTodos(emit);
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    final title = event.title.trim();
    if (title.isEmpty) {
      return;
    }
    try {
      await repository.create(Todo(title: title));
      await _loadTodos(emit);
    } catch (error) {
      emit(TodoError('Could not add todo: $error'));
    }
  }

  Future<void> _onToggleTodo(
    ToggleTodo event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await repository.update(
        Todo(
          id: event.todo.id,
          title: event.todo.title,
          isDone: !event.todo.isDone,
        ),
      );
      await _loadTodos(emit);
    } catch (error) {
      emit(TodoError('Could not update todo: $error'));
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    try {
      await repository.delete(event.id);
      await _loadTodos(emit);
    } catch (error) {
      emit(TodoError('Could not delete todo: $error'));
    }
  }

  Future<void> _loadTodos(Emitter<TodoState> emit) async {
    try {
      emit(TodoLoaded(await repository.readAllTodos()));
    } catch (error) {
      emit(TodoError('Could not load todos: $error'));
    }
  }
}
