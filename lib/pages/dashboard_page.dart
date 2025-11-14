// pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:perfect/pages/create_novelty_page.dart';
import 'students_page.dart';
import 'novelties_page.dart';
import 'profile_page.dart';

class DashboardPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final List<String> userRoles;

  const DashboardPage(
      {super.key, required this.userData, required this.userRoles});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;

  bool get isTeacher => widget.userRoles.contains('Profesor');
  bool get isBienestar => widget.userRoles.contains('Bienestar');

  @override
  Widget build(BuildContext context) {
    // Si es solo profesor, mostramos directamente la página de novedades sin bottom navigation
    if (isTeacher && !isBienestar) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('PERFET'),
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProfilePage(userData: widget.userData),
                  ),
                );
              },
            ),
          ],
        ),
        body: NoveltiesPage(userRoles: widget.userRoles),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CreateNoveltyPage(userData: widget.userData),
              ),
            );
          },
          backgroundColor: Colors.green.shade700,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      );
    }

    // Si es Bienestar (con o sin rol de profesor), mostramos el bottom navigation
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('PERFET'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfilePage(userData: widget.userData),
                ),
              );
            },
          ),
        ],
      ),
      body: _getCurrentPage(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.white,
          selectedItemColor: Colors.green.shade700,
          unselectedItemColor: Colors.grey.shade600,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Estudiantes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_outlined),
              activeIcon: Icon(Icons.list_alt),
              label: 'Reportes',
            ),
          ],
        ),
      ),
      floatingActionButton: _currentIndex == 1 && isTeacher
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CreateNoveltyPage(userData: widget.userData),
                  ),
                );
              },
              backgroundColor: Colors.green.shade700,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _getCurrentPage() {
    if (_currentIndex == 0) {
      return StudentsPage(
          userRoles: widget.userRoles, userData: widget.userData);
    } else {
      return NoveltiesPage(userRoles: widget.userRoles);
    }
  }
}
