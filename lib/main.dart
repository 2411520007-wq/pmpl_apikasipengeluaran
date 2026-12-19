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

  void _tambahContoh() {
    setState(() {
      _daftar.add(
        const Pengeluaran(
          nama: 'Kopi',
          kategori: 'Makan & Minum',
          nominal: 15000,
        ),
      );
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
                      trailing: Text('Rp${item.nominal}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahContoh,
        child: const Icon(Icons.add),
      ),
    );
  }
}
