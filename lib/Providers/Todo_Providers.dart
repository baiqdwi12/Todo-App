import 'package:flutter/material.dart';
import '../Models/Todo.dart';
import '../Models/Statistics.dart';
import '../Services/Todo_Service.dart';

class TodoProvider with ChangeNotifier {
  List<Todo> _todos = [];
  final TodoService _todoService = TodoService();
  bool _isLoading = false;
  String? _error;

  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Statistics get statistics => Statistics.fromTodos(_todos);

  Future<void> fetchTodos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _todos = await _todoService.fetchTodos();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTodo(
    String title,
    String description,
    String category,
  ) async {
    try {
      final todo = await _todoService.createTodo(title, description, category);
      _todos.insert(0, todo);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateTodo(Todo todo) async {
    try {
      final updated = await _todoService.updateTodo(todo);
      final idx = _todos.indexWhere((t) => t.id == todo.id);
      if (idx != -1) {
        _todos[idx] = updated;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTodo(int id) async {
    try {
      await _todoService.deleteTodo(id);
      _todos.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
