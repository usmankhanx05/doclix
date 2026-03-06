import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/appointment_model.dart';
import '../../models/user_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
     import 'package:provider/provider.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final String role; // 'patient' or 'doctor'

  const AppointmentCard({Key? key, required this.appointment, required this.role}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: role == 'patient'
            ? Consumer<DoctorProvider>(
          builder: (context, doctorProvider, _) {
            return FutureBuilder<UserModel?>(
              future: doctorProvider.fetchDoctorById(appointment.doctorId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final doctor = snapshot.data;
                return _buildPatientCard(doctor, context);
              },
            );
          },
        )
            : Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            return FutureBuilder<UserModel?>(
              future: authProvider.fetchUserById(appointment.patientId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final patient = snapshot.data;
                return _buildDoctorCard(patient, context);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildPatientCard(UserModel? doctor, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Doctor info row
        Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: doctor?.avatarUrl != null
                  ? NetworkImage(doctor!.avatarUrl!)
                  : null,
              child: doctor?.avatarUrl == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor?.professionalTitle != null
                        ? '${doctor!.professionalTitle} ${doctor.name}'
                        : doctor?.name ?? 'Unknown Doctor',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor?.specialty ?? 'General',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  if (doctor?.consultationFee != null)
                    Text(
                      'Fee: \$${doctor!.consultationFee!.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 24),
        // Appointment details
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('dd MMM yyyy, hh:mm a').format(appointment.dateTime),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor(appointment.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                appointment.status.toUpperCase(),
                style: TextStyle(
                  color: _statusColor(appointment.status),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (appointment.status == 'pending') ...[
          Center(
            child: Consumer<AppointmentProvider>(
              builder: (context, appointmentProvider, _) {
                return ElevatedButton(
                  onPressed: () async {
                    await appointmentProvider.cancelAppointment(appointment.id);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text('Cancel Appointment'),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDoctorCard(UserModel? patient, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Patient info
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: patient?.avatarUrl != null
                  ? NetworkImage(patient!.avatarUrl!)
                  : null,
              child: patient?.avatarUrl == null ? const Icon(Icons.person, size: 20) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient?.name ?? 'Unknown Patient',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  if (patient?.phone != null)
                    Text(
                      patient!.phone!,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  Text(
                    patient?.email ?? '',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 24),
        // Appointment details
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('dd MMM yyyy, hh:mm a').format(appointment.dateTime),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor(appointment.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                appointment.status.toUpperCase(),
                style: TextStyle(
                  color: _statusColor(appointment.status),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (appointment.status == 'pending') ...[
          Row(
            children: [
              Expanded(
                child: Consumer<AppointmentProvider>(
                  builder: (context, appointmentProvider, _) {
                    return ElevatedButton(
                      onPressed: () async {
                        await appointmentProvider.updateAppointmentStatus(appointment.id, 'accepted');
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text('Accept'),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Consumer<AppointmentProvider>(
                  builder: (context, appointmentProvider, _) {
                    return ElevatedButton(
                      onPressed: () async {
                        await appointmentProvider.updateAppointmentStatus(appointment.id, 'rejected');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text('Reject'),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}