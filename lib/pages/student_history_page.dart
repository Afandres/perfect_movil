// pages/student_history_page.dart
import 'package:flutter/material.dart';
import '../services/student_service.dart';
import '../widgets/novelty_card.dart';

class StudentHistoryPage extends StatefulWidget {
  final Map<String, dynamic> student;

  const StudentHistoryPage({super.key, required this.student});

  @override
  _StudentHistoryPageState createState() => _StudentHistoryPageState();
}

class _StudentHistoryPageState extends State<StudentHistoryPage> {
  List<dynamic> novelties = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadStudentHistory();
  }

  Future<void> _loadStudentHistory() async {
    setState(() => loading = true);

    final result = await StudentService.getStudentById(widget.student['id']);

    if (result['success'] == true && mounted) {
      final studentData = result['data'];
      setState(() {
        novelties = studentData['novelties'] ?? [];
        loading = false;
      });
    } else {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(result['message'] ?? 'Error al cargar historial')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    final firstName = student['first_name']?.toString() ?? '';
    final lastName = student['last_name']?.toString() ?? '';
    final documentNumber = student['document_number']?.toString() ?? 'N/A';
    final program =
        student['program']?.toString() ?? 'Programa no especificado';
    final semester = student['ficha']?.toString() ?? 'N/A';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text('Historial del Estudiante'),
      ),
      body: Column(
        children: [
          // Información del estudiante
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(
                    firstName.isNotEmpty
                        ? firstName.substring(0, 1).toUpperCase()
                        : 'E',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$firstName $lastName',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: $documentNumber',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      Text(
                        '$program • Ficha: $semester',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Contador de reportes
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.blue.shade100)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCounter('Total', novelties.length, Colors.green),
                _buildCounter(
                    'Pendientes',
                    novelties.where((n) => n['status'] == 'Pendiente').length,
                    Colors.orange),
                _buildCounter(
                    'En seguimiento',
                    novelties
                        .where((n) => n['status'] == 'En seguimiento')
                        .length,
                    Colors.blue),
                _buildCounter(
                    'Cerrados',
                    novelties.where((n) => n['status'] == 'Cerrada').length,
                    Colors.green),
              ],
            ),
          ),
          // Lista de reportes
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : novelties.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.list_alt, size: 60, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No hay reportes registrados',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadStudentHistory,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: novelties.length,
                          itemBuilder: (context, index) {
                            final novelty = novelties[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: NoveltyCard(
                                novelty: novelty,
                                userRoles: [], // No necesitamos roles aquí
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounter(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
