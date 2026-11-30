import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:italyguide/controllers/session_controller.dart';
import 'package:italyguide/controllers/theme_controller.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:italyguide/main.dart' as app;
import 'package:italyguide/services/guide_api.dart';
import 'package:latlong2/latlong.dart';

const _place = {
  'id': 1,
  'nome': 'Coliseu',
  'descricao': 'Monumento romano',
  'latitude': 41.89,
  'longitude': 12.49,
  'categoriaId': 2,
  'categoria': {'nome': 'Points'},
  'galeria': [],
};

MockClient _client() => MockClient((request) async {
  final path = request.url.path;
  final method = request.method;
  final token = request.headers['Authorization'];
  Object? data;
  int code = 200;
  switch ((method, path)) {
    case ('POST', '/usuarios'):
      expect(jsonDecode(request.body)['avatar'], 'https://example.com/a.jpg');
      code = 201;
      data = {'id': 3};
    case ('POST', '/login'):
      expect(jsonDecode(request.body)['senha'], 'senha');
      data = {'token': 'access'};
    case ('GET', '/categorias'):
      data = [
        {'id': 2, 'nome': 'Points'},
      ];
    case ('GET', '/lugares'):
      data = request.url.queryParameters['pagina'] == '1'
          ? [
              _place,
              {..._place, 'id': 2, 'nome': 'Sem coordenadas', 'latitude': null},
            ]
          : [];
    case ('POST', '/lugares'):
      expect(token, 'Bearer access');
      expect(jsonDecode(request.body)['categoriaId'], 2);
      code = 201;
      data = {'id': 1};
    case ('POST', '/lugares/1/galeria'):
      expect(token, 'Bearer access');
      expect(
        latin1.decode(request.bodyBytes),
        contains('name="foto"; filename="roma.jpg"'),
      );
      expect(latin1.decode(request.bodyBytes), contains('image/jpeg'));
      code = 201;
      data = {'id': 4};
    case ('GET', '/favoritos'):
      data = [
        {'lugarId': 1},
      ];
    case ('DELETE', '/favoritos/1'):
      expect(token, 'Bearer access');
      return http.Response('', 204);
    default:
      throw StateError('Unexpected request: $method $path');
  }
  return http.Response(jsonEncode({'data': data}), code);
});

void main() {
  test('API contract for account, place with photo and favorites', () async {
    await http.runWithClient(() async {
      final api = GuideApi();
      await api.register(
        'Nome',
        'a@example.com',
        'senha',
        'https://example.com/a.jpg',
      );
      final token = await api.login('a@example.com', 'senha');
      expect(token, 'access');
      final places = await api.places();
      expect(places.first.name, 'Coliseu');
      expect(places.last.position, isNull);
      final id = await api.createPlace(
        token,
        'Coliseu',
        'Monumento romano',
        2,
        const LatLng(41.89, 12.49),
      );
      await api.uploadPhoto(
        token,
        id,
        XFile.fromData(
          Uint8List.fromList([255, 216, 255, 224]),
          path: 'roma.jpg',
          name: 'roma.jpg',
        ),
      );
      expect(await api.favorites(token), {1});
      await api.setFavorite(token, id, false);
    }, _client);
  });

  testWidgets('authenticated user opens the catalog and place details', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeController()),
            ChangeNotifierProvider(
              create: (_) => SessionController()
                ..loading = false
                ..token = 'access',
            ),
          ],
          child: const app.MyApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Explorar Itália'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Explorar Itália'));
      await tester.pumpAndSettle();
      expect(find.text('Coliseu'), findsOneWidget);
      await tester.tap(find.text('Coliseu'));
      await tester.pumpAndSettle();
      expect(find.text('Como chegar'), findsOneWidget);
      expect(find.text('Compartilhar'), findsOneWidget);
    }, _client);
  });
}
