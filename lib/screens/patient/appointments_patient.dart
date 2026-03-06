import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
 import '../widgets/appointment_card.dart';

class PatientAppointmentsScreen extends StatefulWidget {
  @override
  _PatientAppointmentsScreenState createState() => _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState extends State<PatientAppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    final patientId = context.read<AuthProvider>().currentUser!.id;
    Future.microtask(() => context.read<AppointmentProvider>().fetchPatientAppointments(patientId));
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppointmentProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('My Appointments')),
      body: provider.isLoading
          ? Center(child: CircularProgressIndicator())
          : provider.appointments.isEmpty
          ? Center(child: Text('No appointments'))
          : ListView.builder(
        itemCount: provider.appointments.length,
        itemBuilder: (ctx, i) {
          return AppointmentCard(
            appointment: provider.appointments[i],
            role: 'patient',
          );
        },
      ),
    );
  }
}