import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'pengeluaran';
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _noteController = TextEditingController();
  final DateTime _selectedDate = DateTime.now();

  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isProcessingImage = false;

  Future<void> _pickReceiptImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        PermissionStatus status = await Permission.camera.request();
        if (status.isDenied) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Izin kamera ditolak. Aktifkan izin untuk mengambil foto struk.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        } else if (status.isPermanentlyDenied) {
          if (!mounted) return;
          _showPermissionDialog();
          return;
        }
      }

      setState(() => _isProcessingImage = true);

      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        final Directory appDir = await getApplicationDocumentsDirectory();
        final String fileName =
            'struk_${DateTime.now().millisecondsSinceEpoch}${p.extension(pickedFile.path)}';
        final File savedImage = await File(
          pickedFile.path,
        ).copy('${appDir.path}/$fileName');

        setState(() {
          _selectedImage = savedImage;
        });
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengakses perangkat (${e.code}): ${e.message ?? "Akses ditolak"}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan saat memproses gambar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessingImage = false);
      }
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Izin Kamera Diperlukan'),
        content: const Text(
          'Akses kamera ditolak secara permanen. Silakan buka Pengaturan Aplikasi untuk mengizinkan akses kamera.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveTransaction() async {
    if (_formKey.currentState!.validate()) {
      final transaction = TransactionModel(
        type: _type,
        amount: double.parse(_amountController.text),
        category: _categoryController.text,
        date: DateFormat('yyyy-MM-dd').format(_selectedDate),
        note: _noteController.text,
        imagePath: _selectedImage?.path,
      );

      await DatabaseHelper.instance.insertTransaction(transaction);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi beserta bukti berhasil disimpan!'),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _type,
                items: const [
                  DropdownMenuItem(
                    value: 'pemasukan',
                    child: Text('Pemasukan'),
                  ),
                  DropdownMenuItem(
                    value: 'pengeluaran',
                    child: Text('Pengeluaran'),
                  ),
                ],
                onChanged: (val) => setState(() => _type = val!),
                decoration: const InputDecoration(labelText: 'Jenis Transaksi'),
              ),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
                validator: (val) => val!.isEmpty ? 'Nominal wajib diisi' : null,
              ),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Kategori (Cth: Makan, Gaji)',
                ),
                validator: (val) =>
                    val!.isEmpty ? 'Kategori wajib diisi' : null,
              ),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Bukti Transaksi / Struk (Opsional)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessingImage
                          ? null
                          : () => _pickReceiptImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Ambil Foto'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessingImage
                          ? null
                          : () => _pickReceiptImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Pilih Galeri'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_isProcessingImage)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_selectedImage != null)
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _selectedImage = null),
                      icon: const CircleAvatar(
                        backgroundColor: Colors.red,
                        radius: 14,
                        child: Icon(Icons.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isProcessingImage ? null : _saveTransaction,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Simpan Data'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
