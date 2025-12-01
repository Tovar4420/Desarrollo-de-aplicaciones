import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/auth_provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/providers/reservations_provider.dart';
import 'package:printloan/providers/consumables_provider.dart';
import 'package:printloan/providers/tickets_provider.dart';
import 'package:printloan/providers/maintenance_provider.dart';
import 'package:printloan/screens/auth/login_screen.dart';
import 'package:printloan/screens/shared/main_navigator.dart';
import 'package:printloan/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const PrintLoanApp());
}

class PrintLoanApp extends StatelessWidget {
  const PrintLoanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MachinesProvider()),
        ChangeNotifierProvider(create: (_) => ReservationsProvider()),
        ChangeNotifierProvider(create: (_) => ConsumablesProvider()),
        ChangeNotifierProvider(create: (_) => TicketsProvider()),
        ChangeNotifierProvider(create: (_) => MaintenanceProvider()),
      ],
      child: MaterialApp(
        title: 'PrintLoan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        debugPrint('AuthWrapper - isLoading: ${auth.isLoading}, user: ${auth.user?.name}');
        
        // Mostrar loading mientras se inicializa
        if (auth.isLoading) {
          return Scaffold(
            backgroundColor: AppTheme.surfaceLight,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.print_rounded,
                      size: 60,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'PrintLoan',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(
                    color: AppTheme.primaryOrange,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Cargando...',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        
        // Si hay usuario autenticado, mostrar la app principal
        if (auth.user != null) {
          debugPrint('Usuario autenticado: ${auth.user!.name}');
          return const MainNavigator();
        }
        
        // Si no hay usuario, mostrar login
        debugPrint('No hay usuario, mostrando login');
        return const LoginScreen();
      },
    );
  }
}
