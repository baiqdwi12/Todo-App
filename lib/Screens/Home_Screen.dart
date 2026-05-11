import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../Providers/Todo_Providers.dart';
import '../Models/Todo.dart';
import '../constants/app_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedDateIndex = 0;
  int _currentIndex = 0;
  final List<DateTime> _weekDates = List.generate(7, (i) {
    final now = DateTime.now();
    return now.subtract(Duration(days: now.weekday - 1 - i));
  });

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TodoProvider>(context, listen: false).fetchTodos();
    });
  }

  void _onNavBarTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0: // Home
        break;
      case 1: // Calendar
        Navigator.pushNamed(context, '/search');
        break;
      case 2: // Statistics
        Navigator.pushNamed(context, '/statistics');
        break;
      case 3: // Profile
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final todoProvider = Provider.of<TodoProvider>(context);
    final todos = todoProvider.todos;
    final completed = todos.where((t) => t.isCompleted).length;
    final ongoing = todos.length - completed;

    // Group todos by category
    final categories = [
      {
        'key': 'daily',
        'label': 'Harus dilakukan setiap hari',
        'color': Colors.deepPurple,
      },
      {
        'key': 'urgent',
        'label': 'Harus dilakukan secepatnya',
        'color': Colors.orange,
      },
      {'key': 'free', 'label': 'Bebas untuk dilakukan', 'color': Colors.blue},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.deepPurple),
          onPressed: () {},
        ),
        title: Text('Home', style: AppStyles.appBarTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: Colors.grey[200],
              child: InkWell(
                onTap: () => Navigator.pushNamed(context, 'profile'),
                child: Icon(Icons.person, color: Colors.deepPurple),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
              bottom: 100,
            ), // agar tidak tertutup FAB/BottomNavBar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DateSelector(
                  weekDates: _weekDates,
                  selectedIndex: _selectedDateIndex,
                  onChanged: (i) => setState(() => _selectedDateIndex = i),
                ),
                const SizedBox(height: 8),
                // Horizontal scrollable category cards
                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, idx) {
                      final cat = categories[idx];
                      final catTodos = todos
                          .where((t) => t.category == cat['key'])
                          .toList();
                      final remaining = catTodos
                          .where((t) => !t.isCompleted)
                          .length;
                      return Container(
                        width: 300,
                        decoration: BoxDecoration(
                          color: cat['color'] as Color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cat['label'] as String,
                              style: AppStyles.heading3.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$remaining Task Remaining',
                              style: AppStyles.bodyMedium.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 120, // Atur tinggi sesuai kebutuhan/card
                              child: ListView.builder(
                                itemCount: catTodos.length,
                                shrinkWrap: true,
                                itemBuilder: (context, i) {
                                  final todo = catTodos[i];
                                  return Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () async {
                                          await Provider.of<TodoProvider>(
                                            context,
                                            listen: false,
                                          ).updateTodo(
                                            Todo(
                                              id: todo.id,
                                              title: todo.title,
                                              description: todo.description,
                                              isCompleted: !todo.isCompleted,
                                              createdAt: todo.createdAt,
                                              updatedAt: DateTime.now(),
                                              category: todo.category,
                                            ),
                                          );
                                        },
                                        child: Icon(
                                          todo.isCompleted
                                              ? Icons.check_circle
                                              : Icons.radio_button_unchecked,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          todo.title,
                                          style: AppStyles.bodyMedium.copyWith(
                                            color: Colors.white,
                                            decoration: todo.isCompleted
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                            fontWeight: todo.isCompleted
                                                ? FontWeight.w400
                                                : FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.edit,
                                          color: Colors.white,
                                        ),
                                        onPressed: () =>
                                            _showEditTodoDialog(context, todo),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: Colors.white,
                                        ),
                                        onPressed: () async {
                                          showDialog(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: Text('Konfirmasi Hapus'),
                                              content: Text(
                                                'Apakah Anda yakin ingin menghapus task ini?',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(ctx),
                                                  child: Text('Batal'),
                                                ),
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),
                                                  onPressed: () async {
                                                    await Provider.of<
                                                          TodoProvider
                                                        >(
                                                          context,
                                                          listen: false,
                                                        )
                                                        .deleteTodo(todo.id);
                                                    Navigator.pop(ctx);
                                                  },
                                                  child: Text('Hapus'),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Progress', style: AppStyles.heading3),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 180,
                  child: _ProgressChart(completed: completed, ongoing: ongoing),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showAddTodoDialog(context),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavBarTap,
      ),
    );
  }

  void _showAddTodoDialog(BuildContext context) {
    String title = '';
    String description = '';
    String category = 'daily';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add To-Do', style: AppStyles.heading3),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              style: AppStyles.inputText,
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: AppStyles.inputLabel,
                hintStyle: AppStyles.inputHint,
              ),
              onChanged: (val) => title = val,
            ),
            const SizedBox(height: 16),
            TextField(
              style: AppStyles.inputText,
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: AppStyles.inputLabel,
                hintStyle: AppStyles.inputHint,
              ),
              onChanged: (val) => description = val,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: category,
              decoration: InputDecoration(
                labelText: 'Kategori',
                labelStyle: AppStyles.inputLabel,
              ),
              items: [
                DropdownMenuItem(
                  value: 'daily',
                  child: Text('Harus dilakukan setiap hari'),
                ),
                DropdownMenuItem(
                  value: 'urgent',
                  child: Text('Harus dilakukan secepatnya'),
                ),
                DropdownMenuItem(
                  value: 'free',
                  child: Text('Bebas untuk dilakukan'),
                ),
              ],
              onChanged: (val) {
                if (val != null) category = val;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppStyles.buttonSecondary),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () async {
              if (title.trim().isNotEmpty) {
                await Provider.of<TodoProvider>(
                  context,
                  listen: false,
                ).addTodo(title, description, category);
                Navigator.pop(ctx);
              }
            },
            child: Text('Add', style: AppStyles.buttonPrimary),
          ),
        ],
      ),
    );
  }

  void _showEditTodoDialog(BuildContext context, Todo todo) {
    String title = todo.title;
    String description = todo.description;
    String category = todo.category;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit To-Do', style: AppStyles.heading3),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              style: AppStyles.inputText,
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: AppStyles.inputLabel,
                hintStyle: AppStyles.inputHint,
              ),
              controller: TextEditingController(text: title),
              onChanged: (val) => title = val,
            ),
            const SizedBox(height: 16),
            TextField(
              style: AppStyles.inputText,
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: AppStyles.inputLabel,
                hintStyle: AppStyles.inputHint,
              ),
              controller: TextEditingController(text: description),
              onChanged: (val) => description = val,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: category,
              decoration: InputDecoration(
                labelText: 'Kategori',
                labelStyle: AppStyles.inputLabel,
              ),
              items: [
                DropdownMenuItem(
                  value: 'daily',
                  child: Text('Harus dilakukan setiap hari'),
                ),
                DropdownMenuItem(
                  value: 'urgent',
                  child: Text('Harus dilakukan Sekarang'),
                ),
                DropdownMenuItem(
                  value: 'free',
                  child: Text('Bebas untuk dilakukan'),
                ),
              ],
              onChanged: (val) {
                if (val != null) category = val;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppStyles.buttonSecondary),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () async {
              if (title.trim().isNotEmpty) {
                await Provider.of<TodoProvider>(
                  context,
                  listen: false,
                ).updateTodo(
                  Todo(
                    id: todo.id,
                    title: title,
                    description: description,
                    isCompleted: todo.isCompleted,
                    createdAt: todo.createdAt,
                    updatedAt: DateTime.now(),
                    category: category,
                  ),
                );
                Navigator.pop(ctx);
              }
            },
            child: Text('Save', style: AppStyles.buttonPrimary),
          ),
        ],
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  final List<DateTime> weekDates;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  const _DateSelector({
    required this.weekDates,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: weekDates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final date = weekDates[i];
          final isSelected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onChanged(i),
            child: Container(
              width: 48,
              decoration: BoxDecoration(
                color: isSelected ? Colors.deepPurple : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.deepPurple.withOpacity(0.2)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i],
                    style: AppStyles.labelSmall.copyWith(
                      color: isSelected ? Colors.white : Colors.deepPurple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: AppStyles.labelLarge.copyWith(
                      color: isSelected ? Colors.white : Colors.deepPurple,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TodoSection extends StatelessWidget {
  final List<Todo> todos;
  const _TodoSection({required this.todos});

  @override
  Widget build(BuildContext context) {
    if (todos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'No To-Do yet.',
            style: AppStyles.bodyMedium.copyWith(color: Colors.grey[600]),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('My To-Do', style: AppStyles.heading3),
        const SizedBox(height: 8),
        ...todos.map((todo) => _TodoCard(todo: todo)).toList(),
      ],
    );
  }
}

class _TodoCard extends StatelessWidget {
  final Todo todo;
  const _TodoCard({required this.todo});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: ListTile(
        leading: Checkbox(
          value: todo.isCompleted,
          activeColor: Colors.deepPurple,
          onChanged: (val) async {
            final updated = Todo(
              id: todo.id,
              title: todo.title,
              category: todo.category,
              description: todo.description,
              isCompleted: !todo.isCompleted,
              createdAt: todo.createdAt,
              updatedAt: todo.updatedAt,
            );
            await Provider.of<TodoProvider>(
              context,
              listen: false,
            ).updateTodo(updated);
          },
        ),
        title: Text(
          todo.title,
          style: AppStyles.todoTitle.copyWith(
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
            color: todo.isCompleted ? Colors.grey : Colors.black87,
          ),
        ),
        subtitle: todo.description.isNotEmpty
            ? Text(
                todo.description,
                style: AppStyles.todoDescription.copyWith(
                  color: todo.isCompleted ? Colors.grey : Colors.black54,
                ),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.deepOrange),
              onPressed: () => _showEditDialog(context, todo),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await Provider.of<TodoProvider>(
                  context,
                  listen: false,
                ).deleteTodo(todo.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, Todo todo) {
    String title = todo.title;
    String description = todo.description;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit To-Do', style: AppStyles.heading3),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              style: AppStyles.inputText,
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: AppStyles.inputLabel,
                hintStyle: AppStyles.inputHint,
              ),
              controller: TextEditingController(text: title),
              onChanged: (val) => title = val,
            ),
            const SizedBox(height: 16),
            TextField(
              style: AppStyles.inputText,
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: AppStyles.inputLabel,
                hintStyle: AppStyles.inputHint,
              ),
              controller: TextEditingController(text: description),
              onChanged: (val) => description = val,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppStyles.buttonSecondary),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () async {
              if (title.trim().isNotEmpty) {
                final updated = Todo(
                  id: todo.id,
                  title: title,
                  category: todo.category,
                  description: description,
                  isCompleted: todo.isCompleted,
                  createdAt: todo.createdAt,
                  updatedAt: todo.updatedAt,
                );
                await Provider.of<TodoProvider>(
                  context,
                  listen: false,
                ).updateTodo(updated);
                Navigator.pop(ctx);
              }
            },
            child: Text('Save', style: AppStyles.buttonPrimary),
          ),
        ],
      ),
    );
  }
}

class _ProgressChart extends StatelessWidget {
  final int completed;
  final int ongoing;
  const _ProgressChart({required this.completed, required this.ongoing});

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (completed > ongoing ? completed : ongoing).toDouble() + 2,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0:
                    return Text(
                      'Completed',
                      style: AppStyles.labelMedium.copyWith(
                        color: Colors.deepPurple,
                      ),
                    );
                  case 1:
                    return Text(
                      'Ongoing',
                      style: AppStyles.labelMedium.copyWith(
                        color: Colors.deepOrange,
                      ),
                    );
                  default:
                    return const SizedBox.shrink();
                }
              },
            ),
          ),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: completed.toDouble(),
                color: Colors.deepPurple,
                width: 24,
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: ongoing.toDouble(),
                color: Colors.deepOrange,
                width: 24,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const _BottomNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(
              Icons.grid_view,
              color: currentIndex == 0 ? Colors.deepPurple : Colors.grey,
            ),
            onPressed: () => onTap(0),
          ),
          IconButton(
            icon: Icon(
              Icons.calendar_today,
              color: currentIndex == 1 ? Colors.deepPurple : Colors.grey,
            ),
            onPressed: () => onTap(1),
          ),
          const SizedBox(width: 48), // space for FAB
          IconButton(
            icon: Icon(
              Icons.analytics,
              color: currentIndex == 2 ? Colors.deepPurple : Colors.grey,
            ),
            onPressed: () => onTap(2),
          ),
          IconButton(
            icon: Icon(
              Icons.person,
              color: currentIndex == 3 ? Colors.deepPurple : Colors.grey,
            ),
            onPressed: () => onTap(3),
          ),
        ],
      ),
    );
  }
}
