import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const AplikasiPengeluaran());
}

class Pengeluaran {
  final String nama;
  final String kategori;
  final int nominal;

  const Pengeluaran({
    required this.nama,
    required this.kategori,
    required this.nominal,
  });

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'kategori': kategori,
    'nominal': nominal,
  };

  factory Pengeluaran.fromJson(Map<String, dynamic> json) {
    return Pengeluaran(
      nama: json['nama'] as String,
      kategori: json['kategori'] as String,
      nominal: json['nominal'] as int,
    );
  }
}

class AplikasiPengeluaran extends StatelessWidget {
  const AplikasiPengeluaran({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Catat Pengeluaran',
      debugShowCheckedModeBanner: false,
      home: HalamanUtama(),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  static const String _kunciDaftar = 'daftar_pengeluaran';

  List<Pengeluaran> _daftar = [];
  bool _sedangMemuat = true;

  int get _total => _daftar.fold(0, (jumlah, item) => jumlah + item.nominal);

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final prefs = await SharedPreferences.getInstance();
    final teks = prefs.getString(_kunciDaftar);

    List<Pengeluaran> awal;
    final perluSeed = teks == null;

    if (perluSeed) {
      awal = const [
        Pengeluaran(
          nama: 'Nasi ayam',
          kategori: 'Makan & Minum',
          nominal: 20000,
        ),
        Pengeluaran(nama: 'Bensin', kategori: 'Transportasi', nominal: 30000),
        Pengeluaran(
          nama: 'Kuota internet',
          kategori: 'Tagihan',
          nominal: 50000,
        ),
      ];
    } else {
      try {
        final decoded = jsonDecode(teks) as List<dynamic>;
        awal =
            decoded
                .map((e) => Pengeluaran.fromJson(e as Map<String, dynamic>))
                .toList();
      } catch (_) {
        awal = [];
      }
    }

    if (!mounted) return;
    setState(() {
      _daftar = awal;
      _sedangMemuat = false;
    });

    if (perluSeed) {
      await _simpanKePenyimpanan();
    }
  }

  Future<void> _simpanKePenyimpanan() async {
    final prefs = await SharedPreferences.getInstance();
    final teks = jsonEncode(_daftar.map((item) => item.toJson()).toList());
    await prefs.setString(_kunciDaftar, teks);
  }

  Future<void> _tambahPengeluaran() async {
    final hasil = await Navigator.push<Pengeluaran>(
      context,
      MaterialPageRoute(builder: (context) => const HalamanTambahPengeluaran()),
    );

    if (!mounted || hasil == null) return;

    setState(() {
      _daftar.add(hasil);
    });

    await _simpanKePenyimpanan();
  }

  Future<void> _hapusPengeluaran(int index) async {
    setState(() {
      _daftar.removeAt(index);
    });

    await _simpanKePenyimpanan();
  }

  Future<void> _resetPenyimpanan() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Reset penyimpanan?'),
            content: const Text(
              'Semua data pengeluaran tersimpan akan dihapus. '
              'Saat aplikasi dibuka ulang atau di-hot restart, data awal akan dimuat kembali.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (konfirmasi != true) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciDaftar);

    if (!mounted) return;
    setState(() {
      _daftar = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat Pengeluaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Reset penyimpanan',
            onPressed: _resetPenyimpanan,
          ),
        ],
      ),
      body:
          _sedangMemuat
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total pengeluaran'),
                            Text(
                              'Rp$_total',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child:
                          _daftar.isEmpty
                              ? const Center(
                                child: Text('Belum ada pengeluaran'),
                              )
                              : ListView.builder(
                                itemCount: _daftar.length,
                                itemBuilder: (context, index) {
                                  final item = _daftar[index];
                                  return Card(
                                    child: ListTile(
                                      leading: const Icon(Icons.receipt_long),
                                      title: Text(item.nama),
                                      subtitle: Text(item.kategori),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('Rp${item.nominal}'),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            tooltip: 'Hapus',
                                            onPressed:
                                                () => _hapusPengeluaran(index),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                    ),
                  ],
                ),
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahPengeluaran,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class HalamanTambahPengeluaran extends StatefulWidget {
  const HalamanTambahPengeluaran({super.key});

  @override
  State<HalamanTambahPengeluaran> createState() =>
      _HalamanTambahPengeluaranState();
}

class _HalamanTambahPengeluaranState extends State<HalamanTambahPengeluaran> {
  static const List<String> _kategoriList = [
    'Makan & Minum',
    'Transportasi',
    'Tagihan',
    'Lainnya',
  ];

  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _nominalCtrl = TextEditingController();
  String _kategori = _kategoriList.first;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nominalCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final nominal = int.tryParse(_nominalCtrl.text.trim());
    if (nominal == null || nominal <= 0) return;

    Navigator.pop(
      context,
      Pengeluaran(
        nama: _namaCtrl.text.trim(),
        kategori: _kategori,
        nominal: nominal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah pengeluaran')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama pengeluaran',
                  hintText: 'mis. Parkir',
                  border: OutlineInputBorder(),
                ),
                validator: (nilai) {
                  if (nilai == null || nilai.trim().isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items:
                    _kategoriList
                        .map(
                          (k) => DropdownMenuItem<String>(
                            value: k,
                            child: Text(k),
                          ),
                        )
                        .toList(),
                onChanged: (pilihan) {
                  if (pilihan == null) return;
                  setState(() {
                    _kategori = pilihan;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nominalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)',
                  hintText: 'mis. 5000',
                  border: OutlineInputBorder(),
                ),
                validator: (nilai) {
                  if (nilai == null || nilai.trim().isEmpty) {
                    return 'Nominal tidak boleh kosong';
                  }
                  final angka = int.tryParse(nilai.trim());
                  if (angka == null || angka <= 0) {
                    return 'Nominal harus angka lebih dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Simpan'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Batal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
