import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/auth_provider.dart';
import 'package:printloan/models/user_model.dart';
import 'package:printloan/screens/client/client_home_screen.dart';
import 'package:printloan/screens/client/machines_screen.dart';
import 'package:printloan/screens/client/my_reservations_screen.dart';
import 'package:printloan/screens/client/my_tickets_screen.dart';
import 'package:printloan/screens/employee/employee_home_screen.dart';
import 'package:printloan/screens/employee/manage_reservations_screen.dart';
import 'package:printloan/screens/employee/consumables_screen.dart';
import 'package:printloan/screens/employee/maintenance_screen.dart';
import 'package:printloan/screens/admin/admin_home_screen.dart';
import 'package:printloan/screens/admin/manage_machines_screen.dart';
import 'package:printloan/screens/admin/reports_screen.dart';
import 'package:printloan/screens/shared/profile_screen.dart';
import 'package:printloan/utils/app_theme.dart';

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final screens = _getScreensForRole(user.role);
    final navItems = _getNavItemsForRole(user.role);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: navItems,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryOrange,
        unselectedItemColor: Colors.grey,
      ),
    );
  }

  List<Widget> _getScreensForRole(UserRole role) {
    switch (role) {
      case UserRole.cliente:
        return const [
          ClientHomeScreen(),
          MachinesScreen(),
          MyReservationsScreen(),
          MyTicketsScreen(),
          ProfileScreen(),
        ];
      case UserRole.tecnico:
        return const [
          EmployeeHomeScreen(),
          ManageReservationsScreen(),
          ConsumablesScreen(),
          MaintenanceScreen(),
          ProfileScreen(),
        ];
      case UserRole.gestor:
        return const [
          EmployeeHomeScreen(),
          ManageReservationsScreen(),
          MaintenanceScreen(),
          ReportsScreen(),
          ProfileScreen(),
        ];
      case UserRole.admin:
        return const [
          AdminHomeScreen(),
          ManageMachinesScreen(),
          ManageReservationsScreen(),
          ReportsScreen(),
          ProfileScreen(),
        ];
    }
  }

  List<BottomNavigationBarItem> _getNavItemsForRole(UserRole role) {
    switch (role) {
      case UserRole.cliente:
        return const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.print), label: 'Máquinas'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Reservas'),
          BottomNavigationBarItem(icon: Icon(Icons.support_agent), label: 'Tickets'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ];
      case UserRole.tecnico:
        return const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Reservas'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Manten.'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ];
      case UserRole.gestor:
        return const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Reservas'),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Manten.'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Reportes'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ];
      case UserRole.admin:
        return const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Panel'),
          BottomNavigationBarItem(icon: Icon(Icons.print), label: 'Máquinas'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Reservas'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Reportes'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ];
    }
  }
}
