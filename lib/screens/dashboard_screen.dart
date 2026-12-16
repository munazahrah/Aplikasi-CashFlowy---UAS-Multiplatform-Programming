import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import '../utils/shared_prefs_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _username = "Pengguna";
  double _totalIncome = 0;
  double _totalExpense = 0;
  int _receiptCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    String name = await SharedPrefsHelper.getUsername();
    List<TransactionModel> transactions = await DatabaseHelper.instance.getTransactions();

    double income = 0;
    double expense = 0;
    int receipts = 0;

    for (var tx in transactions) {
      if (tx.type == 'pemasukan') {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
      if (tx.imagePath != null && tx.imagePath!.isNotEmpty) {
        receipts++;
      }
    }

    if (!mounted) return;
    setState(() {
      _username = name;
      _totalIncome = income;
      _totalExpense = expense;
      _receiptCount = receipts;
      _isLoading = false;
    });
  }

  String formatRupiah(double amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    double balance = _totalIncome - _totalExpense;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Halo, $_username!", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const Text("Total Saldo", style: TextStyle(color: Colors.white, fontSize: 18)),
                  const SizedBox(height: 10),
                  Text(
                    formatRupiah(balance),
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildSummaryCard("Pemasukan", _totalIncome, Colors.green)),
                const SizedBox(width: 10),
                Expanded(child: _buildSummaryCard("Pengeluaran", _totalExpense, Colors.red)),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.receipt_long, color: Colors.blueAccent),
                title: const Text('Bukti Transaksi Terdokumentasi'),
                subtitle: Text('$_receiptCount transaksi dilengkapi foto struk'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(formatRupiah(amount), style: TextStyle(color: color, fontSize: 16)),
        ],
      ),
    );
  }
}