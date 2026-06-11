import 'package:geolocator/geolocator.dart';

class KoordinatService {
  static Future<Position> dapatkanPosisi() async {
    bool aktif = await Geolocator.isLocationServiceEnabled();
    if (!aktif) throw 'GPS tidak aktif. Nyalakan lokasi perangkat Anda.';

    LocationPermission izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
      if (izin == LocationPermission.denied) {
        throw 'Izin lokasi ditolak pengguna.';
      }
    }
    if (izin == LocationPermission.deniedForever) {
      throw 'Izin lokasi diblokir permanen. Buka Pengaturan untuk mengaktifkan.';
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  static String formatKoordinat(double lat, double lng) {
    final arahLat = lat >= 0 ? 'U' : 'S';
    final arahLng = lng >= 0 ? 'T' : 'B';
    return '${lat.abs().toStringAsFixed(6)}°$arahLat, ${lng.abs().toStringAsFixed(6)}°$arahLng';
  }
}
