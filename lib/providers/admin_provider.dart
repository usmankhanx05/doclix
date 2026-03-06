import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';
import '../core/constants.dart';

class AdminProvider extends ChangeNotifier {
  List<UserModel> _users = [];
  bool _isLoading = false;
  String? _error;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final _supabase = SupabaseService().client;

  Future<void> fetchAllUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from(Constants.usersTable)
          .select()
          .order('created_at', ascending: false);

      _users = (response as List).map((e) => UserModel.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleBlockUser(String userId, bool currentlyBlocked) async {
    try {
      await _supabase
          .from(Constants.usersTable)
          .update({'is_blocked': !currentlyBlocked})
          .eq('id', userId);
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        _users[index] = UserModel(
          id: _users[index].id,
          name: _users[index].name,
          email: _users[index].email,
          role: _users[index].role,
          specialty: _users[index].specialty,
          locationLat: _users[index].locationLat,
          locationLng: _users[index].locationLng,
          avatarUrl: _users[index].avatarUrl,
          isBlocked: !currentlyBlocked,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}