import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/auth_provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/providers/reservations_provider.dart';
import 'package:printloan/providers/tickets_provider.dart';
import 'package:printloan/providers/consumables_provider.dart';
import 'package:printloan/providers/maintenance_provider.dart';
import 'package:printloan/utils/app_theme.dart';

// HU-E3: Admin bloquear máquina por falla crítica
// HU-E4: Ver reportes de consumo y costos
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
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
    await context.read<MaintenanceProvider>().loadAllMaintenance();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final machinesProvider = context.watch<MachinesProvider>();
    final reservationsProvider = context.watch<ReservationsProvider>();
    final ticketsProvider = context.watch<TicketsProvider>();
    final consumablesProvider = context.watch<ConsumablesProvider>();
    final maintenanceProvider = context.watch<MaintenanceProvider>();

    final totalMachines = machinesProvider.machines.length;
    final blockedMachines = machinesProvider.machines.where((m) => m.isBlocked).length;
    final totalReservations = reservationsProvider.reservations.length;
    final completedReservations = reservationsProvider.reservations
        .where((r) => r.status.name == 'completada')
        .length;

    // Calculate total revenue
    double totalRevenue = 0;
    for (final reservation in reservationsProvider.reservations) {
      if (reservation.status.name == 'completada') {
        totalRevenue += reservation.totalCost;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administración'),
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
              // Admin welcome card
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
                            'Hola, ${auth.user?.name ?? "Admin"}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Panel de Control',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.admin_panel_settings, color: Colors.white, size: 48),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Revenue card (HU-E4)
              Card(
                color: AppTheme.successGreen.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.attach_money,
                          color: AppTheme.successGreen,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ingresos Totales',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            Text(
                              'S/. ${totalRevenue.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.successGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Stats grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _buildStatCard(
                    icon: Icons.print,
                    value: '$totalMachines',
                    label: 'Máquinas',
                    color: AppTheme.infoBlue,
                    subtitle: '$blockedMachines bloqueadas',
                  ),
                  _buildStatCard(
                    icon: Icons.calendar_today,
                    value: '$completedReservations',
                    label: 'Reservas Completadas',
                    color: AppTheme.successGreen,
                    subtitle: 'de $totalReservations total',
                  ),
                  _buildStatCard(
                    icon: Icons.support_agent,
                    value: '${ticketsProvider.openTickets.length}',
                    label: 'Tickets Abiertos',
                    color: AppTheme.warningAmber,
                    subtitle: '${ticketsProvider.criticalTickets.length} críticos',
                  ),
                  _buildStatCard(
                    icon: Icons.build,
                    value: '${maintenanceProvider.pendingMaintenance.length}',
                    label: 'Manten. Pendientes',
                    color: AppTheme.primaryOrange,
                    subtitle: '${maintenanceProvider.inProgressMaintenance.length} en progreso',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Blocked machines section
              _buildSectionHeader('Máquinas Bloqueadas', () {}),
              const SizedBox(height: 12),
              if (blockedMachines == 0)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: AppTheme.successGreen),
                        const SizedBox(width: 12),
                        const Text('No hay máquinas bloqueadas'),
                      ],
                    ),
                  ),
                )
              else
                ...machinesProvider.machines
                    .where((m) => m.isBlocked)
                    .map((machine) => Card(
                          color: AppTheme.errorRed.withOpacity(0.1),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.block, color: AppTheme.errorRed),
                            title: Text(machine.name),
                            subtitle: Text(machine.blockReason ?? 'Sin motivo'),
                            trailing: TextButton(
                              onPressed: () => _unblockMachine(machine.id),
                              child: const Text('Desbloquear'),
                            ),
                          ),
                        )),
              const SizedBox(height: 24),

              // Low stock alerts (RF4)
              if (consumablesProvider.lowStockConsumables.isNotEmpty) ...[
                _buildSectionHeader('Alertas de Stock', () {}),
                const SizedBox(height: 12),
                ...consumablesProvider.lowStockConsumables.take(5).map((consumable) => Card(
                      color: consumable.isOutOfStock
                          ? AppTheme.errorRed.withOpacity(0.1)
                          : AppTheme.warningAmber.withOpacity(0.1),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          Icons.inventory,
                          color: consumable.isOutOfStock
                              ? AppTheme.errorRed
                              : AppTheme.warningAmber,
                        ),
                        title: Text(consumable.name),
                        subtitle: Text(
                          consumable.isOutOfStock
                              ? 'Sin stock'
                              : 'Stock bajo: ${consumable.currentStock} ${consumable.unit}',
                        ),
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
    String? subtitle,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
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
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: onViewAll,
          child: const Text('Ver todo'),
        ),
      ],
    );
  }

  Future<void> _unblockMachine(String machineId) async {
    await context.read<MachinesProvider>().unblockMachine(machineId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Máquina desbloqueada'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }
}
