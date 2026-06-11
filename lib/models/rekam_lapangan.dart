class RekamLapangan {
  final int? id;
  final String judul;
  final String catatan;
  final double lat;
  final double lng;
  final String? fotoPath;
  final String waktu;

  RekamLapangan({
    this.id,
    required this.judul,
    required this.catatan,
    required this.lat,
    required this.lng,
    this.fotoPath,
    required this.waktu,
  });

  Map<String, dynamic> keMap() => {
        'id': id,
        'judul': judul,
        'catatan': catatan,
        'lat': lat,
        'lng': lng,
        'foto_path': fotoPath,
        'waktu': waktu,
      };

  factory RekamLapangan.dariMap(Map<String, dynamic> map) => RekamLapangan(
        id: map['id'] as int?,
        judul: map['judul'] as String,
        catatan: map['catatan'] as String,
        lat: map['lat'] as double,
        lng: map['lng'] as double,
        fotoPath: map['foto_path'] as String?,
        waktu: map['waktu'] as String,
      );
}
