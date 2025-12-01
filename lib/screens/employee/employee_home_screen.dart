import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/auth_provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/providers/reservations_provider.dart';
import 'package:printloan/providers/tickets_provider.dart';
import 'package:printloan/providers/consumables_provider.dart';
import 'package:printloan/utils/app_theme.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<MachinesProvider>().loadMachines();
    await context.read<ReservationsProvider>().loadAllReservations();
    await context.read<TicketsProvider>().loadAllTickets();
    await context.read<ConsumablesProvider>().loadConsumables();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final machinesProvider = context.watch<MachinesProvider>();
    final reservationsProvider = context.watch<ReservationsProvider>();
    final ticketsProvider = context.watch<TicketsProvider>();
    final consumablesProvider = context.watch<ConsumablesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Empleado'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryDark, AppTheme.accentTeal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, ${auth.user?.name ?? ""}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            auth.user?.roleDisplayName ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.engineering, color: Colors.white, size: 40),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Stats grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard(
                    icon: Icons.calendar_today,
                    value: reservationsProvider.activeReservations.length.toString(),
                    label: 'Reservas Activas',
                    color: AppTheme.infoBlue,
                  ),
                  _buildStatCard(
                    icon: Icons.support_agent,
                    value: ticketsProvider.openTickets.length.toString(),
                    label: 'Tickets Abiertos',
                    color: AppTheme.warningAmber,
                  ),
                  _buildStatCard(
                    icon: Icons.print,
                    value: machinesProvider.availableMachines.length.toString(),
                    label: 'Máquinas Disponibles',
                    color: AppTheme.successGreen,
                  ),
                  _buildStatCard(
                    icon: Icons.inventory,
                    value: consumablesProvider.lowStockConsumables.length.toString(),
                    label: 'Stock Bajo',
                    color: AppTheme.errorRed,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Critical tickets
              if (ticketsProvider.criticalTickets.isNotEmpty) ...[
                _buildSectionHeader('Tickets Críticos', () {}),
                const SizedBox(height: 12),
                ...ticketsProvider.criticalTickets.take(3).map((ticket) => Card(
                  color: AppTheme.errorRed.withOpacity(0.1),
                  child: ListTile(
                    leading: const Icon(Icons.warning, color: AppTheme.errorRed),
                    title: Text(ticket.title),
                    subtitle: Text(ticket.machineName),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                )),
                const SizedBox(height: 24),
              ],

              // Machines needing maintenance
              if (machinesProvider.machinesNeedingMaintenance.isNotEmpty) ...[
                _buildSectionHeader('Requieren Mantenimiento', () {}),
                const SizedBox(height: 12),
                ...machinesProvider.machinesNeedingMaintenance.take(3).map((machine) => Card(
                  color: AppTheme.warningAmber.withOpacity(0.1),
                  child: ListTile(
                    leading: const Icon(Icons.build, color: AppTheme.warningAmber),
                    title: Text(machine.name),
                    subtitle: Text('${machine.hoursUntilMaintenance.toStringAsFixed(0)} hrs restantes'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                )),
                const SizedBox(height: 24),
              ],

              // Low stock consumables (HU-E1)
              if (consumablesProvider.lowStockConsumables.isNotEmpty) ...[
                _buildSectionHeader('Stock Bajo', () {}),
                const SizedBox(height: 12),
                ...consumablesProvider.lowStockConsumables.take(3).map((consumable) => Card(
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: consumable.isOutOfStock
                            ? AppTheme.errorRed.withOpacity(0.1)
                            : AppTheme.warningAmber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.inventory,
                        color: consumable.isOutOfStock
                            ? AppTheme.errorRed
                            : AppTheme.warningAmber,
                      ),
                    ),
                    title: Text(consumable.name),
                    subtitle: Text('${consumable.currentStock} ${consumable.unit}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {},
                  ),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onViewAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: onViewAll,
          child: const Text('Ver todo'),
        ),
      ],
    );
  }
}
