import 'package:flutter/material.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/utils/app_theme.dart';

class MachineCard extends StatelessWidget {
  final Machine machine;
  final VoidCallback onTap;

  const MachineCard({
    super.key,
    required this.machine,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: machine.isBlocked
                      ? AppTheme.errorRed.withOpacity(0.1)
                      : AppTheme.primaryOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  machine.isBlocked ? Icons.block : _getTypeIcon(machine.type),
                  color: machine.isBlocked ? AppTheme.errorRed : AppTheme.primaryOrange,
                  size: 28,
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
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      machine.typeDisplayName,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          machine.location ?? 'Sin ubicación',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'S/. ${machine.hourlyRate.toStringAsFixed(2)}/hr',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryOrange,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      machine.statusDisplayName,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  if (machine.needsMaintenance) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.warningAmber.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning,
                        color: AppTheme.warningAmber,
                        size: 16,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(MachineType type) {
    switch (type) {
      case MachineType.impresora:
        return Icons.print;
      case MachineType.tipografia:
        return Icons.text_fields;
      case MachineType.plotter:
        return Icons.grid_on;
      case MachineType.cortadora:
        return Icons.content_cut;
      case MachineType.grabadora:
        return Icons.album;
    }
  }
}
