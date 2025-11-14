// pages/students_page.dart
import 'package:flutter/material.dart';
import '../services/student_service.dart';
import '../widgets/student_card.dart';

class StudentsPage extends StatefulWidget {
  final List<String> userRoles;
  final Map<String, dynamic> userData; // Agregar userData

  const StudentsPage({
    super.key,
    required this.userRoles,
    required this.userData, // Agregar userData
  });

  @override
  _StudentsPageState createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  List<dynamic> students = [];
  bool loading = false;
  String searchQuery = '';
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => loading = true);

    final result = await StudentService.getStudents(
        search: searchQuery.isEmpty ? null : searchQuery);

    if (result['success'] == true && mounted) {
      final responseData = result['data'];
      setState(() {
        students = responseData['data'] ?? [];
        loading = false;
      });
    } else {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(result['message'] ?? 'Error al cargar estudiantes')),
        );
      }
    }
  }

  void _searchStudents(String query) {
    setState(() => searchQuery = query);
    _loadStudents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o documento...',
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                ),
                onChanged: _searchStudents,
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                  )
                : students.isEmpty
                    ? const Center(
                        child: Text(
                          'No se encontraron estudiantes',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return StudentCard(
                            student: student,
                            onTap: () {},
                            userRoles: widget.userRoles,
                            userData: widget
                                .userData, // Pasar userData al StudentCard
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
