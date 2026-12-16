import 'package:flutter/material.dart';
import '../utils/shared_prefs_helper.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  bool _isDarkMode = false;
  bool _showReceiptPreview = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    String name = await SharedPrefsHelper.getUsername();
    bool isDark = await SharedPrefsHelper.getTheme();
    bool showPreview = await SharedPrefsHelper.getShowReceiptPreview();
    setState(() {
      _nameController.text = name;
      _isDarkMode = isDark;
      _showReceiptPreview = showPreview;
    });
  }

  Future<void> _saveName() async {
    await SharedPrefsHelper.setUsername(_nameController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Nama berhasil disimpan')));
  }

  void _toggleTheme(bool value) async {
    await SharedPrefsHelper.setTheme(value);
    setState(() {
      _isDarkMode = value;
    });
    themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
  }

  void _toggleReceiptPreview(bool value) async {
    await SharedPrefsHelper.setShowReceiptPreview(value);
    setState(() {
      _showReceiptPreview = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Panggilan'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _saveName,
              child: const Text('Simpan Nama'),
            ),
            const Divider(height: 40),
            SwitchListTile(
              title: const Text('Mode Gelap (Dark Mode)'),
              value: _isDarkMode,
              onChanged: _toggleTheme,
            ),
            SwitchListTile(
              title: const Text('Tampilkan Preview Struk di Riwayat'),
              subtitle: const Text(
                'Menampilkan thumbnail foto bukti pada daftar transaksi',
              ),
              value: _showReceiptPreview,
              onChanged: _toggleReceiptPreview,
            ),
          ],
        ),
      ),
    );
  }
}
