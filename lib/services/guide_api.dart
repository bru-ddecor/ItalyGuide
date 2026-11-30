import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';

class GuideException implements Exception {
  const GuideException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GuideApi {
  static const host = 'guia.liliaborges.com.br';
  static const timeout = Duration(seconds: 20);

  // Centralizo as requisições JSON e envio o token Bearer nas rotas protegidas.
  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? data,
    String? token,
  }) async {
    final request = http.Request(method, Uri.https(host, path, query));
    request.headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (data != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(data);
    }
    return _send(request);
  }

  // Limito o tempo de espera e trato o erro da API antes de devolver os dados para a tela.
  Future<dynamic> _send(http.BaseRequest request) async {
    final client = http.Client();
    try {
      final response = await (() async {
        return http.Response.fromStream(await client.send(request));
      })().timeout(timeout);
      dynamic json;
      try {
        json = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        if (response.statusCode == 204) return null;
        throw const GuideException('Resposta inesperada do servidor.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = json is Map
            ? json['message'] ?? json['mensagem']
            : null;
        throw GuideException(
          message is String
              ? message
              : 'Falha na API (${response.statusCode}).',
        );
      }
      return json;
    } on GuideException {
      rethrow;
    } on Exception {
      throw const GuideException(
        'Falha na conexão. Confira a internet e tente novamente.',
      );
    } finally {
      client.close();
    }
  }

  dynamic _data(dynamic json) => json is Map ? json['data'] ?? json : json;

  // Envio e-mail e senha para obter o token que autoriza as próximas requisições.
  Future<String> login(String email, String password) async {
    final json = await _request(
      'POST',
      '/login',
      data: {'email': email, 'senha': password},
    );
    final data = _data(json);
    final token =
        (data is Map ? data['token'] : null) ??
        (json is Map ? json['token'] : null);
    if (token is String && token.isNotEmpty) return token;
    throw const GuideException('O servidor não retornou o token de acesso.');
  }

  // Envio os dados da conta. A API recebe a foto do perfil como URL.
  Future<void> register(
    String name,
    String email,
    String password,
    String avatar,
  ) async {
    await _request(
      'POST',
      '/usuarios',
      data: {
        'nome': name,
        'email': email,
        'senha': password,
        if (avatar.isNotEmpty) 'avatar': avatar,
      },
    );
  }

  // Busco as categorias que aparecem no cadastro e no filtro.
  Future<List<Category>> categories() async {
    final data = _data(await _request('GET', '/categorias')) as List;
    return data.cast<Map<String, dynamic>>().map(Category.fromJson).toList();
  }

  // Percorro as páginas da API e uso o ID para evitar lugares duplicados.
  Future<List<Place>> places() async {
    const pageSize = 50;
    final byId = <int, Place>{};
    for (var page = 1; ; page++) {
      final data =
          _data(
                await _request(
                  'GET',
                  '/lugares',
                  query: {'pagina': '$page', 'limite': '$pageSize'},
                ),
              )
              as List;
      final previousCount = byId.length;
      for (final item in data.cast<Map<String, dynamic>>()) {
        final place = Place.fromJson(item);
        byId[place.id] = place;
      }
      if (data.isEmpty || byId.length == previousCount) {
        return byId.values.toList();
      }
    }
  }

  // Cadastro os dados e recupero o ID usado na rota de envio da foto.
  Future<int> createPlace(
    String token,
    String name,
    String description,
    int category,
    LatLng position,
  ) async {
    final json = _data(
      await _request(
        'POST',
        '/lugares',
        token: token,
        data: {
          'nome': name,
          'descricao': description,
          'categoriaId': category,
          'latitude': position.latitude,
          'longitude': position.longitude,
        },
      ),
    );
    final id = json is Map ? json['id'] : null;
    if (id is int) return id;
    throw const GuideException('O servidor não retornou o código do lugar.');
  }

  // Envio o arquivo no campo foto com multipart/form-data e informo o tipo de imagem.
  Future<void> uploadPhoto(String token, int placeId, XFile photo) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.https(host, '/lugares/$placeId/galeria'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    final bytes = await photo.readAsBytes();
    final mime = lookupMimeType(photo.name, headerBytes: bytes);
    if (!const {'image/jpeg', 'image/png', 'image/webp'}.contains(mime)) {
      throw const GuideException('Escolha uma imagem JPEG, PNG ou WebP.');
    }
    request.files.add(
      http.MultipartFile.fromBytes(
        'foto',
        bytes,
        filename: photo.name,
        contentType: MediaType.parse(mime!),
      ),
    );
    await _send(request);
  }

  // Uso somente os IDs para saber rapidamente se cada lugar está favoritado.
  Future<Set<int>> favorites(String token) async {
    final data =
        _data(await _request('GET', '/favoritos', token: token)) as List;
    return {
      for (final item in data.cast<Map<String, dynamic>>())
        (item['lugarId'] ?? (item['lugar'] as Map?)?['id'] ?? item['id'])
            as int,
    };
  }

  // POST adiciona o favorito e DELETE remove o mesmo lugar.
  Future<void> setFavorite(String token, int id, bool selected) async {
    await _request(
      selected ? 'POST' : 'DELETE',
      '/favoritos/$id',
      token: token,
    );
  }
}
