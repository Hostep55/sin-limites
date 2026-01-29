import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sin_limites/services/pocketbase_service.dart';
import 'package:sin_limites/services/session_service.dart';
import 'package:sin_limites/models/models.dart';
import 'package:sin_limites/screens/menu_screen.dart';
import 'package:sin_limites/utils/theme.dart';

class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  List<Table> _tables = [];
  Map<int, TableSession?> _tableSessions = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    try {
      final sessionService = Provider.of<SessionService>(context, listen: false);
      final pbService = Provider.of<PocketBaseService>(context, listen: false);

      if (sessionService.currentVenue == null) return;

      final tables = await pbService.getActiveTables(
        sessionService.currentVenue!.id,
      );

      // Load sessions for each table
      final sessions = <int, TableSession?>{};
      for (var table in tables) {
        final session = await pbService.getTableSession(
          table.venueId,
          table.number,
        );
        sessions[table.number] = session;
      }

      setState(() {
        _tables = tables;
        _tableSessions = sessions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar mesas: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionService = Provider.of<SessionService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTables,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTables,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Current table info
                    Card(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.person,
                              color: AppTheme.primaryColor,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Tu mesa: ${sessionService.currentTableNumber}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Text(
                      'Selecciona una mesa para enviar una bebida',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    
                    // Tables grid
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1,
                        ),
                        itemCount: _tables.length,
                        itemBuilder: (context, index) {
                          final table = _tables[index];
                          final session = _tableSessions[table.number];
                          final isCurrentTable = table.number == sessionService.currentTableNumber;
                          final hasPreferences = session?.preferencesTags.isNotEmpty ?? false;

                          return InkWell(
                            onTap: isCurrentTable
                                ? null
                                : () => _selectTable(table, session),
                            child: Card(
                              color: isCurrentTable
                                  ? AppTheme.primaryColor.withOpacity(0.3)
                                  : AppTheme.surfaceColor,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.table_bar,
                                      size: 32,
                                      color: isCurrentTable
                                          ? AppTheme.primaryColor
                                          : AppTheme.textPrimary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Mesa ${table.number}',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: isCurrentTable
                                            ? AppTheme.primaryColor
                                            : AppTheme.textPrimary,
                                      ),
                                    ),
                                    if (hasPreferences) ...[
                                      const SizedBox(height: 4),
                                      Icon(
                                        Icons.check_circle,
                                        size: 16,
                                        color: Colors.green,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _selectTable(Table table, TableSession? session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MenuScreen(
          destinationTable: table,
          destinationSession: session,
        ),
      ),
    );
  }
}
