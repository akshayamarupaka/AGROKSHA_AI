import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/supabase_service.dart';
import '../services/supabase_auth_service.dart';

class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  static const String _cacheKey = 'agroksha_stock_cache_v1';
  final List<Map<String, dynamic>> _inventory = [];
  bool _isLoading = false;

  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedUnit = 'Kg';
  String _selectedCategory = 'Seeds';
  IconData _selectedIcon = Icons.grass_rounded;
  Color _selectedColor = Colors.green;

  final List<String> _units = ['Kg', 'Bags', 'Liters', 'Quintals', 'Tons', 'Packets', 'Boxes'];
  final Map<String, Map<String, dynamic>> _iconOptions = {
    'Seeds': {'icon': Icons.grass_rounded, 'color': Colors.green},
    'Fertilizer': {'icon': Icons.science_rounded, 'color': Colors.blue},
    'Pesticide': {'icon': Icons.pest_control_rounded, 'color': Colors.redAccent},
    'Equipment': {'icon': Icons.agriculture_rounded, 'color': Colors.brown},
    'Other': {'icon': Icons.inventory_2_rounded, 'color': Colors.teal},
  };

  @override
  void initState() {
    super.initState();
    _loadInventory();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInventory() async {
    setState(() => _isLoading = true);

    // 1. Load local cache first for instant display
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString(_cacheKey);
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(cachedStr);
        final cachedList = decoded.map((e) {
          final item = Map<String, dynamic>.from(e as Map);
          final cat = item['category']?.toString() ?? 'Other';
          final meta = _iconOptions[cat] ?? _iconOptions['Other']!;
          return {
            'id': item['id']?.toString() ?? 'stock_${DateTime.now().millisecondsSinceEpoch}',
            'name': item['item_name']?.toString() ?? item['name']?.toString() ?? '',
            'category': cat,
            'quantity': (item['quantity'] as num?)?.toDouble() ?? 0.0,
            'unit': item['unit']?.toString() ?? 'Kg',
            'notes': item['notes']?.toString() ?? '',
            'icon': meta['icon'],
            'color': meta['color'],
          };
        }).toList();

        if (mounted && cachedList.isNotEmpty) {
          setState(() {
            _inventory.clear();
            _inventory.addAll(cachedList);
          });
        }
      }
    } catch (e) {
      debugPrint('[INVENTORY] Cache load error: $e');
    }

    // 2. Fetch from Supabase
    try {
      final user = SupabaseAuthService.currentUser;
      final userId = user?.id ?? 'guest_user';
      final remoteData = await SupabaseService.instance.fetchInventory(userId);
      if (remoteData.isNotEmpty) {
        final remoteList = remoteData.map((item) {
          final cat = item['category']?.toString() ?? 'Other';
          final meta = _iconOptions[cat] ?? _iconOptions['Other']!;
          return {
            'id': item['id']?.toString() ?? 'stock_${DateTime.now().millisecondsSinceEpoch}',
            'name': item['item_name']?.toString() ?? item['name']?.toString() ?? '',
            'category': cat,
            'quantity': (item['quantity'] as num?)?.toDouble() ?? 0.0,
            'unit': item['unit']?.toString() ?? 'Kg',
            'notes': item['notes']?.toString() ?? '',
            'icon': meta['icon'],
            'color': meta['color'],
          };
        }).toList();

        if (mounted) {
          setState(() {
            _inventory.clear();
            _inventory.addAll(remoteList);
          });
          await _saveToCache();
        }
      }
    } catch (e) {
      debugPrint('[INVENTORY] Supabase fetch error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serialized = _inventory.map((e) => {
        'id': e['id'],
        'item_name': e['name'],
        'category': e['category'],
        'quantity': e['quantity'],
        'unit': e['unit'],
        'notes': e['notes'] ?? '',
      }).toList();
      await prefs.setString(_cacheKey, jsonEncode(serialized));
    } catch (e) {
      debugPrint('[INVENTORY] Cache save error: $e');
    }
  }

  Future<void> _syncToDb(Map<String, dynamic> item) async {
    try {
      final user = SupabaseAuthService.currentUser;
      final userId = user?.id ?? 'guest_user';
      final payload = {
        'id': item['id'],
        'item_name': item['name'],
        'category': item['category'],
        'quantity': item['quantity'],
        'unit': item['unit'],
        'notes': item['notes'] ?? '',
      };
      await SupabaseService.instance.saveInventoryItem(userId, payload);
    } catch (e) {
      debugPrint('[INVENTORY] Remote sync error: $e');
    }
  }

  Future<void> _deleteFromDb(String id) async {
    try {
      final user = SupabaseAuthService.currentUser;
      final userId = user?.id ?? 'guest_user';
      await SupabaseService.instance.deleteInventoryItem(userId, id);
    } catch (e) {
      debugPrint('[INVENTORY] Remote delete error: $e');
    }
  }

  void _showStockModal({int? editIndex}) {
    final isEdit = editIndex != null;
    if (isEdit) {
      final item = _inventory[editIndex];
      _nameController.text = item['name'];
      _qtyController.text = item['quantity'].toString();
      _notesController.text = item['notes'] ?? '';
      _selectedUnit = item['unit'];
      _selectedCategory = item['category'] ?? 'Other';
      _selectedIcon = item['icon'];
      _selectedColor = item['color'];
    } else {
      _nameController.clear();
      _qtyController.clear();
      _notesController.clear();
      _selectedUnit = 'Kg';
      _selectedCategory = 'Seeds';
      _selectedIcon = Icons.grass_rounded;
      _selectedColor = Colors.green;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 28,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _selectedColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(isEdit ? Icons.edit_rounded : Icons.add_rounded, color: _selectedColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isEdit ? 'Edit Stock Item' : 'Add Stock Item',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Item Type', style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _iconOptions.entries.map((e) {
                  final selected = _selectedCategory == e.key;
                  return GestureDetector(
                    onTap: () => setModalState(() {
                      _selectedCategory = e.key;
                      _selectedIcon = e.value['icon'];
                      _selectedColor = e.value['color'];
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? e.value['color'].withOpacity(0.15) : Colors.grey.shade100,
                        border: Border.all(color: selected ? e.value['color'] : Colors.transparent, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(e.value['icon'], color: selected ? e.value['color'] : Colors.grey, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            e.key,
                            style: TextStyle(
                              fontSize: 12,
                              color: selected ? e.value['color'] : Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Item Name',
                  hintText: 'e.g. BPT Rice Seeds, Urea, etc.',
                  prefixIcon: Icon(_selectedIcon, color: _selectedColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: _selectedColor, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _qtyController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: const Icon(Icons.numbers_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: _selectedColor, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedUnit,
                      decoration: InputDecoration(
                        labelText: 'Unit',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: (v) => setModalState(() => _selectedUnit = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Storage Location / Batch Notes (Optional)',
                  hintText: 'e.g. Godown #2, Bought from Co-op',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  if (isEdit)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final nav = Navigator.of(context);
                          final messenger = ScaffoldMessenger.of(context);
                          final removed = _inventory.removeAt(editIndex);
                          setState(() {});
                          nav.pop();
                          await _saveToCache();
                          if (removed['id'] != null) {
                            await _deleteFromDb(removed['id'].toString());
                          }
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Item deleted'), backgroundColor: Colors.red),
                          );
                        },
                        icon: const Icon(Icons.delete_rounded, color: Colors.red),
                        label: const Text('Delete', style: TextStyle(color: Colors.red)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  if (isEdit) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final nav = Navigator.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        final name = _nameController.text.trim();
                        final qty = double.tryParse(_qtyController.text.trim());
                        if (name.isEmpty || qty == null) {
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Please fill all fields correctly')),
                          );
                          return;
                        }
                        final id = isEdit
                            ? _inventory[editIndex]['id']
                            : 'stock_${DateTime.now().millisecondsSinceEpoch}';
                        final newItem = {
                          'id': id,
                          'name': name,
                          'category': _selectedCategory,
                          'quantity': qty,
                          'unit': _selectedUnit,
                          'notes': _notesController.text.trim(),
                          'icon': _selectedIcon,
                          'color': _selectedColor,
                        };

                        setState(() {
                          if (isEdit) {
                            _inventory[editIndex] = newItem;
                          } else {
                            _inventory.insert(0, newItem);
                          }
                        });

                        nav.pop();

                        await _saveToCache();
                        await _syncToDb(newItem);

                        if (!mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(isEdit ? 'Stock updated in database!' : 'Stock item added to database!'),
                            backgroundColor: Colors.teal,
                          ),
                        );
                      },
                      icon: Icon(isEdit ? Icons.save_rounded : Icons.check_rounded),
                      label: Text(isEdit ? 'Update' : 'Save Item'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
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

  void _adjustQuantity(int index, double delta) async {
    final item = _inventory[index];
    final currentQty = (item['quantity'] as num).toDouble();
    final newQty = (currentQty + delta).clamp(0.0, 999999.0);
    setState(() {
      item['quantity'] = newQty;
    });
    await _saveToCache();
    await _syncToDb(item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Inventory & Stock'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Sync from Database',
            onPressed: _loadInventory,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            decoration: const BoxDecoration(
              color: Colors.teal,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryChip(label: 'Total Items', value: '${_inventory.length}', icon: Icons.inventory_2_rounded),
                _SummaryChip(
                  label: 'Low Stock',
                  value: '${_inventory.where((i) => ((i['quantity'] as num?)?.toDouble() ?? 0.0) < 10).length}',
                  icon: Icons.warning_amber_rounded,
                  color: Colors.amberAccent,
                ),
              ],
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(color: Colors.tealAccent, minHeight: 3),
          Expanded(
            child: _inventory.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 72, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text('No inventory items yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('Tap + to log seeds, fertilizers, pesticides in stock', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _inventory.length,
                    itemBuilder: (context, index) {
                      final item = _inventory[index];
                      final qty = (item['quantity'] as num?)?.toDouble() ?? 0.0;
                      final isLow = qty < 10;
                      final notes = item['notes']?.toString() ?? '';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        elevation: 2,
                        shadowColor: Colors.black12,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        child: InkWell(
                          onTap: () => _showStockModal(editIndex: index),
                          borderRadius: BorderRadius.circular(18),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: (item['color'] as Color? ?? Colors.teal).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(item['icon'] as IconData? ?? Icons.inventory_2_rounded, color: item['color'] as Color? ?? Colors.teal, size: 26),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['name'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text(
                                            '${qty % 1 == 0 ? qty.toInt() : qty} ${item['unit']}',
                                            style: TextStyle(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.w600),
                                          ),
                                          if (isLow) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(6)),
                                              child: Text('Low Stock', style: TextStyle(color: Colors.orange.shade800, fontSize: 10, fontWeight: FontWeight.bold)),
                                            ),
                                          ],
                                        ],
                                      ),
                                      if (notes.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(notes, style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontStyle: FontStyle.italic)),
                                      ],
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, size: 20, color: Colors.grey),
                                      onPressed: () => _adjustQuantity(index, -1),
                                      tooltip: 'Quick -1',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, size: 20, color: Colors.teal),
                                      onPressed: () => _adjustQuantity(index, 1),
                                      tooltip: 'Quick +1',
                                    ),
                                    const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showStockModal(),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Stock Item', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryChip({required this.label, required this.value, required this.icon, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color.withOpacity(0.85), size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22)),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
      ],
    );
  }
}
