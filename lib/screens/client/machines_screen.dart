import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/providers/auth_provider.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/screens/client/create_reservation_screen.dart';
import 'package:printloan/widgets/machine_card.dart';
import 'package:printloan/utils/app_theme.dart';

class MachinesScreen extends StatefulWidget {
  const MachinesScreen({super.key});

  @override
  State<MachinesScreen> createState() => _MachinesScreenState();
}

class _MachinesScreenState extends State<MachinesScreen> {
  MachineType? _selectedType;
  MachineStatus? _selectedStatus;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<MachinesProvider>().loadMachines();
  }

  List<Machine> _filterMachines(List<Machine> machines) {
    return machines.where((m) {
      if (_selectedType != null && m.type != _selectedType) return false;
      if (_selectedStatus != null && m.status != _selectedStatus) return false;
      if (_searchQuery.isNotEmpty) {
        return m.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            m.model.toLowerCase().contains(_searchQuery.toLowerCase());
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final machinesProvider = context.watch<MachinesProvider>();
    final filteredMachines = _filterMachines(machinesProvider.machines);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Máquinas'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar máquinas...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'Tipo',
                  selected: _selectedType != null,
                  onTap: () => _showTypeFilter(),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Estado',
                  selected: _selectedStatus != null,
                  onTap: () => _showStatusFilter(),
                ),
                if (_selectedType != null || _selectedStatus != null) ...[
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('Limpiar'),
                    onPressed: () {
                      setState(() {
                        _selectedType = null;
                        _selectedStatus = null;
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Machines list
          Expanded(
            child: machinesProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredMachines.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.print_disabled,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No se encontraron máquinas',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => machinesProvider.loadMachines(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredMachines.length,
                          itemBuilder: (context, index) {
                            final machine = filteredMachines[index];
                            return MachineCard(
                              machine: machine,
                              onTap: () => _showMachineDetails(machine),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.primaryOrange.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryOrange,
    );
  }

  void _showTypeFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tipo de máquina',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...MachineType.values.map((type) {
              return ListTile(
                title: Text(_getTypeDisplayName(type)),
                trailing: _selectedType == type
                    ? const Icon(Icons.check, color: AppTheme.primaryOrange)
                    : null,
                onTap: () {
                  setState(() => _selectedType = type);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showStatusFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estado',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...MachineStatus.values.map((status) {
              return ListTile(
                title: Text(_getStatusDisplayName(status)),
                trailing: _selectedStatus == status
                    ? const Icon(Icons.check, color: AppTheme.primaryOrange)
                    : null,
                onTap: () {
                  setState(() => _selectedStatus = status);
                  Navigator.pop(context);
                },
              );
            }),
          ],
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
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.print,
                      color: AppTheme.primaryOrange,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          machine.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          machine.typeDisplayName,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(machine.status),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                machine.description,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 20),
              _buildDetailRow('Modelo', machine.model),
              _buildDetailRow('N° Serie', machine.serialNumber),
              _buildDetailRow('Ubicación', machine.location ?? 'N/A'),
              _buildDetailRow('Tarifa', 'S/. ${machine.hourlyRate.toStringAsFixed(2)}/hora'),
              _buildDetailRow('Horas de uso', '${machine.totalHoursUsed.toStringAsFixed(1)} hrs'),
              const SizedBox(height: 16),
              // Maintenance progress
              const Text(
                'Próximo mantenimiento:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: machine.maintenanceProgress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation(
                  machine.needsMaintenance ? AppTheme.errorRed : AppTheme.successGreen,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${machine.hoursUntilMaintenance.toStringAsFixed(0)} horas restantes',
                style: TextStyle(
                  fontSize: 12,
                  color: machine.needsMaintenance ? AppTheme.errorRed : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Consumibles necesarios:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: machine.requiredConsumables.map((c) {
                  return Chip(
                    label: Text(c),
                    backgroundColor: AppTheme.primaryOrange.withOpacity(0.1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              if (machine.isAvailable)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreateReservationScreen(machine: machine),
                        ),
                      );
                    },
                    child: const Text('Reservar Máquina'),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    machine.isBlocked
                        ? 'Máquina bloqueada: ${machine.blockReason}'
                        : 'Esta máquina no está disponible actualmente',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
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

  Widget _buildStatusBadge(MachineStatus status) {
    Color color;
    switch (status) {
      case MachineStatus.disponible:
        color = AppTheme.successGreen;
        break;
      case MachineStatus.reservada:
        color = AppTheme.warningAmber;
        break;
      case MachineStatus.enUso:
        color = AppTheme.infoBlue;
        break;
      case MachineStatus.mantenimiento:
        color = AppTheme.warningAmber;
        break;
      case MachineStatus.bloqueada:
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
        _getStatusDisplayName(status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  String _getTypeDisplayName(MachineType type) {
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

  String _getStatusDisplayName(MachineStatus status) {
    switch (status) {
      case MachineStatus.disponible:
        return 'Disponible';
      case MachineStatus.reservada:
        return 'Reservada';
      case MachineStatus.enUso:
        return 'En Uso';
      case MachineStatus.mantenimiento:
        return 'En Mantenimiento';
      case MachineStatus.bloqueada:
        return 'Bloqueada';
    }
  }
}
