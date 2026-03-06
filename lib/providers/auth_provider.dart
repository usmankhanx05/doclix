import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';
import '../core/constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final _supabase = SupabaseService().client;
  Future<bool> updateDoctorProfile({
    required String userId,
    required String specialty,
    String? professionalTitle,
    String? professionalBio,
    double? consultationFee,
    String? languages,
    String? registrationNumber,
    String? licenseNumber,
    required double? lat,
    required double? lng,
    String? avatarUrl,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updates = {
        'specialty': specialty,
        'professional_title': professionalTitle,
        'professional_bio': professionalBio,
        'consultation_fee': consultationFee,
        'languages': languages,
        'registration_number': registrationNumber,
        'license_number': licenseNumber,
        'location_lat': lat,
        'location_lng': lng,
        'avatar_url': avatarUrl,
      };
      // Remove null fields to avoid overwriting with null
      updates.removeWhere((key, value) => value == null);

      await _supabase
          .from(Constants.usersTable)
          .update(updates)
          .eq('id', userId);

      // Update local currentUser
      if (_currentUser != null) {
        _currentUser = UserModel(
          id: _currentUser!.id,
          name: _currentUser!.name,
          email: _currentUser!.email,
          phone: _currentUser!.phone,
          role: _currentUser!.role,
          specialty: specialty,
          professionalTitle: professionalTitle ?? _currentUser!.professionalTitle,
          professionalBio: professionalBio ?? _currentUser!.professionalBio,
          consultationFee: consultationFee ?? _currentUser!.consultationFee,
          languages: languages ?? _currentUser!.languages,
          registrationNumber: registrationNumber ?? _currentUser!.registrationNumber,
          licenseNumber: licenseNumber ?? _currentUser!.licenseNumber,
          locationLat: lat,
          locationLng: lng,
          avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
          isBlocked: _currentUser!.isBlocked,
        );
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future<UserModel?> fetchUserById(String userId) async {
    try {
      final response = await _supabase
          .from(Constants.usersTable)
          .select()
          .eq('id', userId)
          .single();
      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  bool get isDoctorProfileComplete {
    if (_currentUser == null || _currentUser!.role != Constants.roleDoctor) return true;
    return _currentUser!.specialty != null &&
        _currentUser!.locationLat != null &&
        _currentUser!.locationLng != null;
  }
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
    String? specialty,
    String? avatarUrl,
    double? lat,
    double? lng,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = authResponse.user;
      if (user == null) throw Exception('Sign up failed');

      final newUser = UserModel(
        id: user.id,
        name: name,
        email: email,
        role: role,
        specialty: specialty,
        locationLat: lat,
        locationLng: lng,
        avatarUrl: avatarUrl,
        isBlocked: false,
      );
      await _supabase.from(Constants.usersTable).insert(newUser.toJson());

      _currentUser = newUser;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final authResponse = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = authResponse.user;
      if (user == null) throw Exception('Login failed');

      final response = await _supabase
          .from(Constants.usersTable)
          .select()
          .eq('id', user.id)
          .single();

      final userModel = UserModel.fromJson(response);

      if (userModel.isBlocked) {
        throw Exception('Your account has been blocked.');
      }

      _currentUser = userModel;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> tryAutoLogin() async {
    final session = _supabase.auth.currentSession;
    if (session == null) return false;

    final user = session.user;
    if (user == null) return false;

    try {
      final response = await _supabase
          .from(Constants.usersTable)
          .select()
          .eq('id', user.id)
          .single();

      _currentUser = UserModel.fromJson(response);

      if (_currentUser!.isBlocked) {
        await logout();
        return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }
}