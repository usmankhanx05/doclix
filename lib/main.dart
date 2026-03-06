import 'package:doclix/screens/doctor/doctor_profile_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/doctor_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/admin_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/patient/patient_home.dart';
import 'screens/doctor/doctor_home.dart';
import 'screens/admin/admin_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://fnlghyplkjgktvbibpkj.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZubGdoeXBsa2pna3R2YmlicGtqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE5NTAxNjksImV4cCI6MjA4NzUyNjE2OX0.kiznSF-hhKOzwDnmDBgiZ6KBphybOQZWy1Srvf5A19Q',
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(

    providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => DoctorProvider()),
    ChangeNotifierProvider(create: (_) => AppointmentProvider()),
    ChangeNotifierProvider(create: (_) => AdminProvider()),
    ],


      child: MaterialApp(
        title: 'Doclix',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => SplashScreen(),
          '/login': (context) => LoginScreen(),
          '/register': (context) => RegisterScreen(),
          '/patient/home': (context) => PatientHome(),
          '/doctor/home': (context) => DoctorHome(),
          '/admin/home': (context) => AdminHome(),
          '/doctor/profile-setup': (context) => DoctorProfileSetupScreen(),
        },
      ),
    );
  }
}