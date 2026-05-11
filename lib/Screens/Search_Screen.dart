import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Providers/Todo_Providers.dart';
import '../Models/Todo.dart';
import '../constants/app_styles.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final todoProvider = Provider.of<TodoProvider>(context);
    final todos = todoProvider.todos;
    // Filtered by search
    final filteredTodos = todos
        .where(
          (t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.description.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    // Group by category for My Task
    final categories = [
      {
        'key': 'daily',
        'label': 'Keseharian',
        'color': Colors.deepPurple,
        'icon': Icons.lightbulb_outline,
      },
      {
        'key': 'urgent',
        'label': 'Penting',
        'color': Colors.orange,
        'icon': Icons.layers_outlined,
      },
      {
        'key': 'free',
        'label': 'Bebas',
        'color': Colors.blue,
        'icon': Icons.rocket_launch_outlined,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.deepPurple),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Search',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: Colors.deepPurple,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search bar
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search task...',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.deepPurple,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _searchQuery = _searchController.text;
                        });
                      },
                      child: const Icon(Icons.search, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('My Task', style: AppStyles.heading3),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, idx) {
                      final cat = categories[idx];
                      final catTodos = todos
                          .where((t) => t.category == cat['key'])
                          .toList();
                      return Container(
                        width: 160,
                        decoration: BoxDecoration(
                          color: cat['color'] as Color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              cat['icon'] as IconData,
                              color: Colors.white,
                              size: 28,
                            ),
                            Text(
                              cat['label'] as String,
                              style: AppStyles.heading3.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${catTodos.length} Task',
                              style: AppStyles.bodyMedium.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text('Pending', style: AppStyles.heading3),
                const SizedBox(height: 12),
                ...filteredTodos.map((todo) => _TaskCard(todo: todo)).toList(),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {},
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _BottomNavBar(
        currentIndex: 1, // index search
        onTap: (i) {
          // Navigasi sesuai index
          if (i == 0) Navigator.pushReplacementNamed(context, '/home');
          if (i == 2) Navigator.pushReplacementNamed(context, '/statistics');
          if (i == 3) Navigator.pushReplacementNamed(context, '/profile');
        },
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Todo todo;
  const _TaskCard({required this.todo});

  IconData getIconByCategory(String category) {
    switch (category) {
      case 'daily':
        return Icons.lightbulb_outline;
      case 'urgent':
        return Icons.layers_outlined;
      case 'free':
        return Icons.rocket_launch_outlined;
      default:
        return Icons.task_alt;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            getIconByCategory(todo.category),
            color: Colors.deepPurple,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(todo.title, style: AppStyles.bodyLarge),
                const SizedBox(height: 4),
                Text(
                  todo.description,
                  style: AppStyles.bodyMedium.copyWith(color: Colors.grey[700]),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '12:00 am - 13:30 pm',
                      style: AppStyles.bodySmall.copyWith(color: Colors.grey),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '4 Days Running',
                        style: AppStyles.bodySmall.copyWith(
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Dummy BottomNavBar (replace with your own if needed)
class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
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
          const SizedBox(width: 40),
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
