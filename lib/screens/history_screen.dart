import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import '../utils/shared_prefs_helper.dart';

class HistoryData {
  final List<TransactionModel> transactions;
  final bool showPreview;

  HistoryData({required this.transactions, required this.showPreview});
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Future<HistoryData> _fetchHistoryData() async {
    final transactions = await DatabaseHelper.instance.getTransactions();
    final showPreview = await SharedPrefsHelper.getShowReceiptPreview();
    return HistoryData(transactions: transactions, showPreview: showPreview);
  }

  void _deleteTransaction(TransactionModel tx) async {
    if (tx.imagePath != null) {
      final file = File(tx.imagePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }

    await DatabaseHelper.instance.deleteTransaction(tx.id!);
    setState(() {});
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Transaksi dihapus')));
  }

  void _showTransactionDetail(TransactionModel tx) {
    final bool hasValidImage =
        tx.imagePath != null && File(tx.imagePath!).existsSync();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tx.category),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jenis: ${tx.type.toUpperCase()}'),
              Text('Tanggal: ${tx.date}'),
              Text(
                'Nominal: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(tx.amount)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (tx.note.isNotEmpty) Text('Catatan: ${tx.note}'),
              const SizedBox(height: 16),
              const Text(
                'Bukti Transaksi:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (hasValidImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(File(tx.imagePath!), fit: BoxFit.contain),
                )
              else
                const Text(
                  'Tidak ada foto bukti yang dilampirkan.',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: FutureBuilder<HistoryData>(
        future: _fetchHistoryData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          final List<TransactionModel> transactions =
              snapshot.data?.transactions ?? [];
          final bool showPreview = snapshot.data?.showPreview ?? true;

          if (transactions.isEmpty) {
            return const Center(child: Text('Belum ada transaksi.'));
          }

          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final tx = transactions[index];
              final bool isIncome = tx.type == 'pemasukan';
              final bool hasImage =
                  tx.imagePath != null && File(tx.imagePath!).existsSync();

              return Dismissible(
                key: Key(tx.id.toString()),
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) => _deleteTransaction(tx),
                child: ListTile(
                  onTap: () => _showTransactionDetail(tx),
                  leading: (showPreview && hasImage)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(tx.imagePath!),
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        )
                      : CircleAvatar(
                          backgroundColor:
                              (isIncome ? Colors.green : Colors.red).withValues(
                                alpha: 0.15,
                              ),
                          child: Icon(
                            isIncome
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                        ),
                  title: Row(
                    children: [
                      Flexible(child: Text(tx.category)),
                      if (hasImage) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.receipt_long,
                          size: 16,
                          color: Colors.blueAccent,
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    '${tx.date}${tx.note.isNotEmpty ? " - ${tx.note}" : ""}',
                  ),
                  trailing: Text(
                    NumberFormat.currency(
                      locale: 'id_ID',
                      symbol: 'Rp',
                      decimalDigits: 0,
                    ).format(tx.amount),
                    style: TextStyle(
                      color: isIncome ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
