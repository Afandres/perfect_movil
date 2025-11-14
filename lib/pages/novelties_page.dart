// pages/novelties_page.dart
import 'package:flutter/material.dart';
import '../services/novelty_service.dart';
import '../widgets/novelty_card.dart';

class NoveltiesPage extends StatefulWidget {
  final List<String> userRoles;

  const NoveltiesPage({super.key, required this.userRoles});

  @override
  _NoveltiesPageState createState() => _NoveltiesPageState();
}

class _NoveltiesPageState extends State<NoveltiesPage> {
  List<dynamic> novelties = [];
  bool loading = false;
  String searchQuery = '';
  String? selectedType;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNovelties();
  }

  Future<void> _loadNovelties() async {
    setState(() => loading = true);

    final result = await NoveltyService.getNovelties(
      search: searchQuery.isEmpty ? null : searchQuery,
      type: selectedType,
    );

    if (result['success'] == true && mounted) {
      final responseData = result['data'];
      setState(() {
        novelties = responseData['data'] ?? [];
        loading = false;
      });
    } else {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(result['message'] ?? 'Error al cargar novedades')),
        );
      }
    }
  }

  void _searchNovelties(String query) {
    setState(() => searchQuery = query);
    _loadNovelties();
  }

  void _onTypeFilterChanged(String? type) {
    setState(() => selectedType = type);
    _loadNovelties();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green,
            child: const Row(
              children: [
                BackButton(color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'PERFET',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Search and Filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'Buscar reportes...',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onChanged: _searchNovelties,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedType,
                      isExpanded: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      hint: const Text('Filtrar por tipo'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Todos los tipos'),
                        ),
                        ...[
                          'Académica',
                          'Disciplinaria',
                          'Psicológica',
                          'Asistencia',
                          'Conductual'
                        ]
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ))
                            .toList(),
                      ],
                      onChanged: _onTypeFilterChanged,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  )
                : novelties.isEmpty
                    ? const Center(
                        child: Text(
                          'No se encontraron reportes',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadNovelties,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: novelties.length,
                          itemBuilder: (context, index) {
                            final novelty = novelties[index];
                            return NoveltyCard(
                              novelty: novelty,
                              userRoles: widget.userRoles,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
