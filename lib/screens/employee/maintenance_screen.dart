import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/maintenance_provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/models/maintenance_model.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/utils/app_theme.dart';
import 'package:printloan/utils/date_helpers.dart';
import 'package:intl/intl.dart';

// HU-E2: Programar mantenimiento preventivo según horas de uso
// RF2: Registro de horas de uso y programación de mantenimiento
// RF3: Tickets de fallo y órdenes de reparación
class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await context.read<MaintenanceProvider>().loadAllMaintenance();
    await context.read<MachinesProvider>().loadMachines();
  }

  @override
  Widget build(BuildContext context) {
    final maintenanceProvider = context.watch<MaintenanceProvider>();
    final maintenanceList = maintenanceProvider.maintenanceList;

    final scheduled = maintenanceList.where((m) => m.isPending).toList();
    final inProgress = maintenanceList.where((m) => m.isInProgress).toList();
    final completed = maintenanceList.where((m) => m.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mantenimiento'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryOrange,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'Programados (${scheduled.length})'),
            Tab(text: 'En Progreso (${inProgress.length})'),
            Tab(text: 'Completados (${completed.length})'),
          ],
        ),
      ),
      body: maintenanceProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildMaintenanceList(scheduled, true),
                _buildMaintenanceList(inProgress, true),
                _buildMaintenanceList(completed, false),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleMaintenanceDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Programar'),
      ),
    );
  }

  Widget _buildMaintenanceList(List<Maintenance> list, bool showActions) {
    if (list.isEmpty) {
      return const Center(child: Text('No hay mantenimientos'));
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          return _buildMaintenanceCard(list[index], showActions);
        },
      ),
    );
  }

  Widget _buildMaintenanceCard(Maintenance maintenance, bool showActions) {
    Color statusColor;
    switch (maintenance.status) {
      case MaintenanceStatus.programado:
        statusColor = AppTheme.warningAmber;
        break;
      case MaintenanceStatus.enProgreso:
        statusColor = AppTheme.infoBlue;
        break;
      case MaintenanceStatus.completado:
        statusColor = AppTheme.successGreen;
        break;
      case MaintenanceStatus.cancelado:
        statusColor = AppTheme.errorRed;
        break;
    }

    Color typeColor;
    IconData typeIcon;
    switch (maintenance.type) {
      case MaintenanceType.preventivo:
        typeColor = AppTheme.infoBlue;
        typeIcon = Icons.schedule;
        break;
      case MaintenanceType.correctivo:
        typeColor = AppTheme.warningAmber;
        typeIcon = Icons.build;
        break;
      case MaintenanceType.emergencia:
        typeColor = AppTheme.errorRed;
        typeIcon = Icons.warning;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showMaintenanceDetails(maintenance, showActions),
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
                      color: typeColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(typeIcon, color: typeColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          maintenance.machineName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          maintenance.typeDisplayName,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      maintenance.statusDisplayName,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                maintenance.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    DateHelpers.formatDate(maintenance.scheduledDate),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const Spacer(),
                  const Icon(Icons.timer, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${maintenance.estimatedHours} hrs',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              if (maintenance.technicianName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      maintenance.technicianName!,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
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

  void _showMaintenanceDetails(Maintenance maintenance, bool showActions) {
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
              Text(
                maintenance.machineName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Mantenimiento ${maintenance.typeDisplayName}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const Divider(height: 32),
              _buildDetailRow('Estado', maintenance.statusDisplayName),
              _buildDetailRow('Fecha programada', DateHelpers.formatDate(maintenance.scheduledDate)),
              _buildDetailRow('Horas estimadas', '${maintenance.estimatedHours} hrs'),
              _buildDetailRow('Horas de máquina', '${maintenance.hoursAtMaintenance} hrs'),
              if (maintenance.technicianName != null)
                _buildDetailRow('Técnico', maintenance.technicianName!),
              if (maintenance.startDate != null)
                _buildDetailRow('Fecha inicio', DateHelpers.formatDateTime(maintenance.startDate!)),
              if (maintenance.completedDate != null)
                _buildDetailRow('Fecha fin', DateHelpers.formatDateTime(maintenance.completedDate!)),
              if (maintenance.actualHours != null)
                _buildDetailRow('Horas reales', '${maintenance.actualHours!.toStringAsFixed(1)} hrs'),
              if (maintenance.cost != null)
                _buildDetailRow('Costo', 'S/. ${maintenance.cost!.toStringAsFixed(2)}'),
              const SizedBox(height: 16),
              const Text('Descripción:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(maintenance.description),
              if (maintenance.partsReplaced.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Partes reemplazadas:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: maintenance.partsReplaced.map((part) {
                    return Chip(label: Text(part));
                  }).toList(),
                ),
              ],
              if (maintenance.notes != null) ...[
                const SizedBox(height: 16),
                const Text('Notas:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(maintenance.notes!),
              ],
              
              // Action buttons
              if (showActions) ...[
                const SizedBox(height: 24),
                if (maintenance.isPending)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        await context.read<MaintenanceProvider>().startMaintenance(
                          maintenance.id,
                          maintenance.machineId,
                        );
                        _loadData();
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Iniciar Mantenimiento'),
                    ),
                  ),
                if (maintenance.isInProgress)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showCompleteMaintenanceDialog(maintenance);
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Completar Mantenimiento'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // HU-E2: Programar mantenimiento preventivo según horas de uso
  void _showScheduleMaintenanceDialog() {
    final machines = context.read<MachinesProvider>().machines;
    Machine? selectedMachine;
    MaintenanceType selectedType = MaintenanceType.preventivo;
    final descController = TextEditingController();
    final hoursController = TextEditingController(text: '2');
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Programar Mantenimiento',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<Machine>(
                  value: selectedMachine,
                  decoration: const InputDecoration(
                    labelText: 'Máquina',
                    prefixIcon: Icon(Icons.print),
                  ),
                  items: machines.map((m) {
                    return DropdownMenuItem(
                      value: m,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(m.name),
                          Text(
                            '${m.totalHoursUsed.toStringAsFixed(0)} hrs usadas',
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setModalState(() => selectedMachine = value);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<MaintenanceType>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: MaintenanceType.values.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Text(_getTypeName(t)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setModalState(() => selectedType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    prefixIcon: Icon(Icons.description),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null) {
                            setModalState(() => selectedDate = date);
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: hoursController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Horas est.',
                          suffixText: 'hrs',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (selectedMachine == null || descController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Completa todos los campos')),
                        );
                        return;
                      }

                      await context.read<MaintenanceProvider>().scheduleMaintenance(
                        machineId: selectedMachine!.id,
                        machineName: selectedMachine!.name,
                        type: selectedType,
                        description: descController.text,
                        scheduledDate: selectedDate,
                        estimatedHours: double.tryParse(hoursController.text) ?? 2,
                        hoursAtMaintenance: selectedMachine!.totalHoursUsed,
                      );

                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Mantenimiento programado'),
                            backgroundColor: AppTheme.successGreen,
                          ),
                        );
                        _loadData();
                      }
                    },
                    child: const Text('Programar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCompleteMaintenanceDialog(Maintenance maintenance) {
    final hoursController = TextEditingController();
    final notesController = TextEditingController();
    final costController = TextEditingController();
    final partsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Completar Mantenimiento'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: hoursController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Horas reales',
                  suffixText: 'hrs',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Costo',
                  prefixText: 'S/. ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: partsController,
                decoration: const InputDecoration(
                  labelText: 'Partes reemplazadas (separadas por coma)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notas',
                ),
              ),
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
              final parts = partsController.text.isNotEmpty
                  ? partsController.text.split(',').map((p) => p.trim()).toList()
                  : <String>[];

              await context.read<MaintenanceProvider>().completeMaintenance(
                maintenanceId: maintenance.id,
                machineId: maintenance.machineId,
                actualHours: double.tryParse(hoursController.text) ?? 0,
                partsReplaced: parts,
                notes: notesController.text.isEmpty ? null : notesController.text,
                cost: double.tryParse(costController.text),
              );

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mantenimiento completado'),
                    backgroundColor: AppTheme.successGreen,
                  ),
                );
                _loadData();
              }
            },
            child: const Text('Completar'),
          ),
        ],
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

  String _getTypeName(MaintenanceType type) {
    switch (type) {
      case MaintenanceType.preventivo:
        return 'Preventivo';
      case MaintenanceType.correctivo:
        return 'Correctivo';
      case MaintenanceType.emergencia:
        return 'Emergencia';
    }
  }
}
