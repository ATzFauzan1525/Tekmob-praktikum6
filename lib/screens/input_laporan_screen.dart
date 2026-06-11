import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../db/penyimpanan_lokal.dart';
import '../models/rekam_lapangan.dart';
import '../services/foto_service.dart';
import '../services/koordinat_service.dart';

class InputLaporanScreen extends StatefulWidget {
  const InputLaporanScreen({super.key});

  @override
  State<InputLaporanScreen> createState() => _InputLaporanScreenState();
}

class _InputLaporanScreenState extends State<InputLaporanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  File? _foto;
  Position? _posisi;
  bool _loadingGps = false;
  bool _menyimpan = false;

  // ── Foto ──────────────────────────────────────────────────────────────────
  Future<void> _bukaKamera() async {
    try {
      final file = await FotoService.ambilDariKamera();
      if (file == null) return;
      setState(() => _foto = file);
      await _ambilGps();
    } catch (e) {
      _tampilError(e.toString());
    }
  }

  Future<void> _bukaGaleri() async {
    try {
      final file = await FotoService.ambilDariGaleri();
      if (file == null) return;
      setState(() => _foto = file);
    } catch (e) {
      _tampilError(e.toString());
    }
  }

  // ── GPS ───────────────────────────────────────────────────────────────────
  Future<void> _ambilGps() async {
    setState(() => _loadingGps = true);
    try {
      final pos = await KoordinatService.dapatkanPosisi();
      setState(() => _posisi = pos);
    } catch (e) {
      _tampilError(e.toString());
    } finally {
      setState(() => _loadingGps = false);
    }
  }

  // ── Simpan ────────────────────────────────────────────────────────────────
  Future<void> _kirimLaporan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_posisi == null) {
      _tampilError('Koordinat GPS belum tersedia. Tekan tombol kamera atau Ambil GPS.');
      return;
    }
    setState(() => _menyimpan = true);
    try {
      final sekarang = DateTime.now();
      final waktu =
          '${sekarang.day.toString().padLeft(2, '0')}/${sekarang.month.toString().padLeft(2, '0')}/${sekarang.year} '
          '${sekarang.hour.toString().padLeft(2, '0')}:${sekarang.minute.toString().padLeft(2, '0')}';

      await PenyimpananLokal.instance.simpan(
        RekamLapangan(
          judul: _judulCtrl.text.trim(),
          catatan: _catatanCtrl.text.trim(),
          lat: _posisi!.latitude,
          lng: _posisi!.longitude,
          fotoPath: _foto?.path,
          waktu: waktu,
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil disimpan!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      _tampilError('Gagal menyimpan: $e');
    } finally {
      setState(() => _menyimpan = false);
    }
  }

  void _tampilError(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), backgroundColor: Colors.red.shade700),
    );
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  // ── UI ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Laporan'),
        actions: [
          _menyimpan
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.check_rounded),
                  tooltip: 'Simpan',
                  onPressed: _kirimLaporan,
                ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Foto ───────────────────────────────────────────────────────
            const _BagianLabel(label: 'FOTO BUKTI', icon: Icons.camera_alt_outlined),
            const SizedBox(height: 8),
            _widgetFoto(),
            const SizedBox(height: 20),

            // ── GPS ────────────────────────────────────────────────────────
            const _BagianLabel(label: 'KOORDINAT GPS', icon: Icons.my_location_rounded),
            const SizedBox(height: 8),
            _widgetGps(),
            const SizedBox(height: 20),

            // ── Form ───────────────────────────────────────────────────────
            const _BagianLabel(label: 'DATA LAPORAN', icon: Icons.edit_note_rounded),
            const SizedBox(height: 8),
            TextFormField(
              controller: _judulCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Judul Laporan',
                hintText: 'Contoh: Jalan Berlubang RT 03',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Judul tidak boleh kosong';
                if (v.trim().length < 5) return 'Judul minimal 5 karakter';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _catatanCtrl,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Kejadian',
                hintText: 'Jelaskan kondisi lapangan secara rinci…',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 64),
                  child: Icon(Icons.notes_rounded),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Deskripsi tidak boleh kosong';
                if (v.trim().length < 10) return 'Deskripsi minimal 10 karakter';
                return null;
              },
            ),
            const SizedBox(height: 28),

            ElevatedButton.icon(
              onPressed: _menyimpan ? null : _kirimLaporan,
              icon: const Icon(Icons.save_alt_rounded),
              label: const Text('SIMPAN LAPORAN'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _widgetFoto() {
    if (_foto != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(_foto!, height: 200, width: double.infinity, fit: BoxFit.cover),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Row(
              children: [
                _TombolFoto(
                  icon: Icons.cameraswitch_rounded,
                  label: 'Ganti',
                  onTap: _bukaKamera,
                ),
                const SizedBox(width: 6),
                _TombolFoto(
                  icon: Icons.close_rounded,
                  label: 'Hapus',
                  onTap: () => setState(() => _foto = null),
                  warna: Colors.red,
                ),
              ],
            ),
          ),
          if (_posisi != null)
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on, size: 11, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      KoordinatService.formatKoordinat(_posisi!.latitude, _posisi!.longitude),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    return GestureDetector(
      onTap: _bukaKamera,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt_outlined, size: 36, color: Colors.blue.shade400),
            const SizedBox(height: 8),
            const Text('Ketuk untuk membuka kamera',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blue)),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: _bukaGaleri,
              icon: const Icon(Icons.photo_library_outlined, size: 15),
              label: const Text('Buka Galeri', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _widgetGps() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          _loadingGps
              ? const SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  _posisi != null ? Icons.location_on_rounded : Icons.location_off_outlined,
                  color: _posisi != null ? Colors.green : Colors.grey,
                  size: 24,
                ),
          const SizedBox(width: 12),
          Expanded(
            child: _posisi != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lokasi ditemukan',
                          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.green, fontSize: 13)),
                      Text(
                        KoordinatService.formatKoordinat(_posisi!.latitude, _posisi!.longitude),
                        style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Colors.grey),
                      ),
                    ],
                  )
                : Text(
                    _loadingGps ? 'Mengambil koordinat…' : 'Belum ada koordinat GPS',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
          ),
          OutlinedButton(
            onPressed: _loadingGps ? null : _ambilGps,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
            ),
            child: const Text('Ambil GPS', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _BagianLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  const _BagianLabel({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.blue.shade700),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: Colors.blue.shade700,
          ),
        ),
      ],
    );
  }
}

class _TombolFoto extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color warna;
  const _TombolFoto({
    required this.icon,
    required this.label,
    required this.onTap,
    this.warna = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: warna.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 12, color: Colors.white),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
