import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../core/constants.dart';
import '../widgets/location_picker_map.dart';

class DoctorProfileSetupScreen extends StatefulWidget {
  @override
  _DoctorProfileSetupScreenState createState() => _DoctorProfileSetupScreenState();
}

class _DoctorProfileSetupScreenState extends State<DoctorProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _specialtyController = TextEditingController();
  final _professionalTitleController = TextEditingController();
  final _bioController = TextEditingController();
  final _feeController = TextEditingController();
  final _languagesController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _licenseNumberController = TextEditingController();

  File? _imageFile;
  LatLng? _selectedLocation;
  bool _isLoading = false;
  String? _uploadError;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser != null) {
      if (authProvider.currentUser!.locationLat != null && authProvider.currentUser!.locationLng != null) {
        _selectedLocation = LatLng(
          authProvider.currentUser!.locationLat!,
          authProvider.currentUser!.locationLng!,
        );
      }
      _specialtyController.text = authProvider.currentUser?.specialty ?? '';
      _professionalTitleController.text = authProvider.currentUser?.professionalTitle ?? '';
      _bioController.text = authProvider.currentUser?.professionalBio ?? '';
      _feeController.text = authProvider.currentUser?.consultationFee?.toString() ?? '';
      _languagesController.text = authProvider.currentUser?.languages ?? '';
      _regNumberController.text = authProvider.currentUser?.registrationNumber ?? '';
      _licenseNumberController.text = authProvider.currentUser?.licenseNumber ?? '';
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _uploadError = null;
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;

    try {
      final supabase = Supabase.instance.client;
      final userId = Provider.of<AuthProvider>(context, listen: false).currentUser!.id;
      final fileExt = _imageFile!.path.split('.').last;
      final fileName = '$userId-${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final fileBytes = await _imageFile!.readAsBytes();

      // Upload to Supabase Storage bucket 'avatars'
      await supabase.storage.from('avatars').uploadBinary(
        fileName,
        fileBytes,
        fileOptions: FileOptions(contentType: 'image/$fileExt'),
      );

      // Get public URL
      final publicUrl = supabase.storage.from('avatars').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      setState(() {
        _uploadError = 'Image upload failed: $e';
      });
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    ImageProvider? avatarImage;
    if (_imageFile != null) {
      avatarImage = FileImage(_imageFile!);
    } else if (authProvider.currentUser?.avatarUrl != null) {
      avatarImage = NetworkImage(authProvider.currentUser!.avatarUrl!);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Complete Your Professional Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Profile picture
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: avatarImage,
                      child: avatarImage == null ? const Icon(Icons.person, size: 50) : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.teal,
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          onPressed: _pickImage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_uploadError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _uploadError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 20),

              // All the text fields (as before)...
              TextFormField(
                controller: _professionalTitleController,
                decoration: InputDecoration(
                  labelText: 'Professional Title (e.g., Dr.)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: authProvider.currentUser?.name ?? '',
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  enabled: false,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _specialtyController,
                decoration: InputDecoration(
                  labelText: 'Specialization *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bioController,
                decoration: InputDecoration(
                  labelText: 'Professional Bio',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _feeController,
                decoration: InputDecoration(
                  labelText: 'Consultation Fee (\$)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _languagesController,
                decoration: InputDecoration(
                  labelText: 'Languages Spoken (comma separated)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _regNumberController,
                decoration: InputDecoration(
                  labelText: 'Registration Number (PMDC/PMC)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _licenseNumberController,
                decoration: InputDecoration(
                  labelText: 'Medical License Number',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
              const SizedBox(height: 16),

              // Location
              const Text('Clinic Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                height: 300,
                child: LocationPickerMap(
                  initialLocation: _selectedLocation,
                  onLocationSelected: (latLng) {
                    setState(() {
                      _selectedLocation = latLng;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _specialtyController.text.isEmpty || _selectedLocation == null
                    ? null
                    : () async {
                  if (_formKey.currentState!.validate()) {
                    setState(() => _isLoading = true);
                    // Upload image first
                    String? avatarUrl = await _uploadImage();
                    if (_uploadError != null) {
                      setState(() => _isLoading = false);
                      return;
                    }
                    double? fee = double.tryParse(_feeController.text);
                    final success = await authProvider.updateDoctorProfile(
                      userId: authProvider.currentUser!.id,
                      specialty: _specialtyController.text.trim(),
                      professionalTitle: _professionalTitleController.text.trim().isNotEmpty ? _professionalTitleController.text.trim() : null,
                      professionalBio: _bioController.text.trim().isNotEmpty ? _bioController.text.trim() : null,
                      consultationFee: fee,
                      languages: _languagesController.text.trim().isNotEmpty ? _languagesController.text.trim() : null,
                      registrationNumber: _regNumberController.text.trim().isNotEmpty ? _regNumberController.text.trim() : null,
                      licenseNumber: _licenseNumberController.text.trim().isNotEmpty ? _licenseNumberController.text.trim() : null,
                      lat: _selectedLocation!.latitude,
                      lng: _selectedLocation!.longitude,
                      avatarUrl: avatarUrl,
                    );
                    setState(() => _isLoading = false);
                    if (success && mounted) {
                      Navigator.pushReplacementNamed(context, '/doctor/home');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to save profile')),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}