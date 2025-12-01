import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/utils/app_theme.dart';
import 'package:printloan/utils/date_helpers.dart';

// HU-E3: Admin bloquear máquina por falla crítica
// RF5: Roles técnicos/usuarios/admin
class ManageMachinesScreen extends StatefulWidget {
  const ManageMachinesScreen({super.key});

  @override
  State<ManageMachinesScreen> createState() => _ManageMachinesScreenState();
}

class _ManageMachinesScreenState extends State<ManageMachinesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MachinesProvider>().loadMachines();
  }

  @override
  Widget build(BuildContext context) {
    final machinesProvider = context.watch<MachinesProvider>();
    final machines = machinesProvider.machines;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Máquinas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddMachineDialog(),
          ),
        ],
      ),
      body: machinesProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : machines.isEmpty
              ? const Center(child: Text('No hay máquinas'))
              : RefreshIndicator(
                  onRefresh: () => machinesProvider.loadMachines(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: machines.length,
                    itemBuilder: (context, index) {
                      return _buildMachineCard(machines[index]);
                    },
                  ),
                ),
    );
  }

  Widget _buildMachineCard(Machine machine) {
    Color statusColor;
    switch (machine.status) {
      case MachineStatus.disponible:
        statusColor = AppTheme.successGreen;
        break;
      case MachineStatus.reservada:
        statusColor = AppTheme.warningAmber;
        break;
      case MachineStatus.enUso:
        statusColor = AppTheme.infoBlue;
        break;
      case MachineStatus.mantenimiento:
        statusColor = AppTheme.warningAmber;
        break;
      case MachineStatus.bloqueada:
        statusColor = AppTheme.errorRed;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showMachineDetails(machine),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: machine.isBlocked
                          ? AppTheme.errorRed.withOpacity(0.1)
                          : AppTheme.primaryOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      machine.isBlocked ? Icons.block : Icons.print,
                      color: machine.isBlocked ? AppTheme.errorRed : AppTheme.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          machine.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          machine.typeDisplayName,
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
                      machine.statusDisplayName,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Modelo: ${machine.model}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  Text(
                    'S/. ${machine.hourlyRate.toStringAsFixed(2)}/hr',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Maintenance progress
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: machine.maintenanceProgress,
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation(
                          machine.needsMaintenance ? AppTheme.errorRed : AppTheme.successGreen,
                        ),
                        minHeight: 4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${machine.hoursUntilMaintenance.toStringAsFixed(0)}h',
                    style: TextStyle(
                      fontSize: 12,
                      color: machine.needsMaintenance ? AppTheme.errorRed : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              if (machine.isBlocked && machine.blockReason != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, size: 16, color: AppTheme.errorRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          machine.blockReason!,
                          style: const TextStyle(color: AppTheme.errorRed, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showMachineDetails(Machine machine) {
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
                      machine.name,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (machine.isBlocked)
                    const Icon(Icons.block, color: AppTheme.errorRed, size: 28),
                ],
              ),
              Text(machine.typeDisplayName, style: TextStyle(color: Colors.grey[600])),
              const Divider(height: 32),
              _buildDetailRow('Modelo', machine.model),
              _buildDetailRow('N° Serie', machine.serialNumber),
              _buildDetailRow('Ubicación', machine.location ?? 'N/A'),
              _buildDetailRow('Tarifa', 'S/. ${machine.hourlyRate.toStringAsFixed(2)}/hr'),
              _buildDetailRow('Horas totales', '${machine.totalHoursUsed.toStringAsFixed(1)} hrs'),
              _buildDetailRow('Horas hasta manten.', '${machine.hoursUntilMaintenance.toStringAsFixed(1)} hrs'),
              _buildDetailRow('Último manten.', DateHelpers.formatDate(machine.lastMaintenanceDate)),
              const SizedBox(height: 16),
              const Text('Descripción:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(machine.description),
              const SizedBox(height: 16),
              const Text('Consumibles:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: machine.requiredConsumables.map((c) {
                  return Chip(label: Text(c));
                }).toList(),
              ),
              const SizedBox(height: 24),
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showEditMachineDialog(machine);
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: machine.isBlocked
                        ? ElevatedButton.icon(
                            onPressed: () async {
                              Navigator.pop(context);
                              await context.read<MachinesProvider>().unblockMachine(machine.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Máquina desbloqueada'),
                                  backgroundColor: AppTheme.successGreen,
                                ),
                              );
                            },
                            icon: const Icon(Icons.lock_open),
                            label: const Text('Desbloquear'),
                          )
                        : ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _showBlockMachineDialog(machine);
                            },
                            icon: const Icon(Icons.block),
                            label: const Text('Bloquear'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.errorRed,
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // HU-E3: Bloquear máquina por falla crítica
  void _showBlockMachineDialog(Machine machine) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bloquear Máquina'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Bloquear ${machine.name}?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motivo del bloqueo',
                hintText: 'Ej: Falla crítica en el sistema...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa un motivo')),
                );
                return;
              }

              Navigator.pop(context);
              await context.read<MachinesProvider>().blockMachine(
                machine.id,
                reasonController.text,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Máquina bloqueada'),
                  backgroundColor: AppTheme.errorRed,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Bloquear'),
          ),
        ],
      ),
    );
  }

  void _showAddMachineDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final modelController = TextEditingController();
    final serialController = TextEditingController();
    final rateController = TextEditingController();
    final locationController = TextEditingController();
    MachineType selectedType = MachineType.impresora;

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
                const Text('Nueva Máquina', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<MachineType>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Tipo'),
                  items: MachineType.values.map((t) {
                    return DropdownMenuItem(value: t, child: Text(_getTypeName(t)));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) setModalState(() => selectedType = value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: modelController,
                        decoration: const InputDecoration(labelText: 'Modelo'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: serialController,
                        decoration: const InputDecoration(labelText: 'N° Serie'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: rateController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Tarifa/hora',
                          prefixText: 'S/. ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: locationController,
                        decoration: const InputDecoration(labelText: 'Ubicación'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final machine = Machine(
                        id: '',
                        name: nameController.text,
                        description: descController.text,
                        type: selectedType,
                        model: modelController.text,
                        serialNumber: serialController.text,
                        status: MachineStatus.disponible,
                        hourlyRate: double.tryParse(rateController.text) ?? 0,
                        requiredConsumables: ['Tinta', 'Papel'],
                        location: locationController.text,
                        lastMaintenanceDate: DateTime.now(),
                        createdAt: DateTime.now(),
                      );

                      await context.read<MachinesProvider>().addMachine(machine);
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Máquina agregada'),
                            backgroundColor: AppTheme.successGreen,
                          ),
                        );
                      }
                    },
                    child: const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditMachineDialog(Machine machine) {
    // Similar to add but with pre-filled values
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Función de edición en desarrollo')),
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

  String _getTypeName(MachineType type) {
    switch (type) {
      case MachineType.impresora:
        return 'Impresora Industrial';
      case MachineType.tipografia:
        return 'Tipografía';
      case MachineType.plotter:
        return 'Plotter';
      case MachineType.cortadora:
        return 'Cortadora';
      case MachineType.grabadora:
        return 'Grabadora';
    }
  }
}
