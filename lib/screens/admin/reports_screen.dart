import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:printloan/providers/reservations_provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/providers/consumables_provider.dart';
import 'package:printloan/models/reservation_model.dart';
import 'package:printloan/utils/app_theme.dart';

// HU-E4: Gestor ver reportes de consumo y costos
// RF6: Historial de uso y consumo
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ReservationsProvider>().loadAllReservations();
    await context.read<MachinesProvider>().loadMachines();
    await context.read<ConsumablesProvider>().loadConsumables();
  }

  @override
  Widget build(BuildContext context) {
    final reservationsProvider = context.watch<ReservationsProvider>();
    final machinesProvider = context.watch<MachinesProvider>();
    final consumablesProvider = context.watch<ConsumablesProvider>();

    final completedReservations = reservationsProvider.reservations
        .where((r) => r.status == ReservationStatus.completada)
        .toList();

    // Calculate totals
    double totalRevenue = 0;
    double totalHours = 0;
    double consumablesCost = 0;

    for (final reservation in completedReservations) {
      totalRevenue += reservation.totalCost;
      totalHours += reservation.actualHours ?? reservation.estimatedHours;
      consumablesCost += reservation.consumablesCost;
    }

    // Machine usage data
    final machineUsage = <String, double>{};
    for (final reservation in completedReservations) {
      machineUsage[reservation.machineName] =
          (machineUsage[reservation.machineName] ?? 0) +
              (reservation.actualHours ?? reservation.estimatedHours);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: reservationsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            title: 'Ingresos Totales',
                            value: 'S/. ${totalRevenue.toStringAsFixed(2)}',
                            icon: Icons.attach_money,
                            color: AppTheme.successGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            title: 'Horas Totales',
                            value: '${totalHours.toStringAsFixed(1)} hrs',
                            icon: Icons.timer,
                            color: AppTheme.infoBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            title: 'Reservas Completadas',
                            value: '${completedReservations.length}',
                            icon: Icons.check_circle,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            title: 'Costo Consumibles',
                            value: 'S/. ${consumablesCost.toStringAsFixed(2)}',
                            icon: Icons.inventory,
                            color: AppTheme.warningAmber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Machine usage chart
                    const Text(
                      'Uso por Máquina (horas)',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (machineUsage.isNotEmpty)
                      SizedBox(
                        height: 200,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: machineUsage.values.reduce((a, b) => a > b ? a : b) * 1.2,
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                  final machineName = machineUsage.keys.elementAt(groupIndex);
                                  return BarTooltipItem(
                                    '$machineName\n${rod.toY.toStringAsFixed(1)} hrs',
                                    const TextStyle(color: Colors.white),
                                  );
                                },
                              ),
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() >= machineUsage.length) {
                                      return const SizedBox();
                                    }
                                    final name = machineUsage.keys.elementAt(value.toInt());
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        name.length > 8 ? '${name.substring(0, 8)}...' : name,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    );
                                  },
                                  reservedSize: 40,
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 40,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      value.toInt().toString(),
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  },
                                ),
                              ),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: machineUsage.entries.map((entry) {
                              final index = machineUsage.keys.toList().indexOf(entry.key);
                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value,
                                    color: AppTheme.primaryOrange,
                                    width: 20,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      )
                    else
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: Text('No hay datos de uso')),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Stock status
                    const Text(
                      'Estado de Consumibles',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ...consumablesProvider.consumables.map((consumable) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      consumable.name,
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      '${consumable.currentStock.toStringAsFixed(0)}/${(consumable.minimumStock * 2).toStringAsFixed(0)} ${consumable.unit}',
                                      style: TextStyle(
                                        color: consumable.isLowStock
                                            ? AppTheme.errorRed
                                            : Colors.grey[600],
                                        fontWeight: consumable.isLowStock
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: consumable.stockPercentage,
                                    backgroundColor: Colors.grey[200],
                                    valueColor: AlwaysStoppedAnimation(
                                      consumable.isOutOfStock
                                          ? AppTheme.errorRed
                                          : consumable.isLowStock
                                              ? AppTheme.warningAmber
                                              : AppTheme.successGreen,
                                    ),
                                    minHeight: 8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                    const SizedBox(height: 24),

                    // Recent reservations (RF6 - Historial)
                    const Text(
                      'Historial Reciente',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (completedReservations.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: Text('No hay reservas completadas')),
                        ),
                      )
                    else
                      ...completedReservations.take(10).map((reservation) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryOrange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.receipt, color: AppTheme.primaryOrange),
                              ),
                              title: Text(reservation.projectName),
                              subtitle: Text(
                                '${reservation.machineName} • ${reservation.actualHours?.toStringAsFixed(1) ?? reservation.estimatedHours} hrs',
                              ),
                              trailing: Text(
                                'S/. ${reservation.totalCost.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.successGreen,
                                ),
                              ),
                            ),
                          )),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
