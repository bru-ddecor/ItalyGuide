import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/session_controller.dart';
import '../models/place.dart';
import '../services/device_location.dart';
import '../services/guide_api.dart';
import '../widgets/place_photo.dart';
import 'create_place_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.initialCategory, this.initialCity});

  final String? initialCategory;
  final String? initialCity;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _italy = LatLng(42.8, 12.5);
  final _map = MapController();
  final _search = TextEditingController();
  SharedPreferencesAsync get _prefs => SharedPreferencesAsync();
  List<Place> _places = [];
  List<Category> _categories = [];
  Set<int> _favorites = {};
  final _savingFavorites = <int>{};
  int? _category;
  String? _error;
  String? _favoritesError;
  bool _loading = true;
  bool _favoritesOnly = false;
  bool _mapVisible = false;
  bool _locating = false;
  LatLng? _userPosition;
  StreamSubscription<AccelerometerEvent>? _sensor;
  bool? _deviceFlat;

  SessionController get _session => context.read<SessionController>();
  String? get _localFavoritesKey {
    final uid = _session.googleUser?.uid;
    return uid == null ? null : 'favorites_google_$uid';
  }

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialCity ?? '';
    _load(initial: true);
  }

  @override
  void dispose() {
    _sensor?.cancel();
    _map.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool initial = false}) async {
    setState(() {
      _loading = true;
      _error = null;
      _favoritesError = null;
    });
    final api = _session.api;
    final token = _session.token;
    final key = _localFavoritesKey;
    await Future.wait([
      (() async {
        try {
          final (places, categories) = await (
            api.places(),
            api.categories(),
          ).wait;
          if (!mounted) return;
          setState(() {
            _places = places;
            _categories = categories;
            if (initial) {
              final desired = widget.initialCategory?.toLowerCase();
              for (final item in categories) {
                if (item.name.toLowerCase() == desired) _category = item.id;
              }
              if (_category == null && desired != null) {
                _search.text = widget.initialCategory!;
              }
            }
          });
        } catch (_) {
          if (mounted) {
            setState(() => _error = 'Não foi possível carregar o guia.');
          }
        }
      })(),
      (() async {
        try {
          final favorites = token != null
              ? await api.favorites(token)
              : key != null
              ? (await _prefs.getStringList(key) ?? []).map(int.parse).toSet()
              : <int>{};
          if (mounted) setState(() => _favorites = favorites);
        } catch (_) {
          if (mounted) {
            setState(
              () => _favoritesError = 'Não foi possível carregar os favoritos.',
            );
          }
        }
      })(),
    ]);
    if (mounted) setState(() => _loading = false);
  }

  List<Place> get _visiblePlaces {
    final query = _search.text.trim().toLowerCase();
    return _places.where((place) {
      return (_category == null || place.categoryId == _category) &&
          (!_favoritesOnly || _favorites.contains(place.id)) &&
          '${place.name} ${place.description} ${place.category}'
              .toLowerCase()
              .contains(query);
    }).toList();
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleFavorite(Place place) async {
    final token = _session.token;
    final key = _localFavoritesKey;
    if (token == null && key == null) {
      _message('Entre em uma conta para salvar favoritos.');
      return;
    }
    if (_savingFavorites.isNotEmpty) return;
    final selected = !_favorites.contains(place.id);
    setState(() => _savingFavorites.add(place.id));
    final next = {..._favorites};
    if (selected) {
      next.add(place.id);
    } else {
      next.remove(place.id);
    }
    try {
      if (token != null) {
        await _session.api.setFavorite(token, place.id, selected);
      } else {
        await _prefs.setStringList(key!, next.map((id) => '$id').toList());
      }
      if (mounted) setState(() => _favorites = next);
    } on Exception catch (error) {
      if (mounted) {
        _message(
          error is GuideException ? error.message : 'Falha ao salvar favorito.',
        );
      }
    } finally {
      if (mounted) setState(() => _savingFavorites.remove(place.id));
    }
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      final position = await currentLocation();
      if (!mounted) return;
      setState(() => _userPosition = position);
      if (_mapVisible) _map.move(position, 14);
    } on Exception catch (error) {
      if (mounted) {
        _message(error is GuideException ? error.message : 'GPS indisponível.');
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _sensorError(Object error) {
    _sensor?.cancel();
    _sensor = null;
    if (!mounted) return;
    setState(() => _deviceFlat = null);
    _message('Acelerômetro indisponível neste dispositivo.');
  }

  void _toggleSensor() {
    if (_sensor != null) {
      _sensor!.cancel();
      _sensor = null;
      setState(() => _deviceFlat = null);
      return;
    }
    try {
      _sensor =
          accelerometerEventStream(
            samplingPeriod: const Duration(milliseconds: 300),
          ).listen((event) {
            if (!mounted) return;
            final flat = event.z.abs() > 7;
            if (_deviceFlat != flat) setState(() => _deviceFlat = flat);
          }, onError: _sensorError);
      setState(() {});
    } on Exception catch (error) {
      _sensorError(error);
    }
  }

  Future<void> _create() async {
    final token = _session.token;
    if (token == null) {
      _message('Entre com e-mail e senha da API para cadastrar lugares.');
      return;
    }
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePlaceScreen(
          api: _session.api,
          token: token,
          categories: _categories,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _directions(Place place) async {
    try {
      final uri = Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': place.coordinates,
      });
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on Exception {
      // The error is presented in the guide.
    }
    if (mounted) _message('Não foi possível abrir a navegação.');
  }

  Future<void> _share(Place place, BuildContext buttonContext) async {
    final coordinates = place.coordinates;
    final text = [
      place.name,
      place.description,
      if (coordinates != null)
        Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': coordinates,
        }).toString(),
    ].join('\n');
    try {
      final box = buttonContext.findRenderObject() as RenderBox;
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } on Exception {
      if (mounted) _message('Compartilhamento indisponível neste dispositivo.');
    }
  }

  void _showPlace(Place place) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (place.photos.isNotEmpty)
              SizedBox(
                height: 200,
                child: PageView(
                  children: [
                    for (final photo in place.photos) PlacePhoto(url: photo),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(place.name, style: Theme.of(context).textTheme.headlineSmall),
            Text(place.category),
            const SizedBox(height: 8),
            Text(place.description),
            const SizedBox(height: 8),
            Text(place.coordinates ?? 'Localização indisponível'),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: place.position == null
                      ? null
                      : () => _directions(place),
                  icon: const Icon(Icons.directions),
                  label: const Text('Como chegar'),
                ),
                Builder(
                  builder: (buttonContext) => OutlinedButton.icon(
                    onPressed: () => _share(place, buttonContext),
                    icon: const Icon(Icons.share),
                    label: const Text('Compartilhar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(List<Place> places) {
    final markers = places.where((place) => place.position != null).toList();
    final points = markers.map((place) => place.position!).toList();
    final initial = _userPosition ?? points.firstOrNull ?? _italy;
    final fit = points.length < 2
        ? null
        : CameraFit.coordinates(
            coordinates: points,
            padding: const EdgeInsets.all(36),
            maxZoom: 14,
          );
    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: initial,
            initialZoom: _userPosition != null || points.length == 1 ? 14 : 5,
            initialCameraFit: _userPosition == null ? fit : null,
            minZoom: 2,
            maxZoom: 19,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.italyguide',
            ),
            MarkerLayer(
              markers: [
                for (final place in markers)
                  Marker(
                    point: place.position!,
                    width: 42,
                    height: 48,
                    child: Tooltip(
                      message: place.name,
                      child: InkWell(
                        onTap: () => _showPlace(place),
                        child: Column(
                          children: [
                            if (place.photos.isNotEmpty)
                              ClipOval(
                                child: SizedBox(
                                  width: 26,
                                  height: 26,
                                  child: PlacePhoto(url: place.photos.first),
                                ),
                              ),
                            const Icon(
                              Icons.location_pin,
                              size: 22,
                              color: Color(0xff9b0633),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_userPosition case final position?)
                  Marker(
                    point: position,
                    width: 36,
                    height: 36,
                    child: const Tooltip(
                      message: 'Você está aqui',
                      child: Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 32,
                      ),
                    ),
                  ),
              ],
            ),
            const SimpleAttributionWidget(
              source: Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: null,
                tooltip: 'Minha localização',
                onPressed: _locating ? null : _locate,
                child: const Icon(Icons.my_location),
              ),
              FloatingActionButton.small(
                heroTag: null,
                tooltip: 'Ver todos os marcadores',
                onPressed: points.isEmpty
                    ? null
                    : () {
                        if (fit == null) {
                          _map.move(points.single, 14);
                        } else {
                          _map.fitCamera(fit);
                        }
                      },
                child: const Icon(Icons.fit_screen),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = _visiblePlaces;
    final signedIn = context.watch<SessionController>().signedIn;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorar lugares'),
        actions: [
          IconButton(
            tooltip: 'Recarregar',
            onPressed: _loading || _savingFavorites.isNotEmpty
                ? null
                : () => _load(),
            icon: const Icon(Icons.refresh),
          ),
          if (signedIn)
            IconButton(
              tooltip: 'Cadastrar lugar',
              onPressed: _categories.isEmpty || _loading ? null : _create,
              icon: const Icon(Icons.add_location_alt),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      labelText: 'Buscar lugares',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        tooltip: 'Limpar busca',
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          value: _category,
                          hint: const Text('Todas as categorias'),
                          items: [
                            const DropdownMenuItem(
                              child: Text('Todas as categorias'),
                            ),
                            for (final category in _categories)
                              DropdownMenuItem(
                                value: category.id,
                                child: Text(category.name),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _category = value),
                        ),
                      ),
                      if (signedIn)
                        IconButton(
                          tooltip: 'Somente favoritos',
                          isSelected: _favoritesOnly,
                          onPressed: () =>
                              setState(() => _favoritesOnly = !_favoritesOnly),
                          icon: const Icon(Icons.favorite_border),
                          selectedIcon: const Icon(Icons.favorite),
                        ),
                      IconButton(
                        tooltip: _mapVisible ? 'Ver lista' : 'Ver mapa',
                        onPressed: () =>
                            setState(() => _mapVisible = !_mapVisible),
                        icon: Icon(
                          _mapVisible ? Icons.list : Icons.map_outlined,
                        ),
                      ),
                      if (_mapVisible)
                        IconButton(
                          tooltip: 'Orientação do aparelho',
                          isSelected: _sensor != null,
                          onPressed: _toggleSensor,
                          icon: const Icon(Icons.screen_rotation_outlined),
                        ),
                    ],
                  ),
                  if (_mapVisible && _deviceFlat != null)
                    Text(
                      _deviceFlat!
                          ? 'Aparelho na horizontal'
                          : 'Aparelho inclinado',
                    ),
                  if (_favoritesError != null) Text(_favoritesError!),
                ],
              ),
            ),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Expanded(child: Center(child: Text(_error!)))
            else if (_mapVisible)
              Expanded(child: _buildMap(places))
            else if (places.isEmpty)
              const Expanded(
                child: Center(child: Text('Nenhum lugar encontrado.')),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: places.length,
                  itemBuilder: (context, index) {
                    final place = places[index];
                    return ListTile(
                      leading: SizedBox(
                        width: 48,
                        height: 48,
                        child: PlacePhoto(url: place.photos.firstOrNull),
                      ),
                      title: Text(place.name),
                      subtitle: Text(place.category),
                      onTap: () => _showPlace(place),
                      trailing: !signedIn
                          ? null
                          : IconButton(
                              tooltip: _favorites.contains(place.id)
                                  ? 'Remover favorito'
                                  : 'Favoritar',
                              onPressed:
                                  _savingFavorites.isNotEmpty ||
                                      _favoritesError != null
                                  ? null
                                  : () => _toggleFavorite(place),
                              icon: Icon(
                                _favorites.contains(place.id)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                              ),
                            ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
