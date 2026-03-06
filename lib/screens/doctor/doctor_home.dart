import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/doctor_provider.dart';
 import '../widgets/appointment_card.dart';
import 'doctor_profile_setup_screen.dart';
import 'manage_slots.dart';

class DoctorHome extends StatefulWidget {
  @override
  _DoctorHomeState createState() => _DoctorHomeState();
}

class _DoctorHomeState extends State<DoctorHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkProfileAndLoadData();
    });
  }

  void _checkProfileAndLoadData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isDoctorProfileComplete) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DoctorProfileSetupScreen()),
      );
      return;
    }
    final doctorId = authProvider.currentUser!.id;
    Provider.of<AppointmentProvider>(context, listen: false)
        .fetchDoctorAppointments(doctorId);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final appointmentProvider = Provider.of<AppointmentProvider>(context);
    final doctor = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doclix'),

      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal, Colors.teal.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: doctor?.avatarUrl != null
                        ? NetworkImage(doctor!.avatarUrl!)
                        : null,
                    child: doctor?.avatarUrl == null
                        ? const Icon(Icons.person, size: 30)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    doctor?.name ?? 'Doctor',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  if (doctor?.specialty != null)
                    Text(
                      doctor!.specialty!,
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DoctorProfileSetupScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Manage Slots'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ManageSlotsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await authProvider.logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Professional header (matches uploaded style)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundImage: doctor?.avatarUrl != null
                      ? NetworkImage(doctor!.avatarUrl!)
                      : null,
                  child: doctor?.avatarUrl == null
                      ? const Icon(Icons.person, size: 35)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor?.professionalTitle != null
                            ? '${doctor!.professionalTitle} ${doctor.name}'
                            : (doctor?.name ?? 'Doctor'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor?.specialty ?? 'General Practitioner',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Appointments list
          Expanded(
            child: appointmentProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : appointmentProvider.appointments.isEmpty
                ? const Center(child: Text('No appointments yet'))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: appointmentProvider.appointments.length,
              itemBuilder: (ctx, i) {
                return AppointmentCard(
                  appointment: appointmentProvider.appointments[i],
                  role: 'doctor',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}