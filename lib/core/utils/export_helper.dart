import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/transaction_model.dart';
import 'currency_formatter.dart';
import 'date_formatter.dart';

class ExportHelper {
  ExportHelper._();

  /// Export transactions to CSV and trigger system share sheet
  static Future<void> exportToCsv({
    required List<TransactionModel> transactions,
    required String currencySymbol,
    required String currencyCode,
    String title = 'Financial_Report',
  }) async {
    final List<List<dynamic>> rows = [
      [
        'ID',
        'Date',
        'Time',
        'Type',
        'Category',
        'Account',
        'Payment Method',
        'Merchant / Note',
        'Income ($currencySymbol)',
        'Expense ($currencySymbol)',
        'Amount ($currencySymbol)'
      ],
    ];

    double totalIncome = 0;
    double totalExpense = 0;

    for (final tx in transactions) {
      final isIncome = tx.type == TransactionType.income;
      final isExpense = tx.type == TransactionType.expense;

      if (isIncome) totalIncome += tx.amount;
      if (isExpense) totalExpense += tx.amount;

      rows.add([
        tx.id,
        AppDateFormatter.formatDate(tx.date),
        AppDateFormatter.formatTime(tx.date),
        tx.type.name.toUpperCase(),
        tx.categoryName,
        tx.accountName,
        tx.paymentMethod,
        tx.note,
        isIncome ? tx.amount.toStringAsFixed(2) : '0.00',
        isExpense ? tx.amount.toStringAsFixed(2) : '0.00',
        tx.amount.toStringAsFixed(2),
      ]);
    }

    // Summary Rows
    rows.add([]);
    rows.add(['Summary', '', '', '', '', '', '', '', '', '', '']);
    rows.add(['Total Income', '', '', '', '', '', '', '', totalIncome.toStringAsFixed(2), '', '']);
    rows.add(['Total Expense', '', '', '', '', '', '', '', '', totalExpense.toStringAsFixed(2), '']);
    rows.add(['Net Balance', '', '', '', '', '', '', '', '', '', (totalIncome - totalExpense).toStringAsFixed(2)]);

    final String csvContent = rows
        .map((r) => r.map((c) => '"${c.toString().replaceAll('"', '""')}"').join(','))
        .join('\n');

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/${title}_${DateTime.now().millisecondsSinceEpoch}.csv');
    await file.writeAsString(csvContent);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: '$title ($currencySymbol)',
      ),
    );
  }

  /// Generate and share a styled PDF financial statement
  static Future<void> exportToPdf({
    required List<TransactionModel> transactions,
    required String currencySymbol,
    required String currencyCode,
    required String filterSummary,
  }) async {
    final pdf = pw.Document();

    double totalIncome = 0;
    double totalExpense = 0;
    for (final tx in transactions) {
      if (tx.type == TransactionType.income) totalIncome += tx.amount;
      if (tx.type == TransactionType.expense) totalExpense += tx.amount;
    }
    final netSavings = totalIncome - totalExpense;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'ExpenseFlow Financial Report',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFF172554),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Generated on: ${AppDateFormatter.formatDateTime(DateTime.now())}',
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      'Filter: $filterSummary',
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromInt(0xFF0F766E),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Text(
                    'OFFICIAL STATEMENT',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(thickness: 1, color: PdfColors.grey300),
            pw.SizedBox(height: 16),

            // Financial Summary Cards
            pw.Row(
              children: [
                pw.Expanded(
                  child: _buildPdfSummaryCard(
                    title: 'Total Income',
                    amount: CurrencyFormatter.format(totalIncome, symbol: currencySymbol, currencyCode: currencyCode),
                    color: PdfColor.fromInt(0xFF10B981),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: _buildPdfSummaryCard(
                    title: 'Total Expenses',
                    amount: CurrencyFormatter.format(totalExpense, symbol: currencySymbol, currencyCode: currencyCode),
                    color: PdfColor.fromInt(0xFFEF4444),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: _buildPdfSummaryCard(
                    title: 'Net Savings',
                    amount: CurrencyFormatter.format(netSavings, symbol: currencySymbol, currencyCode: currencyCode),
                    color: netSavings >= 0 ? PdfColor.fromInt(0xFF172554) : PdfColor.fromInt(0xFFEF4444),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Transactions Table
            pw.Text(
              'Transaction Details (${transactions.length} Records)',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromInt(0xFF172554),
              ),
            ),
            pw.SizedBox(height: 10),

            pw.TableHelper.fromTextArray(
              context: context,
              headers: ['Date', 'Category', 'Description', 'Method', 'Account', 'Type', 'Amount'],
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 9,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF172554),
              ),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5)),
              ),
              cellAlignment: pw.Alignment.centerLeft,
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              data: transactions.map((tx) {
                final isIncome = tx.type == TransactionType.income;
                return [
                  AppDateFormatter.formatDate(tx.date),
                  tx.categoryName,
                  tx.note.isEmpty ? '-' : tx.note,
                  tx.paymentMethod,
                  tx.accountName,
                  tx.type.name.toUpperCase(),
                  '${isIncome ? '+' : '-'}${CurrencyFormatter.format(tx.amount, symbol: currencySymbol, currencyCode: currencyCode)}',
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'ExpenseFlow_Report_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  static pw.Widget _buildPdfSummaryCard({
    required String title,
    required String amount,
    required PdfColor color,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            amount,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
