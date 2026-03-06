import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/schedule_model.dart';
import '../services/supabase_service.dart';
import '../core/constants.dart';

class DoctorProvider extends ChangeNotifier {
  List<UserModel> _doctors = [];
  List<ScheduleModel> _schedules = [];
  bool _isLoading = false;
  String? _error;

  List<UserModel> get doctors => _doctors;
  List<ScheduleModel> get schedules => _schedules;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final _supabase = SupabaseService().client;

  Future<void> fetchDoctors() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from(Constants.usersTable)
          .select()
          .eq('role', Constants.roleDoctor)
          .eq('is_blocked', false);

      _doctors = (response as List).map((e) => UserModel.fromJson(e)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel?> fetchDoctorById(String doctorId) async {
    try {
      final response = await _supabase
          .from(Constants.usersTable)
          .select()
          .eq('id', doctorId)
          .single();
      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> fetchSchedules(String doctorId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from(Constants.schedulesTable)
          .select()
          .eq('doctor_id', doctorId)
          .eq('is_available', true)
          .order('date_time');

      _schedules = (response as List)
          .map((e) => ScheduleModel.fromJson(e))
          .where((s) => s.dateTime.isAfter(DateTime.now()))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addSchedule(String doctorId, DateTime dateTime) async {
    try {
      await _supabase.from(Constants.schedulesTable).insert({
        'doctor_id': doctorId,
        'date_time': dateTime.toIso8601String(),
        'is_available': true,
      });
      await fetchSchedules(doctorId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> removeSchedule(String scheduleId, String doctorId) async {
    try {
      await _supabase
          .from(Constants.schedulesTable)
          .update({'is_available': false})
          .eq('id', scheduleId);
      await fetchSchedules(doctorId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}