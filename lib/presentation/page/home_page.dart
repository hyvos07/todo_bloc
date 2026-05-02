import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_bloc/presentation/bloc/todo_bloc.dart';
import 'package:todo_bloc/presentation/bloc/todo_event.dart';
import 'package:todo_bloc/presentation/bloc/todo_state.dart';
import 'package:todo_bloc/presentation/cubit/theme_cubit.dart';
import 'package:todo_bloc/presentation/cubit/theme_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _showAddTodoDialog(BuildContext context) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final title = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Todo'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Buy groceries',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => _submitNewTodo(context, formKey, controller),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) {
      return;
    }

    if (title != null && title.trim().isNotEmpty) {
      context.read<TodoBloc>().add(AddTodoEvent(title: title.trim()));
    }
  }

  void _submitNewTodo(
    BuildContext context,
    GlobalKey<FormState> formKey,
    TextEditingController controller,
  ) {
    final form = formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final title = controller.text.trim();
    Navigator.of(context).pop(title);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TodoBloc, TodoState>(
      listenWhen: (previous, current) =>
          previous.todos.isNotEmpty && current.todos.isEmpty,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('All todos cleared.')));
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Todo List'),
          actions: [
            BlocSelector<TodoBloc, TodoState, int>(
              selector: (state) =>
                  state.todos.where((todo) => !todo.isCompleted).length,
              builder: (context, remaining) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Badge(
                    label: Text('$remaining'),
                    child: const Icon(Icons.checklist),
                  ),
                );
              },
            ),
            BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, state) {
                return Switch(
                  value: state.isDark,
                  onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: BlocConsumer<TodoBloc, TodoState>(
          listenWhen: (previous, current) {
            final hadIncomplete = previous.todos.any(
              (todo) => !todo.isCompleted,
            );
            final hasTodos = current.todos.isNotEmpty;
            final allComplete =
                hasTodos && current.todos.every((todo) => todo.isCompleted);
            return hadIncomplete && allComplete;
          },
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Nice! All todos completed.')),
            );
          },
          builder: (context, state) {
            final todos = state.todos;
            if (todos.isEmpty) {
              return const _EmptyState();
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: todos.length,
              separatorBuilder: (_, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final todo = todos[index];
                final titleStyle = todo.isCompleted
                    ? const TextStyle(decoration: TextDecoration.lineThrough)
                    : null;

                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.isCompleted,
                      onChanged: (_) {
                        context.read<TodoBloc>().add(
                          ToggleTodoEvent(id: todo.id),
                        );
                      },
                    ),
                    title: Text(todo.title, style: titleStyle),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        context.read<TodoBloc>().add(
                          DeleteTodoEvent(id: todo.id),
                        );
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddTodoDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Add Todo'),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('No todos yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to add your first task.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
