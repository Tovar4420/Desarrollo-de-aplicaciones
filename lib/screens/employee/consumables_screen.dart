import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printloan/providers/consumables_provider.dart';
import 'package:printloan/models/consumable_model.dart';
import 'package:printloan/utils/app_theme.dart';
import 'package:printloan/utils/date_helpers.dart';

// HU-E1: Técnico registrar consumibles entregados y reponer stock
class ConsumablesScreen extends StatefulWidget {
  const ConsumablesScreen({super.key});

  @override
  State<ConsumablesScreen> createState() => _ConsumablesScreenState();
}

class _ConsumablesScreenState extends State<ConsumablesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ConsumablesProvider>().loadConsumables();
  }

  @override
  Widget build(BuildContext context) {
    final consumablesProvider = context.watch<ConsumablesProvider>();
    final consumables = consumablesProvider.consumables;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Consumibles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddConsumableDialog(),
          ),
        ],
      ),
      body: consumablesProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : consumables.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: () => consumablesProvider.loadConsumables(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: consumables.length,
                    itemBuilder: (context, index) {
                      return _buildConsumableCard(consumables[index]);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No hay consumibles', style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildConsumableCard(Consumable consumable) {
    Color stockColor;
    if (consumable.isOutOfStock) {
      stockColor = AppTheme.errorRed;
    } else if (consumable.isLowStock) {
      stockColor = AppTheme.warningAmber;
    } else {
      stockColor = AppTheme.successGreen;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showConsumableDetails(consumable),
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
                      color: stockColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_getCategoryIcon(consumable.category), color: stockColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          consumable.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          consumable.categoryDisplayName,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${consumable.currentStock.toStringAsFixed(0)} ${consumable.unit}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: stockColor,
                        ),
                      ),
                      if (consumable.isLowStock || consumable.isOutOfStock)
                        Text(
                          consumable.isOutOfStock ? 'Sin stock' : 'Stock bajo',
                          style: TextStyle(color: stockColor, fontSize: 12),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Stock progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: consumable.stockPercentage,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation(stockColor),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mínimo: ${consumable.minimumStock.toStringAsFixed(0)} ${consumable.unit}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  Text(
                    'S/. ${consumable.unitCost.toStringAsFixed(2)}/${consumable.unit}',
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

  void _showConsumableDetails(Consumable consumable) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    consumable.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(consumable.description),
            const Divider(height: 24),
            _buildDetailRow('Categoría', consumable.categoryDisplayName),
            _buildDetailRow('Stock actual', '${consumable.currentStock} ${consumable.unit}'),
            _buildDetailRow('Stock mínimo', '${consumable.minimumStock} ${consumable.unit}'),
            _buildDetailRow('Costo unitario', 'S/. ${consumable.unitCost.toStringAsFixed(2)}'),
            _buildDetailRow('Último restock', DateHelpers.formatDate(consumable.lastRestockDate)),
            if (consumable.supplier != null)
              _buildDetailRow('Proveedor', consumable.supplier!),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showReduceStockDialog(consumable);
                    },
                    icon: const Icon(Icons.remove),
                    label: const Text('Entregar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorRed,
                      side: const BorderSide(color: AppTheme.errorRed),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showAddStockDialog(consumable);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Reponer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // HU-E1: Reponer stock
  void _showAddStockDialog(Consumable consumable) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reponer ${consumable.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Cantidad a agregar',
            suffixText: consumable.unit,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final qty = double.tryParse(controller.text) ?? 0;
              if (qty > 0) {
                await context.read<ConsumablesProvider>().addStock(consumable.id, qty);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Stock actualizado'),
                      backgroundColor: AppTheme.successGreen,
                    ),
                  );
                }
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  // HU-E1: Registrar consumibles entregados
  void _showReduceStockDialog(Consumable consumable) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Entregar ${consumable.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Cantidad a entregar',
            suffixText: consumable.unit,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final qty = double.tryParse(controller.text) ?? 0;
              if (qty > 0) {
                await context.read<ConsumablesProvider>().reduceStock(consumable.id, qty);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Entrega registrada'),
                      backgroundColor: AppTheme.successGreen,
                    ),
                  );
                }
              }
            },
            child: const Text('Entregar'),
          ),
        ],
      ),
    );
  }

  void _showAddConsumableDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final stockController = TextEditingController();
    final minStockController = TextEditingController();
    final costController = TextEditingController();
    final unitController = TextEditingController(text: 'unidad');
    ConsumableCategory selectedCategory = ConsumableCategory.otro;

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
                const Text('Nuevo Consumible', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ConsumableCategory>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: ConsumableCategory.values.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text(_getCategoryName(c)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setModalState(() => selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Stock inicial'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: unitController,
                        decoration: const InputDecoration(labelText: 'Unidad'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: minStockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Stock mínimo'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: costController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Costo unitario'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final consumable = Consumable(
                        id: '',
                        name: nameController.text,
                        description: descController.text,
                        category: selectedCategory,
                        unit: unitController.text,
                        currentStock: double.tryParse(stockController.text) ?? 0,
                        minimumStock: double.tryParse(minStockController.text) ?? 0,
                        unitCost: double.tryParse(costController.text) ?? 0,
                        compatibleMachines: [],
                        lastRestockDate: DateTime.now(),
                        createdAt: DateTime.now(),
                      );

                      await context.read<ConsumablesProvider>().addConsumable(consumable);
                      if (mounted) {
                        Navigator.pop(context);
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

  IconData _getCategoryIcon(ConsumableCategory category) {
    switch (category) {
      case ConsumableCategory.tinta:
        return Icons.format_color_fill;
      case ConsumableCategory.placa:
        return Icons.dashboard;
      case ConsumableCategory.papel:
        return Icons.description;
      case ConsumableCategory.toner:
        return Icons.print;
      case ConsumableCategory.otro:
        return Icons.inventory;
    }
  }

  String _getCategoryName(ConsumableCategory category) {
    switch (category) {
      case ConsumableCategory.tinta:
        return 'Tinta';
      case ConsumableCategory.placa:
        return 'Placa';
      case ConsumableCategory.papel:
        return 'Papel';
      case ConsumableCategory.toner:
        return 'Tóner';
      case ConsumableCategory.otro:
        return 'Otro';
    }
  }
}
