import 'package:bloc_sqflite/db_helper.dart';
import 'package:bloc_sqflite/main.dart';
import 'package:bloc_sqflite/todo_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('creates, completes, and deletes todos', (tester) async {
    final repository = InMemoryTodoRepository();
    await tester.pumpWidget(MyApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('No todos yet! Add one below.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Review pull request');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Review pull request'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(repository.todos.single.isDone, isTrue);

    await tester.tap(find.byTooltip('Delete todo'));
    await tester.pumpAndSettle();
    expect(find.text('No todos yet! Add one below.'), findsOneWidget);
  });
}

class InMemoryTodoRepository implements TodoRepository {
  final List<Todo> todos = [];
  int _nextId = 1;

  @override
  Future<int> create(Todo todo) async {
    final id = _nextId++;
    todos.add(Todo(id: id, title: todo.title, isDone: todo.isDone));
    return id;
  }

  @override
  Future<List<Todo>> readAllTodos() async => List.of(todos);

  @override
  Future<int> update(Todo todo) async {
    final index = todos.indexWhere((item) => item.id == todo.id);
    if (index == -1) {
      return 0;
    }
    todos[index] = todo;
    return 1;
  }

  @override
  Future<int> delete(int id) async {
    final previousLength = todos.length;
    todos.removeWhere((todo) => todo.id == id);
    return previousLength - todos.length;
  }
}
