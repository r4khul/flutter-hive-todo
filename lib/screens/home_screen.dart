import 'package:flutter/material.dart';

class TodoItem {
  TodoItem({
    required this.id,
    required this.title,
    this.description = '',
    this.done = false,
  });

  final String id;
  String title;
  String description;
  bool done;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<TodoItem> _todos = [
    TodoItem(id: '1', title: 'Buy groceries', description: 'Milk, eggs, bread'),
    TodoItem(
      id: '2',
      title: 'Walk the dog',
      description: 'Evening walk in the park',
    ),
    TodoItem(
      id: '3',
      title: 'Read a chapter',
      description: 'Continue Flutter book',
    ),
  ];

  void _addTodo(String title, String description) {
    setState(() {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      _todos.insert(
        0,
        TodoItem(id: id, title: title, description: description),
      );
    });
  }

  void _toggleDone(String id) {
    setState(() {
      final t = _todos.firstWhere((e) => e.id == id);
      t.done = !t.done;
    });
  }

  void _deleteTodo(String id) {
    setState(() => _todos.removeWhere((e) => e.id == id));
  }

  Future<void> _showAddDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add todo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              _addTodo(titleCtrl.text.trim(), descCtrl.text.trim());
              Navigator.of(ctx).pop(true);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result == true) {
      // optionally show a snackbar
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Todo added')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo Hive'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primary,
                    child: const Icon(
                      Icons.checklist,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          'Here are your tasks',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${_todos.length}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('total', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Search / filter placeholder
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search todos',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 12,
                  ),
                ),
                onChanged: (v) {
                  // for now no-op; could implement search in future
                },
              ),

              const SizedBox(height: 16),

              Expanded(
                child: _todos.isEmpty
                    ? Center(
                        child: Text(
                          'No todos yet. Tap + to add one.',
                          style: theme.textTheme.bodyLarge,
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: _todos.length,
                        itemBuilder: (ctx, i) {
                          final todo = _todos[i];

                          return Dismissible(
                            key: ValueKey(todo.id),
                            background: Container(
                              color: Colors.redAccent,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            secondaryBackground: Container(
                              color: Colors.redAccent,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => _deleteTodo(todo.id),
                            child: Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Checkbox(
                                  value: todo.done,
                                  onChanged: (_) => _toggleDone(todo.id),
                                ),
                                title: Text(
                                  todo.title,
                                  style: TextStyle(
                                    decoration: todo.done
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: todo.description.isNotEmpty
                                    ? Text(todo.description)
                                    : null,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (v) {
                                    if (v == 'delete') _deleteTodo(todo.id);
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
