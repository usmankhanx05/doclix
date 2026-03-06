import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final String specialty;
  final int patientCount;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({
    Key? key,
    required this.specialty,
    required this.patientCount,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (specialty.toLowerCase()) {
      case 'dental':
        icon = Icons.health_and_safety;
        break;
      case 'heart':
      case 'cardiology':
        icon = Icons.favorite;
        break;
      case 'eyes':
      case 'ophthalmology':
        icon = Icons.visibility;
        break;
      default:
        icon = Icons.medical_services;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.teal.withOpacity(0.2) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: Colors.teal, width: 2) : null,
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
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: isSelected ? Colors.teal : Colors.grey),
            const SizedBox(height: 4),
            Text(
              specialty,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.teal : Colors.black,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '$patientCount Doctors',
              style: TextStyle(fontSize: 9, color: Colors.grey[600]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}