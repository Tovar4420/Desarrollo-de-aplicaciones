import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/auth_provider.dart';
import 'package:printloan/providers/reservations_provider.dart';
import 'package:printloan/models/reservation_model.dart';
import 'package:printloan/widgets/reservation_card.dart';
import 'package:printloan/utils/app_theme.dart';
import 'package:printloan/utils/date_helpers.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadReservations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReservations() async {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      await context.read<ReservationsProvider>().loadUserReservations(auth.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reservationsProvider = context.watch<ReservationsProvider>();
    final reservations = reservationsProvider.userReservations;

    final activeReservations = reservations
        .where((r) => r.status == ReservationStatus.activa || r.status == ReservationStatus.pendiente)
        .toList();
    final completedReservations = reservations
        .where((r) => r.status == ReservationStatus.completada)
        .toList();
    final cancelledReservations = reservations
        .where((r) => r.status == ReservationStatus.cancelada)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Reservas'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryOrange,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'Activas (${activeReservations.length})'),
            Tab(text: 'Completadas (${completedReservations.length})'),
            Tab(text: 'Canceladas (${cancelledReservations.length})'),
          ],
        ),
      ),
      body: reservationsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildReservationsList(activeReservations, true),
                _buildReservationsList(completedReservations, false),
                _buildReservationsList(cancelledReservations, false),
              ],
            ),
    );
  }

  Widget _buildReservationsList(List<Reservation> reservations, bool showActions) {
    if (reservations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No hay reservas',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReservations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reservations.length,
        itemBuilder: (context, index) {
          final reservation = reservations[index];
          return ReservationCard(
            reservation: reservation,
            onTap: () => _showReservationDetails(reservation, showActions),
          );
        },
      ),
    );
  }

  void _showReservationDetails(Reservation reservation, bool showActions) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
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
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusBadge(reservation.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                reservation.machineName,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),
              Text(
                reservation.projectDescription,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const Divider(height: 32),
              _buildDetailRow('Fecha inicio', DateHelpers.formatDateTime(reservation.startDate)),
              _buildDetailRow('Fecha fin', DateHelpers.formatDateTime(reservation.endDate)),
              _buildDetailRow('Horas estimadas', '${reservation.estimatedHours} hrs'),
              if (reservation.actualHours != null)
                _buildDetailRow('Horas reales', '${reservation.actualHours!.toStringAsFixed(1)} hrs'),
              if (reservation.checkInTime != null)
                _buildDetailRow('Check-in', DateHelpers.formatDateTime(reservation.checkInTime!)),
              if (reservation.checkOutTime != null)
                _buildDetailRow('Check-out', DateHelpers.formatDateTime(reservation.checkOutTime!)),
              if (reservation.totalCost > 0)
                _buildDetailRow('Costo total', 'S/. ${reservation.totalCost.toStringAsFixed(2)}'),
              
              // Consumables used (HU-C1 - list of consumables)
              if (reservation.consumablesUsed.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Consumibles utilizados:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...reservation.consumablesUsed.map((c) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${c.name} (${c.quantity} ${c.unit})'),
                      Text('S/. ${c.totalCost.toStringAsFixed(2)}'),
                    ],
                  ),
                )),
              ],

              if (reservation.notes != null && reservation.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Notas:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(reservation.notes!),
              ],

              // Action buttons
              if (showActions) ...[
                const SizedBox(height: 24),
                if (reservation.canCheckIn)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _checkIn(reservation),
                      child: const Text('Hacer Check-in'),
                    ),
                  ),
                if (reservation.status == ReservationStatus.pendiente) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => _cancelReservation(reservation),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.errorRed,
                        side: const BorderSide(color: AppTheme.errorRed),
                      ),
                      child: const Text('Cancelar Reserva'),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Future<void> _checkIn(Reservation reservation) async {
    final success = await context.read<ReservationsProvider>().checkIn(reservation.id);
    
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Check-in realizado' : 'Error al hacer check-in'),
          backgroundColor: success ? AppTheme.successGreen : AppTheme.errorRed,
        ),
      );
      _loadReservations();
    }
  }

  Future<void> _cancelReservation(Reservation reservation) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Reserva'),
        content: const Text('¿Estás seguro de cancelar esta reserva?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<ReservationsProvider>().cancelReservation(reservation.id);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Reserva cancelada' : 'Error al cancelar'),
          backgroundColor: success ? AppTheme.successGreen : AppTheme.errorRed,
        ),
      );
      _loadReservations();
    }
  }
}
