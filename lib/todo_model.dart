import 'package:equatable/equatable.dart';

class Todo extends Equatable {
  const Todo({this.id, required this.title, this.isDone = false});

  final int? id;
  final String title;
  final bool isDone;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone ? 1 : 0,
    };
  }

  factory Todo.fromMap(Map<String, Object?> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String,
      isDone: map['isDone'] == 1,
    );
  }

  @override
  List<Object?> get props => [id, title, isDone];
}
