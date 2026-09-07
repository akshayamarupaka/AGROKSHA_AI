import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/supabase_service.dart';
import '../services/supabase_auth_service.dart';

class ExpenseTrackerScreen extends StatefulWidget {
  const ExpenseTrackerScreen({super.key});

  @override
  State<ExpenseTrackerScreen> createState() => _ExpenseTrackerScreenState();
}

class _ExpenseTrackerScreenState extends State<ExpenseTrackerScreen> {
  static const String _cacheKey = 'agroksha_expenses_cache_v1';
  final List<Map<String, dynamic>> _expenses = [];
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  String _selectedCategory = 'Seeds';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final Map<String, Map<String, dynamic>> _categoryData = {
    'Seeds': {'icon': Icons.grass_rounded, 'color': Colors.green},
    'Fertilizer': {'icon': Icons.science_rounded, 'color': Colors.blue},
    'Pesticides': {'icon': Icons.pest_control_rounded, 'color': Colors.redAccent},
    'Labor': {'icon': Icons.engineering_rounded, 'color': Colors.orange},
    'Machinery': {'icon': Icons.agriculture_rounded, 'color': Colors.brown},
    'Irrigation': {'icon': Icons.water_drop_rounded, 'color': Colors.teal},
    'Transport': {'icon': Icons.local_shipping_rounded, 'color': Colors.indigo},
    'Other': {'icon': Icons.receipt_rounded, 'color': Colors.grey},
  };

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);

    // 1. Load local cache first for instant UI display
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString(_cacheKey);
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(cachedStr);
        final cachedList = decoded.map((e) {
          final item = Map<String, dynamic>.from(e as Map);
          final cat = item['category']?.toString() ?? 'Other';
          final meta = _categoryData[cat] ?? _categoryData['Other']!;
          return {
            'id': item['id']?.toString() ?? 'exp_${DateTime.now().millisecondsSinceEpoch}',
            'category': cat,
            'amount': (item['amount'] as num?)?.toDouble() ?? 0.0,
            'date': DateTime.tryParse(item['date']?.toString() ?? '') ?? DateTime.now(),
            'notes': item['notes']?.toString() ?? '',
            'icon': meta['icon'],
            'color': meta['color'],
          };
        }).toList();

        if (mounted && cachedList.isNotEmpty) {
          setState(() {
            _expenses.clear();
            _expenses.addAll(cachedList);
          });
        }
      }
    } catch (e) {
      debugPrint('[EXPENSES] Cache load error: $e');
    }

    // 2. Fetch from Supabase if user is authenticated
    try {
      final user = SupabaseAuthService.currentUser;
      final userId = user?.id ?? 'guest_user';
      final remoteData = await SupabaseService.instance.fetchExpenses(userId);
      if (remoteData.isNotEmpty) {
        final remoteList = remoteData.map((item) {
          final cat = item['category']?.toString() ?? 'Other';
          final meta = _categoryData[cat] ?? _categoryData['Other']!;
          return {
            'id': item['id']?.toString() ?? 'exp_${DateTime.now().millisecondsSinceEpoch}',
            'category': cat,
            'amount': (item['amount'] as num?)?.toDouble() ?? 0.0,
            'date': DateTime.tryParse(item['date']?.toString() ?? '') ?? DateTime.now(),
            'notes': item['notes']?.toString() ?? '',
            'icon': meta['icon'],
            'color': meta['color'],
          };
        }).toList();

        if (mounted) {
          setState(() {
            _expenses.clear();
            _expenses.addAll(remoteList);
          });
          await _saveToCache();
        }
      }
    } catch (e) {
      debugPrint('[EXPENSES] Supabase fetch error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serialized = _expenses.map((e) => {
        'id': e['id'],
        'category': e['category'],
        'amount': e['amount'],
        'date': (e['date'] as DateTime).toIso8601String(),
        'notes': e['notes'] ?? '',
      }).toList();
      await prefs.setString(_cacheKey, jsonEncode(serialized));
    } catch (e) {
      debugPrint('[EXPENSES] Cache save error: $e');
    }
  }

  Future<void> _syncToDb(Map<String, dynamic> item) async {
    try {
      final user = SupabaseAuthService.currentUser;
      final userId = user?.id ?? 'guest_user';
      final payload = {
        'id': item['id'],
        'category': item['category'],
        'amount': item['amount'],
        'date': (item['date'] as DateTime).toUtc().toIso8601String(),
        'notes': item['notes'] ?? '',
      };
      await SupabaseService.instance.saveExpense(userId, payload);
    } catch (e) {
      debugPrint('[EXPENSES] Remote sync error: $e');
    }
  }

  Future<void> _deleteFromDb(String id) async {
    try {
      final user = SupabaseAuthService.currentUser;
      final userId = user?.id ?? 'guest_user';
      await SupabaseService.instance.deleteExpense(userId, id);
    } catch (e) {
      debugPrint('[EXPENSES] Remote delete error: $e');
    }
  }

  void _showAddExpenseModal() {
    _selectedCategory = 'Seeds';
    _amountController.clear();
    _notesController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 24,
                right: 24,
                top: 24,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Add New Expense', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(
                          _categoryData[_selectedCategory]!['icon'] as IconData,
                          color: _categoryData[_selectedCategory]!['color'] as Color,
                        ),
                      ),
                      items: _categoryData.keys.map((cat) {
                        return DropdownMenuItem(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => _selectedCategory = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Amount (INR)',
                        hintText: 'e.g. 2500',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.currency_rupee_rounded),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Enter amount';
                        if (double.tryParse(val.trim()) == null) return 'Enter valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'Notes / Description (Optional)',
                        hintText: 'e.g. 2 bags of DAP fertilizer',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.description_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            final newId = 'exp_${DateTime.now().millisecondsSinceEpoch}';
                            final parsedAmount = double.parse(_amountController.text.trim());
                            final notesText = _notesController.text.trim();
                            final meta = _categoryData[_selectedCategory] ?? _categoryData['Other']!;

                            final newExpense = {
                              'id': newId,
                              'category': _selectedCategory,
                              'amount': parsedAmount,
                              'date': DateTime.now(),
                              'notes': notesText,
                              'icon': meta['icon'],
                              'color': meta['color'],
                            };

                            setState(() {
                              _expenses.insert(0, newExpense);
                            });

                            Navigator.pop(context);

                            await _saveToCache();
                            await _syncToDb(newExpense);

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Expense logged and saved to database!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          }
                        },
                        child: const Text(
                          'Save Expense',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditModal(int index) {
    final current = _expenses[index];
    _selectedCategory = current['category'];
    _amountController.text = current['amount'].toString();
    _notesController.text = current['notes'] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 24,
                right: 24,
                top: 24,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Edit Expense', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(
                          _categoryData[_selectedCategory]!['icon'] as IconData,
                          color: _categoryData[_selectedCategory]!['color'] as Color,
                        ),
                      ),
                      items: _categoryData.keys.map((cat) {
                        return DropdownMenuItem(value: cat, child: Text(cat));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => _selectedCategory = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Amount (INR)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.currency_rupee_rounded),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Enter amount';
                        if (double.tryParse(val.trim()) == null) return 'Enter valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'Notes / Description',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.description_outlined),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            final parsedAmount = double.parse(_amountController.text.trim());
                            final notesText = _notesController.text.trim();
                            final meta = _categoryData[_selectedCategory] ?? _categoryData['Other']!;

                            final updatedExpense = {
                              'id': current['id'],
                              'category': _selectedCategory,
                              'amount': parsedAmount,
                              'date': current['date'],
                              'notes': notesText,
                              'icon': meta['icon'],
                              'color': meta['color'],
                            };

                            setState(() {
                              _expenses[index] = updatedExpense;
                            });

                            Navigator.pop(context);

                            await _saveToCache();
                            await _syncToDb(updatedExpense);

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Expense updated in database!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Update Expense', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double total = _expenses.fold(0.0, (sum, item) => sum + ((item['amount'] ?? 0.0) as num).toDouble());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Expense Tracker'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Sync from Database',
            onPressed: _loadExpenses,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Total Investment',
                  style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹ ${NumberFormat('#,##,###').format(total)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(minHeight: 3),
          Expanded(
            child: _expenses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_rounded, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text('No expenses logged yet.', style: TextStyle(color: Colors.grey.shade600)),
                        const SizedBox(height: 8),
                        Text('Tap + to log your first farming expense', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _expenses.length,
                    itemBuilder: (context, index) {
                      final item = _expenses[index];
                      final notes = item['notes']?.toString() ?? '';
                      return Dismissible(
                        key: ValueKey(item['id'] ?? index),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
                        ),
                        onDismissed: (_) async {
                          final removed = _expenses.removeAt(index);
                          setState(() {});
                          await _saveToCache();
                          if (removed['id'] != null) {
                            await _deleteFromDb(removed['id'].toString());
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Expense deleted'), backgroundColor: Colors.redAccent),
                            );
                          }
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          shadowColor: Colors.black12,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (item['color'] as Color? ?? Colors.grey).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(item['icon'] as IconData? ?? Icons.receipt_rounded, color: item['color'] as Color? ?? Colors.grey),
                            ),
                            title: Text(item['category'] as String? ?? 'Other', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(DateFormat('dd MMM yyyy').format(item['date'] as DateTime? ?? DateTime.now()), style: const TextStyle(fontSize: 12)),
                                  if (notes.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(notes, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontStyle: FontStyle.italic)),
                                  ],
                                ],
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '₹ ${NumberFormat('#,##,###').format(item['amount'] ?? 0.0)}',
                                  style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.redAccent, fontSize: 15),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _showEditModal(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.edit_rounded, color: Colors.blue, size: 18),
                                  ),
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
        onPressed: _showAddExpenseModal,
        label: const Text('Add Expense', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
