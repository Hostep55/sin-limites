import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sin_limites/services/pocketbase_service.dart';
import 'package:sin_limites/services/session_service.dart';
import 'package:sin_limites/screens/tables_screen.dart';
import 'package:sin_limites/utils/theme.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  final List<String> _availableTags = [
    'ron',
    'whisky',
    'aguardiente',
    'dulce',
    'seco',
    'refrescante',
    'cítrico',
    'suave',
    'fuerte',
    'frío',
  ];

  final Set<String> _selectedTags = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Load existing preferences if any
    final sessionService = Provider.of<SessionService>(context, listen: false);
    if (sessionService.currentSession != null) {
      _selectedTags.addAll(sessionService.currentSession!.preferencesTags);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionService = Provider.of<SessionService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tus Preferencias'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Table info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.table_bar,
                        size: 48,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Mesa ${sessionService.currentTableNumber}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Instructions
              Text(
                'Selecciona tus preferencias de bebidas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Esto ayudará a otras mesas a elegir qué enviarte',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              
              // Tags selection
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _availableTags.map((tag) {
                      final isSelected = _selectedTags.contains(tag);
                      return FilterChip(
                        label: Text(
                          tag.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? Colors.black : AppTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedTags.add(tag);
                            } else {
                              _selectedTags.remove(tag);
                            }
                          });
                        },
                        selectedColor: AppTheme.primaryColor,
                        backgroundColor: AppTheme.surfaceColor,
                        checkmarkColor: Colors.black,
                      );
                    }).toList(),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Save button
              ElevatedButton(
                onPressed: _isSaving ? null : _savePreferences,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Guardar y Continuar'),
              ),
              
              const SizedBox(height: 12),
              
              // Skip button
              TextButton(
                onPressed: _isSaving ? null : _skipPreferences,
                child: Text(
                  'Omitir (puedes configurar después)',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _savePreferences() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final sessionService = Provider.of<SessionService>(context, listen: false);
      final pbService = Provider.of<PocketBaseService>(context, listen: false);

      if (sessionService.currentSession != null) {
        await pbService.updatePreferences(
          sessionService.currentSession!.id,
          _selectedTags.toList(),
        );

        sessionService.updatePreferences(_selectedTags.toList());

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const TablesScreen(),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _skipPreferences() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const TablesScreen(),
      ),
    );
  }
}
