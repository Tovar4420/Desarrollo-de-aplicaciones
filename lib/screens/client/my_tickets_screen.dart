import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/auth_provider.dart';
import 'package:printloan/providers/tickets_provider.dart';
import 'package:printloan/providers/machines_provider.dart';
import 'package:printloan/models/ticket_model.dart';
import 'package:printloan/models/machine_model.dart';
import 'package:printloan/utils/app_theme.dart';
import 'package:printloan/utils/date_helpers.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    if (auth.user != null) {
      await context.read<TicketsProvider>().loadUserTickets(auth.user!.id);
    }
    await context.read<MachinesProvider>().loadMachines();
  }

  @override
  Widget build(BuildContext context) {
    final ticketsProvider = context.watch<TicketsProvider>();
    final tickets = ticketsProvider.userTickets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tickets'),
      ),
      body: ticketsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tickets.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      return _buildTicketCard(tickets[index]);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTicketDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Ticket'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.support_agent, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No tienes tickets',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea un ticket para reportar problemas',
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(Ticket ticket) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showTicketDetails(ticket),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildPriorityIcon(ticket.priority),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          ticket.machineName,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(ticket.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                ticket.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateHelpers.timeAgo(ticket.createdAt),
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  if (ticket.comments.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.comment, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${ticket.comments.length}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityIcon(TicketPriority priority) {
    Color color;
    IconData icon;
    switch (priority) {
      case TicketPriority.baja:
        color = AppTheme.successGreen;
        icon = Icons.arrow_downward;
        break;
      case TicketPriority.media:
        color = AppTheme.warningAmber;
        icon = Icons.remove;
        break;
      case TicketPriority.alta:
        color = AppTheme.primaryOrange;
        icon = Icons.arrow_upward;
        break;
      case TicketPriority.critica:
        color = AppTheme.errorRed;
        icon = Icons.priority_high;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildStatusBadge(TicketStatus status) {
    Color color;
    switch (status) {
      case TicketStatus.abierto:
        color = AppTheme.warningAmber;
        break;
      case TicketStatus.enProgreso:
        color = AppTheme.infoBlue;
        break;
      case TicketStatus.resuelto:
        color = AppTheme.successGreen;
        break;
      case TicketStatus.cerrado:
        color = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getStatusDisplayName(status),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  void _showTicketDetails(Ticket ticket) {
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
                  _buildPriorityIcon(ticket.priority),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      ticket.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusBadge(ticket.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(ticket.machineName, style: TextStyle(color: Colors.grey[600])),
              const Divider(height: 32),
              const Text('Descripción:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(ticket.description),
              const SizedBox(height: 16),
              _buildDetailRow('Tipo', ticket.typeDisplayName),
              _buildDetailRow('Prioridad', ticket.priorityDisplayName),
              _buildDetailRow('Creado', DateHelpers.formatDateTime(ticket.createdAt)),
              if (ticket.assignedToName != null)
                _buildDetailRow('Asignado a', ticket.assignedToName!),
              if (ticket.resolution != null) ...[
                const SizedBox(height: 16),
                const Text('Resolución:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(ticket.resolution!),
                ),
              ],
              if (ticket.comments.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text('Comentarios:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...ticket.comments.map((comment) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            comment.userName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            DateHelpers.timeAgo(comment.createdAt),
                            style: TextStyle(color: Colors.grey[500], fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(comment.content),
                    ],
                  ),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // HU-C3: Reportar problemas y solicitar mantenimiento
  void _showCreateTicketDialog() {
    final machines = context.read<MachinesProvider>().machines;
    final auth = context.read<AuthProvider>();
    
    if (auth.user == null) return;

    Machine? selectedMachine;
    TicketType selectedType = TicketType.fallo;
    TicketPriority selectedPriority = TicketPriority.media;
    final titleController = TextEditingController();
    final descController = TextEditingController();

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
                  'Crear Ticket',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                // Machine selector
                DropdownButtonFormField<Machine>(
                  value: selectedMachine,
                  decoration: const InputDecoration(
                    labelText: 'Máquina',
                    prefixIcon: Icon(Icons.print),
                  ),
                  items: machines.map((m) {
                    return DropdownMenuItem(value: m, child: Text(m.name));
                  }).toList(),
                  onChanged: (value) {
                    setModalState(() => selectedMachine = value);
                  },
                ),
                const SizedBox(height: 16),
                // Title
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 16),
                // Description
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descripción del problema',
                    prefixIcon: Icon(Icons.description),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                // Type selector
                DropdownButtonFormField<TicketType>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: TicketType.values.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Text(_getTypeDisplayName(t)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setModalState(() => selectedType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                // Priority selector
                DropdownButtonFormField<TicketPriority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Prioridad',
                    prefixIcon: Icon(Icons.flag),
                  ),
                  items: TicketPriority.values.map((p) {
                    return DropdownMenuItem(
                      value: p,
                      child: Text(_getPriorityDisplayName(p)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setModalState(() => selectedPriority = value);
                    }
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (selectedMachine == null ||
                          titleController.text.isEmpty ||
                          descController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Completa todos los campos')),
                        );
                        return;
                      }

                      final success = await context.read<TicketsProvider>().createTicket(
                        machineId: selectedMachine!.id,
                        machineName: selectedMachine!.name,
                        userId: auth.user!.id,
                        userName: auth.user!.name,
                        title: titleController.text,
                        description: descController.text,
                        type: selectedType,
                        priority: selectedPriority,
                      );

                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(success
                                ? 'Ticket creado exitosamente'
                                : 'Error al crear ticket'),
                            backgroundColor:
                                success ? AppTheme.successGreen : AppTheme.errorRed,
                          ),
                        );
                        _loadData();
                      }
                    },
                    child: const Text('Crear Ticket'),
                  ),
                ),
              ],
            ),
          ),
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

  String _getStatusDisplayName(TicketStatus status) {
    switch (status) {
      case TicketStatus.abierto:
        return 'Abierto';
      case TicketStatus.enProgreso:
        return 'En Progreso';
      case TicketStatus.resuelto:
        return 'Resuelto';
      case TicketStatus.cerrado:
        return 'Cerrado';
    }
  }

  String _getTypeDisplayName(TicketType type) {
    switch (type) {
      case TicketType.fallo:
        return 'Fallo';
      case TicketType.mantenimiento:
        return 'Mantenimiento';
      case TicketType.consulta:
        return 'Consulta';
      case TicketType.otro:
        return 'Otro';
    }
  }

  String _getPriorityDisplayName(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.baja:
        return 'Baja';
      case TicketPriority.media:
        return 'Media';
      case TicketPriority.alta:
        return 'Alta';
      case TicketPriority.critica:
        return 'Crítica';
    }
  }
}
