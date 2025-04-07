import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../models/transaction.dart';
import '../extensions/date_extensions.dart';

class PdfExporter {
  static Future<void> export(
    List<Transaction> transactions, {
    String title = 'Transactions',
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'SpendBook — $title',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Exported on ${DateTime.now().toDisplayString()}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
            ),
            pw.Divider(thickness: 1, color: PdfColors.grey300),
            pw.SizedBox(height: 8),
          ],
        ),
        build: (context) => [
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Type', 'Category', 'Amount', 'Note'],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.grey200),
            cellHeight: 28,
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.center,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerLeft,
            },
            data: transactions
                .map((t) => [
                      t.date.toDisplayString(),
                      t.type.toUpperCase(),
                      t.categoryName ?? 'Uncategorized',
                      '\$${t.amount.toStringAsFixed(2)}',
                      t.note ?? '',
                    ])
                .toList(),
          ),
          pw.SizedBox(height: 16),
          _buildSummary(transactions),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'spendbook_transactions.pdf',
    );
  }

  static pw.Widget _buildSummary(List<Transaction> transactions) {
    final credits =
        transactions.where((t) => t.isCredit).fold(0.0, (s, t) => s + t.amount);
    final debits =
        transactions.where((t) => t.isDebit).fold(0.0, (s, t) => s + t.amount);
    final net = credits - debits;

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('Credits', credits, PdfColors.green700),
          _summaryItem('Debits', debits, PdfColors.red700),
          _summaryItem('Net', net, net >= 0 ? PdfColors.green700 : PdfColors.red700),
        ],
      ),
    );
  }

  static pw.Widget _summaryItem(String label, double amount, PdfColor color) =>
      pw.Column(
        children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey600)),
          pw.SizedBox(height: 2),
          pw.Text(
            '\$${amount.toStringAsFixed(2)}',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      );
}
