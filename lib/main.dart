import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'db_helper.dart';
import 'todo_bloc.dart';
import 'todo_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWebNoWebWorker;
  } else if ([
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.macOS,
  ].contains(defaultTargetPlatform)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.repository});

  final TodoRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Responsive BLoC SQFlite',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: BlocProvider(
        create: (_) =>
            TodoBloc(repository ?? DatabaseHelper.instance)
              ..add(const LoadTodos()),
        child: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _showAddDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _addTodo(context, dialogContext, controller),
          decoration: const InputDecoration(hintText: 'What needs to be done?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => _addTodo(context, dialogContext, controller),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  void _addTodo(
    BuildContext context,
    BuildContext dialogContext,
    TextEditingController controller,
  ) {
    final title = controller.text.trim();
    if (title.isEmpty) {
      return;
    }
    context.read<TodoBloc>().add(AddTodo(title));
    Navigator.pop(dialogContext);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Todos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TodoError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          context.read<TodoBloc>().add(const LoadTodos()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is TodoLoaded) {
            if (state.todos.isEmpty) {
              return const Center(child: Text('No todos yet! Add one below.'));
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 600) {
                  final columns = (constraints.maxWidth / 280).floor().clamp(
                    2,
                    5,
                  );
                  return _buildGridView(context, state.todos, columns);
                }
                return _buildListView(context, state.todos);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildListView(BuildContext context, List<Todo> todos) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: todos.length,
      itemBuilder: (context, index) => _buildCard(context, todos[index]),
    );
  }

  Widget _buildGridView(BuildContext context, List<Todo> todos, int columns) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        childAspectRatio: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      padding: const EdgeInsets.all(10),
      itemCount: todos.length,
      itemBuilder: (context, index) => _buildCard(context, todos[index]),
    );
  }

  Widget _buildCard(BuildContext context, Todo todo) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: todo.isDone
              ? Colors.green.shade100
              : Colors.deepPurple.shade100,
          child: Text('${todo.id ?? ''}'),
        ),
        title: Text(
          todo.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            decoration: todo.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        leadingAndTrailingTextStyle: Theme.of(context).textTheme.labelMedium,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: todo.isDone,
              onChanged: (_) => context.read<TodoBloc>().add(ToggleTodo(todo)),
            ),
            IconButton(
              tooltip: 'Delete todo',
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: todo.id == null
                  ? null
                  : () => context.read<TodoBloc>().add(DeleteTodo(todo.id!)),
            ),
          ],
        ),
      ),
    );
  }
}
