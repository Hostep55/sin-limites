import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sin_limites/services/session_service.dart';
import 'package:sin_limites/screens/qr_scanner_screen.dart';
import 'package:sin_limites/screens/staff_pin_screen.dart';
import 'package:sin_limites/screens/tables_screen.dart';
import 'package:sin_limites/utils/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionService = Provider.of<SessionService>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.backgroundColor,
              AppTheme.surfaceColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo placeholder
                Icon(
                  Icons.local_bar,
                  size: 120,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(height: 24),
                
                // App title
                Text(
                  'Sin Límites',
                  style: Theme.of(context).textTheme.displayLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Noche de Solteros',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60),
                
                // Check if user has active session
                if (sessionService.hasActiveSession) ...[
                  // Show table info and continue button
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Text(
                            'Mesa ${sessionService.currentTableNumber}',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sesión activa',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TablesScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Continuar'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      sessionService.clearSession();
                    },
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('Cerrar Sesión'),
                  ),
                ] else ...[
                  // Show scan QR button
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const QRScannerScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Escanear Mesa'),
                  ),
                ],
                
                const SizedBox(height: 40),
                
                // Staff mode button
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const StaffPinScreen(),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.admin_panel_settings,
                    color: AppTheme.textSecondary,
                  ),
                  label: Text(
                    'Modo Personal',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
                
                const Spacer(),
                
                // About/Help
                TextButton(
                  onPressed: () {
                    _showAboutDialog(context);
                  },
                  child: Text(
                    'Acerca de',
                    style: TextStyle(color: AppTheme.textDisabled),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sin Límites'),
        content: const Text(
          'App de noche de solteros para el bar Sin Límites.\n\n'
          'Escanea el código QR de tu mesa para comenzar.\n\n'
          'Versión 1.0.0',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
