import 'package:latlong2/latlong.dart';

class Category {
  const Category(this.id, this.name);

  final int id;
  final String name;

  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(json['id'] as int, json['nome'] as String);
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.category,
    required this.position,
    required this.photos,
  });

  final int id;
  final String name;
  final String description;
  final int categoryId;
  final String category;
  final LatLng? position;
  final List<String> photos;

  String? get coordinates {
    final point = position;
    return point == null ? null : '${point.latitude},${point.longitude}';
  }

  // Lugares antigos podem vir sem coordenadas. Nesse caso, continuam na lista sem marcador.
  static LatLng? _position(Map<String, dynamic> json) {
    final lat = double.tryParse(json['latitude'].toString());
    final lng = double.tryParse(json['longitude'].toString());
    if (lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat.abs() > 90 ||
        lng.abs() > 180) {
      return null;
    }
    return LatLng(lat, lng);
  }

  factory Place.fromJson(Map<String, dynamic> json) => Place(
    id: json['id'] as int,
    name: json['nome'] as String,
    description: json['descricao'] as String? ?? '',
    categoryId: json['categoriaId'] as int,
    category: (json['categoria'] as Map?)?['nome'] as String? ?? '',
    position: _position(json),
    photos: [
      for (final photo in (json['galeria'] as List? ?? []))
        if (photo is Map && photo['urlFoto'] is String)
          Uri.parse(
            'https://guia.liliaborges.com.br',
          ).resolve(photo['urlFoto'] as String).toString(),
    ],
  );
}
