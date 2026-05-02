# todo_bloc

Live Demo Project for RISTEK Mobdev SIG third Internal Class (IC)

Kalau mau lihat versi all Cubit, bisa checkout ke branch `old`

### Project Structure
```
presentation/
├── bloc/
│   ├── todo_bloc.dart
│   └── todo_event.dart
├── cubit/
│   ├── todo_cubit.dart
│   └── theme_cubit.dart
├── state/
│   ├── theme_state.dart
│   └── todo_state.dart
├── page/
│   └── home_page.dart
└── main.dart
```

### The Cubit/Bloc Mechanism

`theme_state.dart`

```dart
import 'package:equatable/equatable.dart';

class ThemeState extends Equatable {
  final bool isDark;

  const ThemeState({this.isDark = false});

  ThemeState copyWith({bool? isDark}) {
    return ThemeState(isDark: isDark ?? this.isDark);
  }

  @override
  List<Object?> get props => [isDark];
}
```

`theme_cubit.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../states/todo_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState());

  void toggleTheme() {
    emit(state.copyWith(isDark: !state.isDark));
  }
}
```

---

`todo_cubit.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_bloc/models/todo.dart';

import 'todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  TodoCubit() : super(const TodoState());

  void addTodo(String title) {
    final newTodo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
    );
    emit(state.copyWith(todos: [...state.todos, newTodo]));
  }

  void toggleTodo(String id) {
    final updatedTodos = state.todos.map((todo) {
      return todo.id == id
          ? todo.copyWith(isCompleted: !todo.isCompleted)
          : todo;
    }).toList();
    emit(state.copyWith(todos: updatedTodos));
  }

  void deleteTodo(String id) {
    final updatedTodos =
        state.todos.where((todo) => todo.id != id).toList();
    emit(state.copyWith(todos: updatedTodos));
  }
}
```

---

`todo_state.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:todo_bloc/models/todo.dart';

class TodoState extends Equatable {
  final List<Todo> todos;

  const TodoState({this.todos = const []});

  TodoState copyWith({List<Todo>? todos}) {
    return TodoState(todos: todos ?? this.todos);
  }

  @override
  List<Object?> get props => [todos];
}
```

`todo_event.dart`

```dart
import 'package:equatable/equatable.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => const [];
}

class AddTodoEvent extends TodoEvent {
  final String title;

  const AddTodoEvent({required this.title});

  @override
  List<Object?> get props => [title];
}

class ToggleTodoEvent extends TodoEvent {
  final String id;

  const ToggleTodoEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class DeleteTodoEvent extends TodoEvent {
  final String id;

  const DeleteTodoEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
```

`todo_bloc.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_bloc/models/todo.dart';

import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc() : super(const TodoState()) {
    on<AddTodoEvent>(_onAddTodo);
    on<ToggleTodoEvent>(_onToggleTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
  }

  void _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) {
    final newTodo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: event.title,
    );
    emit(state.copyWith(todos: [...state.todos, newTodo]));
  }

  void _onToggleTodo(ToggleTodoEvent event, Emitter<TodoState> emit) {
    final updatedTodos = state.todos.map((todo) {
      return todo.id == event.id
          ? todo.copyWith(isCompleted: !todo.isCompleted)
          : todo;
    }).toList();
    emit(state.copyWith(todos: updatedTodos));
  }

  void _onDeleteTodo(DeleteTodoEvent event, Emitter<TodoState> emit) {
    final updatedTodos =
        state.todos.where((todo) => todo.id != event.id).toList();
    emit(state.copyWith(todos: updatedTodos));
  }
}
```