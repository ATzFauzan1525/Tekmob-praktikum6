import 'dart:io';
import 'package:flutter/material.dart';
import '../db/penyimpanan_lokal.dart';
import '../models/rekam_lapangan.dart';
import '../services/koordinat_service.dart';
import 'detail_rekaman_screen.dart';
import 'input_laporan_screen.dart';

class DaftarLaporanScreen extends StatefulWidget {
  const DaftarLaporanScreen({
    super.key,
    required this.darkMode,
    required this.onToggleTheme,
  });

  final bool darkMode;
  final Future<void> Function() onToggleTheme;

  @override
  State<DaftarLaporanScreen> createState() => _DaftarLaporanScreenState();
}

class _DaftarLaporanScreenState extends State<DaftarLaporanScreen> {
  List<RekamLapangan> _daftar = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _loading = true);
    try {
      final data = await PenyimpananLokal.instance.ambilSemua();
      setState(() => _daftar = data);
    } catch (e) {
      _tampilError('Gagal memuat data: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _buka(RekamLapangan item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailRekamanScreen(item: item)),
    );
    await _muatData();
  }

  void _tambahBaru() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const InputLaporanScreen()),
    );
    if (berhasil == true) await _muatData();
  }

  void _tampilError(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), backgroundColor: Colors.red.shade700),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 16,
        title: Row(
          children: [
            const Text('Riwayat Laporan'),
            if (_daftar.isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${_daftar.length}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(widget.darkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
            tooltip: widget.darkMode ? 'Mode Terang' : 'Mode Gelap',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _muatData,
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahBaru,
        tooltip: 'Tambah Laporan',
        child: const Icon(Icons.add_rounded),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _daftar.isEmpty
              ? _kosong()
              : RefreshIndicator(
                  onRefresh: _muatData,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: _daftar.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _kartuItem(_daftar[i], i),
                  ),
                ),
    );
  }

  Widget _kosong() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open_outlined, size: 64, color: theme.colorScheme.onSurface.withAlpha(64)),
          const SizedBox(height: 18),
          Text('Belum ada laporan',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
              )),
          const SizedBox(height: 8),
          Text('Tekan tombol + untuk membuat laporan baru.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(179),
              )),
        ],
      ),
    );
  }

  Widget _kartuItem(RekamLapangan item, int index) {
    final adaFoto = item.fotoPath != null && item.fotoPath!.isNotEmpty;

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: () => _buka(item),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              // Thumbnail foto
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(11)),
                child: SizedBox(
                  width: 80,
                  height: 90,
                  child: adaFoto
                      ? Image.file(File(item.fotoPath!), fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _thumb(isError: true))
                      : _thumb(),
                ),
              ),
              // Isi
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '#${(_daftar.length - index).toString().padLeft(3, '0')}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.blue.shade700,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            item.waktu,
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.judul,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.catatan,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 11, color: Colors.blue),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              KoordinatService.formatKoordinat(item.lat, item.lng),
                              style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: Colors.blue),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (adaFoto) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.camera_alt_rounded, size: 11, color: Colors.green),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumb({bool isError = false}) {
    return Container(
      color: Colors.grey.shade100,
      child: Center(
        child: Icon(
          isError ? Icons.broken_image_outlined : Icons.image_outlined,
          size: 22,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }
}
