import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../patient/doctor_detail_screen.dart';

class TopDoctorCard extends StatelessWidget {
  final UserModel doctor;

  const TopDoctorCard({Key? key, required this.doctor}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DoctorDetailScreen(doctor: doctor),
          ),
        );
      },
      child: Container(
        width: 145,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // take minimum height
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Circular Avatar - smaller radius
            Container(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: CircleAvatar(
                radius: 45,
                backgroundImage: doctor.avatarUrl != null
                    ? NetworkImage(doctor.avatarUrl!)
                    : null,
                child: doctor.avatarUrl == null
                    ? const Icon(Icons.person, size: 45)
                    : null,
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                doctor.professionalTitle != null
                    ? '${doctor.professionalTitle} ${doctor.name}'
                    : doctor.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            // Specialty
            Text(
              doctor.specialty ?? 'General',
              style: const TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            // Consultation Fee
            if (doctor.consultationFee != null)
              Text(
                '\$${doctor.consultationFee!.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                  fontSize: 15,
                ),
              ),
            const SizedBox(height: 10), // bottom spacing reduced
          ],
        ),
      ),
    );
  }
}