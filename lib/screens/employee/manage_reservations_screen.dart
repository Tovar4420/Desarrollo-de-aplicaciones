import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/reservations_provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/providers/consumables_provider.dart';
import 'package:printloan/models/reservation_model.dart';
import 'package:printloan/utils/app_theme.dart';
import 'package:printloan/utils/date_helpers.dart';

class ManageReservationsScreen extends StatefulWidget {
  const ManageReservationsScreen({super.key});

  @override
  State<ManageReservationsScreen> createState() => _ManageReservationsScreenState();
}

class _ManageReservationsScreenState extends State<ManageReservationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await context.read<ReservationsProvider>().loadAllReservations();
    await context.read<MachinesProvider>().loadMachines();
    await context.read<ConsumablesProvider>().loadConsumables();
  }

  @override
  Widget build(BuildContext context) {
    final reservationsProvider = context.watch<ReservationsProvider>();
    final reservations = reservationsProvider.reservations;

    final pending = reservations.where((r) => r.status == ReservationStatus.pendiente).toList();
    final active = reservations.where((r) => r.status == ReservationStatus.activa).toList();
    final completed = reservations.where((r) => r.status == ReservationStatus.completada).toList();
    final cancelled = reservations.where((r) => r.status == ReservationStatus.cancelada).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Reservas'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryOrange,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: [
            Tab(text: 'Pendientes (${pending.length})'),
            Tab(text: 'Activas (${active.length})'),
            Tab(text: 'Completadas (${completed.length})'),
            Tab(text: 'Canceladas (${cancelled.length})'),
          ],
        ),
      ),
      body: reservationsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildReservationsList(pending, true),
                _buildReservationsList(active, true),
                _buildReservationsList(completed, false),
                _buildReservationsList(cancelled, false),
              ],
            ),
    );
  }

  Widget _buildReservationsList(List<Reservation> reservations, bool showActions) {
    if (reservations.isEmpty) {
      return const Center(
        child: Text('No hay reservas'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reservations.length,
        itemBuilder: (context, index) {
          final reservation = reservations[index];
          return _buildReservationCard(reservation, showActions);
        },
      ),
    );
  }

  Widget _buildReservationCard(Reservation reservation, bool showActions) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showReservationDetails(reservation, showActions),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.print, color: AppTheme.primaryOrange, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reservation.projectName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          reservation.machineName,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(reservation.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(reservation.userName, style: TextStyle(color: Colors.grey[600])),
                  const Spacer(),
                  const Icon(Icons.timer, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('${reservation.estimatedHours} hrs', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    DateHelpers.formatDateTime(reservation.startDate),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ReservationStatus status) {
    Color color;
    switch (status) {
      case ReservationStatus.pendiente:
        color = AppTheme.warningAmber;
        break;
      case ReservationStatus.activa:
        color = AppTheme.successGreen;
        break;
      case ReservationStatus.completada:
        color = AppTheme.infoBlue;
        break;
      case ReservationStatus.cancelada:
        color = AppTheme.errorRed;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getStatusName(status),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  void _showReservationDetails(Reservation reservation, bool showActions) {
    final consumablesProvider = context.read<ConsumablesProvider>();
    final machinesProvider = context.read<MachinesProvider>();
    final machine = machinesProvider.machines.firstWhere(
      (m) => m.id == reservation.machineId,
      orElse: () => machinesProvider.machines.first,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      reservation.projectName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  _buildStatusBadge(reservation.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(reservation.machineName, style: TextStyle(color: Colors.grey[600])),
              const Divider(height: 32),
              
              _buildDetailRow('Cliente', reservation.userName),
              _buildDetailRow('Inicio', DateHelpers.formatDateTime(reservation.startDate)),
              _buildDetailRow('Fin', DateHelpers.formatDateTime(reservation.endDate)),
              _buildDetailRow('Horas estimadas', '${reservation.estimatedHours} hrs'),
              if (reservation.actualHours != null)
                _buildDetailRow('Horas reales', '${reservation.actualHours!.toStringAsFixed(1)} hrs'),
              if (reservation.checkInTime != null)
                _buildDetailRow('Check-in', DateHelpers.formatDateTime(reservation.checkInTime!)),
              if (reservation.checkOutTime != null)
                _buildDetailRow('Check-out', DateHelpers.formatDateTime(reservation.checkOutTime!)),

              const SizedBox(height: 16),
              const Text('Descripción:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(reservation.projectDescription),

              // RF1: Checkout with consumables
              if (showActions && reservation.status == ReservationStatus.activa) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showCheckoutDialog(reservation, machine.hourlyRate, consumablesProvider.consumables);
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Realizar Check-out'),
                  ),
                ),
              ],

              if (showActions && reservation.status == ReservationStatus.pendiente) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await context.read<ReservationsProvider>().cancelReservation(reservation.id);
                          _loadData();
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.errorRed,
                          side: const BorderSide(color: AppTheme.errorRed),
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await context.read<ReservationsProvider>().checkIn(reservation.id);
                          _loadData();
                        },
                        child: const Text('Check-in'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // RF1: Checkout dialog with consumables
  void _showCheckoutDialog(Reservation reservation, double hourlyRate, List consumables) {
    final selectedConsumables = <ConsumableUsage>[];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Check-out'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Registrar consumibles utilizados:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...consumables.map((consumable) {
                  final controller = TextEditingController();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(consumable.name),
                        ),
                        Expanded(
                          child: TextField(
                            controller: controller,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '0',
                              suffixText: consumable.unit,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            onChanged: (value) {
                              final qty = double.tryParse(value) ?? 0;
                              setDialogState(() {
                                selectedConsumables.removeWhere((c) => c.consumableId == consumable.id);
                                if (qty > 0) {
                                  selectedConsumables.add(ConsumableUsage(
                                    consumableId: consumable.id,
                                    name: consumable.name,
                                    quantity: qty,
                                    unit: consumable.unit,
                                    unitCost: consumable.unitCost,
                                  ));
                                }
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await context.read<ReservationsProvider>().checkOut(
                  reservationId: reservation.id,
                  consumablesUsed: selectedConsumables,
                  hourlyRate: hourlyRate,
                );
                
                // Reduce stock for each consumable
                final consumablesProvider = context.read<ConsumablesProvider>();
                for (final usage in selectedConsumables) {
                  await consumablesProvider.reduceStock(usage.consumableId, usage.quantity);
                }
                
                _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Check-out realizado'),
                      backgroundColor: AppTheme.successGreen,
                    ),
                  );
                }
              },
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  String _getStatusName(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pendiente:
        return 'Pendiente';
      case ReservationStatus.activa:
        return 'Activa';
      case ReservationStatus.completada:
        return 'Completada';
      case ReservationStatus.cancelada:
        return 'Cancelada';
    }
  }
}
