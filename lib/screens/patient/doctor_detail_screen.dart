import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/user_model.dart';
import '../../models/schedule_model.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';

class DoctorDetailScreen extends StatefulWidget {
  final UserModel doctor;

  const DoctorDetailScreen({Key? key, required this.doctor}) : super(key: key);

  @override
  _DoctorDetailScreenState createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  double? _distance;
  bool _isLoadingDistance = false;
  String? _distanceError;
  ScheduleModel? _selectedSlot;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<DoctorProvider>().fetchSchedules(widget.doctor.id));
    _calculateDistance();
  }

  Future<void> _calculateDistance() async {
    if (widget.doctor.locationLat == null || widget.doctor.locationLng == null) {
      setState(() {
        _distanceError = 'Doctor location not available';
      });
      return;
    }

    setState(() {
      _isLoadingDistance = true;
      _distanceError = null;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _distanceError = 'Location permission denied';
            _isLoadingDistance = false;
          });
          return;
        }
      }

      Position currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      double distanceInMeters = Geolocator.distanceBetween(
        currentPosition.latitude,
        currentPosition.longitude,
        widget.doctor.locationLat!,
        widget.doctor.locationLng!,
      );

      setState(() {
        _distance = distanceInMeters / 1000;
        _isLoadingDistance = false;
      });
    } catch (e) {
      setState(() {
        _distanceError = 'Could not calculate distance';
        _isLoadingDistance = false;
      });
    }
  }

  void _openDirections() async {
    if (widget.doctor.locationLat == null || widget.doctor.locationLng == null) return;

    final double lat = widget.doctor.locationLat!;
    final double lng = widget.doctor.locationLng!;

    final Uri googleMapsUrl = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');

    final bool launched = await launchUrl(
      googleMapsUrl,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open maps')),
      );
    }
  }

  Future<void> _bookSelectedSlot() async {
    if (_selectedSlot == null) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final appointmentProvider = Provider.of<AppointmentProvider>(context, listen: false);

    final patientId = authProvider.currentUser?.id;
    if (patientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in')),
      );
      return;
    }

    final success = await appointmentProvider.bookAppointment(
      patientId: patientId,
      doctorId: widget.doctor.id,
      dateTime: _selectedSlot!.dateTime,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appointment booked successfully!')),
      );
      setState(() {
        _selectedSlot = null; // Clear selection after booking
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctorProvider = Provider.of<DoctorProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Profile'),
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.menu),
        //     onPressed: () => Scaffold.of(context).openDrawer(),
        //   ),
        // ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Doctor Header
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: widget.doctor.avatarUrl != null
                      ? NetworkImage(widget.doctor.avatarUrl!)
                      : null,
                  child: widget.doctor.avatarUrl == null
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.doctor.professionalTitle != null
                            ? '${widget.doctor.professionalTitle} ${widget.doctor.name}'
                            : widget.doctor.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.doctor.specialty ?? 'General Practitioner',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Professional Details Card
            if (widget.doctor.professionalBio != null ||
                widget.doctor.consultationFee != null ||
                widget.doctor.languages != null ||
                widget.doctor.registrationNumber != null)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Professional Details',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (widget.doctor.professionalBio != null) ...[
                        Text('Bio: ${widget.doctor.professionalBio}'),
                        const SizedBox(height: 4),
                      ],
                      if (widget.doctor.consultationFee != null) ...[
                        Text('Fee: \$${widget.doctor.consultationFee!.toStringAsFixed(2)}'),
                        const SizedBox(height: 4),
                      ],
                      if (widget.doctor.languages != null) ...[
                        Text('Languages: ${widget.doctor.languages}'),
                        const SizedBox(height: 4),
                      ],
                      if (widget.doctor.registrationNumber != null) ...[
                        Text('Reg No: ${widget.doctor.registrationNumber}'),
                        const SizedBox(height: 4),
                      ],
                      if (widget.doctor.licenseNumber != null) ...[
                        Text('License: ${widget.doctor.licenseNumber}'),
                      ],
                    ],
                  ),
                ),
              ),

            // Schedule Section
            if (widget.doctor.locationLat != null && widget.doctor.locationLng != null) ...[
              const SizedBox(height: 16),
              const Text(
                'Schedule',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.location_on),
                        title: Text(
                          '${widget.doctor.locationLat}, ${widget.doctor.locationLng}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.directions),
                          onPressed: _openDirections,
                        ),
                      ),
                      if (_distance != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 16, bottom: 8),
                          child: Text(
                            'Distance: ${_distance!.toStringAsFixed(1)} km',
                            style: const TextStyle(color: Colors.teal),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],

            // Time Slots Section
            const SizedBox(height: 16),
            const Text(
              'Select Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            doctorProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : doctorProvider.schedules.isEmpty
                ? const Text('No available slots')
                : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: doctorProvider.schedules.map((slot) {
                final bool isSelected = _selectedSlot == slot;
                return ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedSlot = isSelected ? null : slot;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected ? Colors.teal : Colors.grey[200],
                    foregroundColor: isSelected ? Colors.white : Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    DateFormat('MMM d, hh:mm a').format(slot.dateTime), // Shows date + time
                  ),
                );
              }).toList(),
            ),

            // Make Appointment Button
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _selectedSlot == null ? null : _bookSelectedSlot,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text('Make an appointment'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}