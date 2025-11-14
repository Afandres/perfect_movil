// main.dart
import 'package:flutter/material.dart';
import 'package:perfect/pages/login_page.dart';
import 'package:perfect/pages/dashboard_page.dart';
import 'package:perfect/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar el AuthService y cargar el token
  await AuthService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perfect - Seguimiento Estudiantil',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        cardColor: Colors.white,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _checkingAuth = true;
  bool _isLoggedIn = false;
  Map<String, dynamic>? _userData;
  List<String> _userRoles = [];

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    // Verificar si hay token guardado
    final isLoggedIn = await AuthService.isLoggedIn();

    if (isLoggedIn) {
      // Intentar obtener el perfil del usuario
      final profile = await AuthService.getUserProfile();

      if (profile['success'] == true && mounted) {
        setState(() {
          _isLoggedIn = true;
          _userData = profile['data'];
          _userRoles = List<String>.from(_userData?['roles'] ?? []);
          _checkingAuth = false;
        });
      } else {
        // Si hay error al obtener el perfil, hacer logout
        await AuthService.logout();
        setState(() {
          _isLoggedIn = false;
          _checkingAuth = false;
        });
      }
    } else {
      setState(() {
        _isLoggedIn = false;
        _checkingAuth = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingAuth) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Verificando sesión...'),
            ],
          ),
        ),
      );
    }

    if (_isLoggedIn && _userData != null) {
      return DashboardPage(
        userData: _userData!,
        userRoles: _userRoles,
      );
    } else {
      return const LoginPage();
    }
  }
}
