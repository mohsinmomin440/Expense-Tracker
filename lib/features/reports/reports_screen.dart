import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/export_helper.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/app_snackbars.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  TransactionType? _filterType;
  CategoryModel? _selectedCategory;
  bool _isExporting = false;

  void _export(String format) async {
    setState(() => _isExporting = true);

    try {
      final allTransactions = ref.read(transactionProvider);
      final settings = ref.read(settingsProvider);

      // Apply export filters
      final filtered = allTransactions.where((tx) {
        // Month filter
        if (tx.date.year != _selectedMonth.year || tx.date.month != _selectedMonth.month) {
          return false;
        }
        // Type filter
        if (_filterType != null && tx.type != _filterType) {
          return false;
        }
        // Category filter
        if (_selectedCategory != null && tx.categoryId != _selectedCategory!.id) {
          return false;
        }
        return true;
      }).toList();

      if (filtered.isEmpty) {
        AppSnackbars.showError(context, 'No transactions found matching the selected criteria.');
        setState(() => _isExporting = false);
        return;
      }

      final filterSummary =
          '${AppDateFormatter.formatMonthYear(_selectedMonth)} • ${_filterType != null ? _filterType!.name.toUpperCase() : "ALL"} • ${_selectedCategory != null ? _selectedCategory!.name : "ALL CATEGORIES"}';

      if (format == 'pdf') {
        await ExportHelper.exportToPdf(
          transactions: filtered,
          currencySymbol: settings.currencySymbol,
          currencyCode: settings.currencyCode,
          filterSummary: filterSummary,
        );
      } else {
        await ExportHelper.exportToCsv(
          transactions: filtered,
          currencySymbol: settings.currencySymbol,
          currencyCode: settings.currencyCode,
          title: 'ExpenseFlow_Report_${_selectedMonth.year}_${_selectedMonth.month}',
        );
      }

      if (mounted) {
        AppSnackbars.showSuccess(context, 'Report exported successfully!');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbars.showError(context, 'Failed to export report: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categories = ref.watch(categoryProvider);
    final allTransactions = ref.watch(transactionProvider);

    // Calculate matched records count
    final matchingCount = allTransactions.where((tx) {
      if (tx.date.year != _selectedMonth.year || tx.date.month != _selectedMonth.month) return false;
      if (_filterType != null && tx.type != _filterType) return false;
      if (_selectedCategory != null && tx.categoryId != _selectedCategory!.id) return false;
      return true;
    }).length;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Reports & Statements', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF172554), Color(0xFF1E3A8A)],
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.description_rounded, color: Colors.white, size: 24),
                      SizedBox(width: 10),
                      Text(
                        'Audit & Export Center',
                        style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Generate comprehensive, audit-ready financial statements in formatted PDF or CSV spreadsheets.',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Export Filter Parameters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),

            // Month Selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Statement Period', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () {
                          setState(() {
                            _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
                          });
                        },
                      ),
                      Text(
                        AppDateFormatter.formatMonthYear(_selectedMonth),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () {
                          setState(() {
                            _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Type Filter
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Transaction Scope', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All Activity'),
                        selected: _filterType == null,
                        onSelected: (val) => setState(() => _filterType = null),
                      ),
                      ChoiceChip(
                        label: const Text('Expenses Only'),
                        selected: _filterType == TransactionType.expense,
                        onSelected: (val) => setState(() => _filterType = TransactionType.expense),
                      ),
                      ChoiceChip(
                        label: const Text('Income Only'),
                        selected: _filterType == TransactionType.income,
                        onSelected: (val) => setState(() => _filterType = TransactionType.income),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Category Filter
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Category Filter (Optional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<CategoryModel?>(
                    initialValue: _selectedCategory,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Categories')),
                      ...categories.map((c) => DropdownMenuItem(value: c, child: Text(c.name))),
                    ],
                    onChanged: (val) => setState(() => _selectedCategory = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Match Summary
            Center(
              child: Text(
                'Found $matchingCount matching transactions for export',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Export Actions
            if (_isExporting)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => _export('csv'),
                        icon: const Icon(Icons.table_chart_rounded, size: 20),
                        label: const Text('Export CSV', style: TextStyle(fontWeight: FontWeight.w700)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () => _export('pdf'),
                        icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
                        label: const Text('Export PDF', style: TextStyle(fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? AppColors.secondaryLight : AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
