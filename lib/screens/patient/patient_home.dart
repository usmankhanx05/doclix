import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/top_doctor_card.dart';
import 'appointments_patient.dart';

class PatientHome extends StatefulWidget {
  @override
  _PatientHomeState createState() => _PatientHomeState();
}

class _PatientHomeState extends State<PatientHome> {
  final _searchController = TextEditingController();
  List<UserModel> _filteredDoctors = [];
  Map<String, int> _categoryCounts = {};
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = context.read<DoctorProvider>();
      provider.fetchDoctors().then((_) {
        _calculateCategoryCounts(provider.doctors);
        setState(() {
          _filteredDoctors = provider.doctors;
        });
      });
    });
  }

  void _calculateCategoryCounts(List<UserModel> doctors) {
    _categoryCounts = {};
    for (var doc in doctors) {
      String specialty = doc.specialty ?? 'General';
      _categoryCounts[specialty] = (_categoryCounts[specialty] ?? 0) + 1;
    }
  }

  void _filterDoctors(String query) {
    final provider = context.read<DoctorProvider>();
    if (query.isEmpty) {
      setState(() {
        _filteredDoctors = provider.doctors;
        _selectedCategory = null;
      });
    } else {
      setState(() {
        _filteredDoctors = provider.doctors.where((doc) {
          return doc.name.toLowerCase().contains(query.toLowerCase()) ||
              (doc.specialty?.toLowerCase().contains(query.toLowerCase()) ?? false);
        }).toList();
        _selectedCategory = null;
      });
    }
  }

  void _filterByCategory(String category) {
    final provider = context.read<DoctorProvider>();
    setState(() {
      _selectedCategory = category;
      _filteredDoctors = provider.doctors
          .where((doc) => (doc.specialty ?? 'General') == category)
          .toList();
      _searchController.clear();
    });
  }

  void _showAllDoctors() {
    final provider = context.read<DoctorProvider>();
    setState(() {
      _selectedCategory = null;
      _filteredDoctors = provider.doctors;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final doctorProvider = Provider.of<DoctorProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doclix'),

      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: authProvider.currentUser?.avatarUrl != null
                        ? NetworkImage(authProvider.currentUser!.avatarUrl!)
                        : null,
                    child: authProvider.currentUser?.avatarUrl == null
                        ? const Icon(Icons.person, size: 30)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    authProvider.currentUser?.name ?? 'Patient',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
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
              leading: const Icon(Icons.calendar_today),
              title: const Text('My Appointments'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PatientAppointmentsScreen()),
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
      body: doctorProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Text(
              'Welcome Back,',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            Text(
              authProvider.currentUser?.name ?? 'Patient',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Search Bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: _filterDoctors,
            ),
            const SizedBox(height: 20),

            // Categories Section
            const Text(
              'Category',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categoryCounts.keys.length,
                itemBuilder: (context, index) {
                  String specialty = _categoryCounts.keys.elementAt(index);
                  int count = _categoryCounts[specialty]!;
                  return CategoryCard(
                    specialty: specialty,
                    patientCount: count,
                    isSelected: _selectedCategory == specialty,
                    onTap: () => _filterByCategory(specialty),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Top Rated Doctors Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedCategory == null ? 'Top rated' : 'Doctors in $_selectedCategory',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (_selectedCategory != null)
                  TextButton(
                    onPressed: _showAllDoctors,
                    child: const Text('See all'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (_filteredDoctors.isEmpty)
              const Center(child: Text('No doctors found'))
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: _filteredDoctors.length,
                itemBuilder: (context, index) {
                  return TopDoctorCard(doctor: _filteredDoctors[index]);
                },
              ),
          ],
        ),
      ),
    );
  }
}