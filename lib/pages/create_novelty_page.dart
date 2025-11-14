// pages/create_novelty_page.dart
import 'package:flutter/material.dart';
import '../services/novelty_service.dart';
import '../services/student_service.dart';

class CreateNoveltyPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final Map<String, dynamic>? preselectedStudent;

  const CreateNoveltyPage({
    super.key,
    required this.userData,
    this.preselectedStudent,
  });

  @override
  _CreateNoveltyPageState createState() => _CreateNoveltyPageState();
}

class _CreateNoveltyPageState extends State<CreateNoveltyPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  String? _selectedStudentId;
  String? _selectedType;
  List<dynamic> _students = [];
  bool _loading = false;
  bool _submitting = false;

  final List<String> _noveltyTypes = [
    'Académica',
    'Disciplinaria',
    'Psicológica',
    'Comportamiento',
    'Asistencia',
    'Otro'
  ];

  @override
  void initState() {
    super.initState();
    _loadStudents();

    // Si hay un estudiante preseleccionado, establecerlo
    if (widget.preselectedStudent != null) {
      _selectedStudentId = widget.preselectedStudent!['id'].toString();
    }
  }

  Future<void> _loadStudents() async {
    setState(() => _loading = true);

    final result = await StudentService.getStudents();

    if (result['success'] == true && mounted) {
      setState(() {
        _students = result['data']['data'] ?? [];
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(result['message'] ?? 'Error al cargar estudiantes')),
        );
      }
    }
  }

  Future<void> _submitNovelty() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final noveltyData = {
      'student_id': _selectedStudentId,
      'type': _selectedType,
      'description': _descriptionController.text,
    };

    final result = await NoveltyService.createNovelty(noveltyData);

    setState(() => _submitting = false);

    if (result['success'] == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(result['message'] ?? 'Novedad creada exitosamente')),
      );
      Navigator.pop(context, true); // Retornar éxito
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Error al crear novedad')),
      );
    }
  }

  Widget _buildStudentInfo() {
    if (widget.preselectedStudent == null) return const SizedBox();

    final student = widget.preselectedStudent!;
    final firstName = student['first_name']?.toString() ?? '';
    final lastName = student['last_name']?.toString() ?? '';
    final documentNumber = student['document_number']?.toString() ?? 'N/A';
    final program =
        student['program']?.toString() ?? 'Programa no especificado';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estudiante seleccionado:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$firstName $lastName',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            'ID: $documentNumber',
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            'Programa: $program',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Reporte'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Mostrar información del estudiante preseleccionado
                    _buildStudentInfo(),

                    const Text(
                      'Buscar Estudiante:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedStudentId,
                      decoration: const InputDecoration(
                        hintText: 'Nombre o documento del estudiante...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      items: _students.map((student) {
                        return DropdownMenuItem(
                          value: student['id'].toString(),
                          child: Text(
                            '${student['first_name']} ${student['last_name']} - ${student['document_number']}',
                          ),
                        );
                      }).toList(),
                      onChanged: widget.preselectedStudent != null
                          ? null // Deshabilitar si hay estudiante preseleccionado
                          : (value) {
                              setState(() => _selectedStudentId = value);
                            },
                      validator: (value) {
                        if (value == null) return 'Seleccione un estudiante';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Docente que Notifica:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${widget.userData['name']} (ID: ${widget.userData['id']})',
                        style: const TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Motivo del Reporte:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        hintText: 'Seleccionar opción...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      items: _noveltyTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedType = value);
                      },
                      validator: (value) {
                        if (value == null) return 'Seleccione el tipo';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Desarrollo del Motivo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        hintText: 'Describa el motivo del reporte...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 6,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingrese una descripción';
                        }
                        if (value.length < 10) {
                          return 'La descripción debe tener al menos 10 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),

                    // Línea divisoria
                    const Divider(thickness: 1),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submitNovelty,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Enviar Reporte',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
