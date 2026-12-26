import 'package:flutter/material.dart';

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
  final List<Pengeluaran> _daftar = [
    const Pengeluaran(
      nama: 'Nasi ayam',
      kategori: 'Makan & Minum',
      nominal: 20000,
    ),
    const Pengeluaran(nama: 'Bensin', kategori: 'Transportasi', nominal: 30000),
    const Pengeluaran(
      nama: 'Kuota internet',
      kategori: 'Tagihan',
      nominal: 50000,
    ),
  ];

  int get _total => _daftar.fold(0, (jumlah, item) => jumlah + item.nominal);

  Future<void> _tambahPengeluaran() async {
    final hasil = await Navigator.push<Pengeluaran>(
      context,
      MaterialPageRoute(builder: (context) => const HalamanTambahPengeluaran()),
    );

    if (!mounted || hasil == null) return;

    setState(() {
      _daftar.add(hasil);
    });
  }

  void _hapusPengeluaran(int index) {
    setState(() {
      _daftar.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catat Pengeluaran')),
      body: Padding(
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
              child: ListView.builder(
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
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Hapus',
                            onPressed: () => _hapusPengeluaran(index),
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
