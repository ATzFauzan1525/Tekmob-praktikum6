import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../db/penyimpanan_lokal.dart';
import '../models/rekam_lapangan.dart';
import '../services/koordinat_service.dart';

class DetailRekamanScreen extends StatelessWidget {
  final RekamLapangan item;
  const DetailRekamanScreen({super.key, required this.item});

  Future<void> _hapus(BuildContext context) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Laporan?', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Laporan "${item.judul}" akan dihapus secara permanen.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              minimumSize: const Size(80, 38),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !context.mounted) return;
    await PenyimpananLokal.instance.hapus(item.id!);
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _bukaMaps(double lat, double lng, String nama, BuildContext context) async {
    final label = nama.isNotEmpty ? nama : '${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}';
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('$lat,$lng ($label)')}');
    final appleMapsUrl = Uri.parse('https://maps.apple.com/?ll=$lat,$lng&q=${Uri.encodeComponent(label)}');
    final geoUri = Uri.parse('geo:$lat,$lng?q=${Uri.encodeComponent('$lat,$lng ($label)')}');
    try {
      if (Platform.isAndroid) {
        if (await launchUrl(geoUri, mode: LaunchMode.externalApplication)) return;
      }
      if (await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication)) return;
      await launchUrl(appleMapsUrl, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka aplikasi peta.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final adaFoto = item.fotoPath != null && item.fotoPath!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            tooltip: 'Hapus Laporan',
            onPressed: () => _hapus(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Header (foto + judul) ────────────────────────────────────────
          if (adaFoto) ...[
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(item.fotoPath!),
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _fotoGagal(),
                  ),
                ),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withAlpha(128)],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      item.judul,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        shadows: [Shadow(blurRadius: 6, color: Colors.black26)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(children: [
              Chip(
                avatar: const Icon(Icons.access_time_rounded, size: 18, color: Colors.white),
                backgroundColor: Colors.blue.shade700,
                label: Text(item.waktu, style: const TextStyle(color: Colors.white)),
              ),
            ]),
            const SizedBox(height: 16),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.judul,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(left: 8, top: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Text(
                    '#${item.id.toString().padLeft(3, '0')}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.blue.shade700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 13, color: Colors.grey),
                const SizedBox(width: 6),
                Text(item.waktu, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // ── Deskripsi ──────────────────────────────────────────────────
          _KartuInfo(
            icon: Icons.description_outlined,
            label: 'DESKRIPSI KEJADIAN',
            anak: Text(
              item.catatan,
              style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
            ),
          ),
          const SizedBox(height: 12),

          // ── Koordinat ──────────────────────────────────────────────────
          _KartuInfo(
            icon: Icons.location_on_outlined,
            label: 'KOORDINAT GPS',
            anak: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _barisPasangan('Latitude', item.lat.toStringAsFixed(6), onTap: () => _bukaMaps(item.lat, item.lng, item.judul, context)),
                const SizedBox(height: 6),
                _barisPasangan('Longitude', item.lng.toStringAsFixed(6), onTap: () => _bukaMaps(item.lat, item.lng, item.judul, context)),
                const Divider(height: 20),
                InkWell(
                  onTap: () => _bukaMaps(item.lat, item.lng, item.judul, context),
                  child: Row(
                    children: [
                      const Icon(Icons.pin_drop_outlined, size: 14, color: Colors.blue),
                      const SizedBox(width: 6),
                      Text(
                        KoordinatService.formatKoordinat(item.lat, item.lng),
                        style: const TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tombol buka peta
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _bukaMaps(item.lat, item.lng, item.judul, context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Buka di Peta'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _fotoGagal() {
    return Container(
      height: 220,
      color: Colors.grey.shade100,
      child: const Center(
        child: Icon(Icons.broken_image_outlined, size: 40, color: Colors.grey),
      ),
    );
  }

  Widget _barisPasangan(String label, String nilai, {VoidCallback? onTap}) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ),
        if (onTap != null)
          GestureDetector(
            onTap: onTap,
            child: Text(nilai,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  fontFamily: 'monospace',
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                )),
          )
        else
          Text(nilai,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                fontFamily: 'monospace',
              )),
      ],
    );
  }
}

class _KartuInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget anak;
  const _KartuInfo({required this.icon, required this.label, required this.anak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: Colors.blue.shade700),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          anak,
        ],
      ),
    );
  }
}
