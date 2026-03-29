import 'package:flutter/material.dart';
import 'package:todo_app/constants/colors.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/widgets/todo_tile.dart';
import 'package:todo_app/widgets/todo_input.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Todo> todos = [];
  List<Todo> filteredTodos = [];
  String searchQuery = '';
  int _selectedFilter = 0; // 0: All, 1: Active, 2: Completed

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSampleTodos();
  }

  void _loadSampleTodos() {
    todos = [
      Todo(
        id: '1',
        title: 'Goto app Google',
        isDone: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        priority: 2,
      ),
      Todo(
        id: '2',
        title: 'Play football',
        isDone: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        priority: 1,
      ),
      Todo(
        id: '3',
        title: 'Drink Coffee',
        isDone: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        priority: 3,
      ),
      Todo(
        id: '4',
        title: 'Pay Football',
        isDone: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 24)),
        priority: 1,
      ),
    ];
    _filterTodos();
  }

  void _filterTodos() {
    setState(() {
      filteredTodos = todos.where((todo) {
        // Apply filter
        if (_selectedFilter == 1 && todo.isDone) return false;
        if (_selectedFilter == 2 && !todo.isDone) return false;

        // Apply search
        if (searchQuery.isNotEmpty) {
          return todo.title.toLowerCase().contains(searchQuery.toLowerCase());
        }
        return true;
      }).toList();

      // Sort: Incomplete first, then by priority, then by date
      filteredTodos.sort((a, b) {
        if (a.isDone != b.isDone) {
          return a.isDone ? 1 : -1;
        }
        if (a.priority != b.priority) {
          return (a.priority ?? 2).compareTo(b.priority ?? 2);
        }
        return b.createdAt.compareTo(a.createdAt);
      });
    });
  }

  void _showAddTodoModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TodoInput(
        onAdd: (title, priority) {
          setState(() {
            todos.add(Todo(
              id: DateTime.now().toString(),
              title: title,
              createdAt: DateTime.now(),
              priority: priority,
            ));
            _filterTodos();
          });
        },
      ),
    );
  }

  void _showEditTodoModal(Todo todo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TodoInput(
        initialText: todo.title,
        initialPriority: todo.priority,
        onAdd: (_, __) {}, // Not used for edit
        onUpdate: (title, priority) {
          setState(() {
            final index = todos.indexWhere((t) => t.id == todo.id);
            if (index != -1) {
              todos[index] = todo.copyWith(
                title: title,
                priority: priority,
              );
              _filterTodos();
            }
          });
        },
      ),
    );
  }

  void _toggleTodo(Todo todo, bool? value) {
    setState(() {
      final index = todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        todos[index] = todo.copyWith(
          isDone: value ?? false,
          completedAt: value == true ? DateTime.now() : null,
        );
        _filterTodos();
      }
    });
  }

  void _deleteTodo(Todo todo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Todo'),
        content: Text('Are you sure you want to delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                todos.removeWhere((t) => t.id == todo.id);
                _filterTodos();
              });
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: tdRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  int _getActiveCount() {
    return todos.where((todo) => !todo.isDone).length;
  }

  int _getCompletedCount() {
    return todos.where((todo) => todo.isDone).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tdBGColor,
      appBar: AppBar(
        backgroundColor: tdBGColor,
        elevation: 0,
        title: const Text(
          'Simple Todo',
          style: TextStyle(
            color: tdBlack,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: tdBlue.withOpacity(0.1),
              child: const Icon(
                Icons.person,
                color: tdBlue,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: tdWhite,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                searchQuery = value;
                _filterTodos();
              },
              decoration: InputDecoration(
                hintText: 'Search todos...',
                hintStyle: const TextStyle(color: tdGrey),
                border: InputBorder.none,
                prefixIcon: const Icon(
                  Icons.search,
                  color: tdGrey,
                  size: 20,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: tdGrey),
                  onPressed: () {
                    _searchController.clear();
                    searchQuery = '';
                    _filterTodos();
                  },
                )
                    : null,
              ),
            ),
          ),

          // Filter Chips
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildFilterChip(0, 'All', todos.length),
                const SizedBox(width: 8),
                _buildFilterChip(1, 'Active', _getActiveCount()),
                const SizedBox(width: 8),
                _buildFilterChip(2, 'Completed', _getCompletedCount()),
              ],
            ),
          ),

          // Stats
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Tasks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: tdBlack.withOpacity(0.8),
                  ),
                ),
                Text(
                  '${filteredTodos.length} tasks',
                  style: const TextStyle(
                    color: tdGrey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Todo List
          Expanded(
            child: filteredTodos.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.task_outlined,
                    size: 80,
                    color: tdGrey.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    searchQuery.isNotEmpty
                        ? 'No matching tasks found'
                        : 'No tasks yet',
                    style: const TextStyle(
                      fontSize: 16,
                      color: tdGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (searchQuery.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        searchQuery = '';
                        _filterTodos();
                      },
                      child: const Text('Clear search'),
                    ),
                ],
              ),
            )
                : ListView.builder(
              padding: const  EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: filteredTodos.length,
              itemBuilder: (context, index) {
                final todo = filteredTodos[index];
                return TodoTile(
                  todo: todo,
                  onToggle: (value) => _toggleTodo(todo, value),
                  onDelete: () => _deleteTodo(todo),
                  onEdit: () => _showEditTodoModal(todo),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoModal,
        backgroundColor: tdBlue,
        child: const Icon(
          Icons.add,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildFilterChip(int index, String label, int count) {
    return FilterChip(
      label: Text('$label ($count)'),
      selected: _selectedFilter == index,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = index;
          _filterTodos();
        });
      },
      backgroundColor: tdWhite,
      selectedColor: tdBlue.withOpacity(0.2),
      checkmarkColor: tdBlue,
      labelStyle: TextStyle(
        color: _selectedFilter == index ? tdBlue : tdGrey,
        fontWeight: _selectedFilter == index ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}