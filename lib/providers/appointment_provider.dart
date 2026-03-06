import 'package:flutter/material.dart';
import '../models/appointment_model.dart';
import '../services/supabase_service.dart';
import '../core/constants.dart';

class AppointmentProvider extends ChangeNotifier {
  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _error;

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final _supabase = SupabaseService().client;

  Future<void> fetchPatientAppointments(String patientId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from(Constants.appointmentsTable)
          .select()
          .eq('patient_id', patientId)
          .order('date_time', ascending: false);

      _appointments = (response as List)
          .map((e) => AppointmentModel.fromJson(e))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDoctorAppointments(String doctorId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from(Constants.appointmentsTable)
          .select()
          .eq('doctor_id', doctorId)
          .order('date_time', ascending: false);

      _appointments = (response as List)
          .map((e) => AppointmentModel.fromJson(e))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookAppointment({
    required String patientId,
    required String doctorId,
    required DateTime dateTime,
  }) async {
    try {
      await _supabase.from(Constants.appointmentsTable).insert({
        'patient_id': patientId,
        'doctor_id': doctorId,
        'date_time': dateTime.toIso8601String(),
        'status': 'pending',
      });
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> cancelAppointment(String appointmentId) async {
    try {
      await _supabase
          .from(Constants.appointmentsTable)
          .update({'status': 'cancelled'})
          .eq('id', appointmentId);
      final index = _appointments.indexWhere((a) => a.id == appointmentId);
      if (index != -1) {
        _appointments[index] = AppointmentModel(
          id: _appointments[index].id,
          patientId: _appointments[index].patientId,
          doctorId: _appointments[index].doctorId,
          dateTime: _appointments[index].dateTime,
          status: 'cancelled',
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> updateAppointmentStatus(String appointmentId, String status) async {
    try {
      await _supabase
          .from(Constants.appointmentsTable)
          .update({'status': status})
          .eq('id', appointmentId);
      final index = _appointments.indexWhere((a) => a.id == appointmentId);
      if (index != -1) {
        _appointments[index] = AppointmentModel(
          id: _appointments[index].id,
          patientId: _appointments[index].patientId,
          doctorId: _appointments[index].doctorId,
          dateTime: _appointments[index].dateTime,
          status: status,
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