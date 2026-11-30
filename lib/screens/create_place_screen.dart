import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../services/device_location.dart';
import '../services/guide_api.dart';

class CreatePlaceScreen extends StatefulWidget {
  const CreatePlaceScreen({
    super.key,
    required this.api,
    required this.token,
    required this.categories,
  });

  final GuideApi api;
  final String token;
  final List<Category> categories;

  @override
  State<CreatePlaceScreen> createState() => _CreatePlaceScreenState();
}

class _CreatePlaceScreenState extends State<CreatePlaceScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  final _picker = ImagePicker();
  int? _category;
  int? _createdId;
  XFile? _photo;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [_name, _description, _latitude, _longitude]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // A mesma função recebe a origem da foto, que pode ser a câmera ou a galeria.
  Future<void> _choose(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file != null && mounted) setState(() => _photo = file);
    } on Exception {
      if (mounted) _message('Não foi possível acessar a foto.');
    }
  }

  // Preencho latitude e longitude com o GPS. Também dá para informar os valores à mão.
  Future<void> _locate() async {
    setState(() => _busy = true);
    try {
      final point = await currentLocation();
      if (!mounted) return;
      _latitude.text = point.latitude.toString();
      _longitude.text = point.longitude.toString();
    } on Exception catch (error) {
      if (mounted) {
        _message(error is GuideException ? error.message : 'GPS indisponível.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  double? _number(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  // Depois de validar o formulário, cadastro o lugar e envio a foto para a galeria dele.
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final photo = _photo;
    if (photo == null) {
      _message('Adicione uma foto para cadastrar o lugar.');
      return;
    }
    setState(() => _busy = true);
    try {
      // Guardo o ID para reenviar só a foto se o envio falhar depois do cadastro.
      _createdId ??= await widget.api.createPlace(
        widget.token,
        _name.text.trim(),
        _description.text.trim(),
        _category!,
        LatLng(_number(_latitude.text)!, _number(_longitude.text)!),
      );
      await widget.api.uploadPhoto(widget.token, _createdId!, photo);
      if (mounted) Navigator.pop(context, true);
    } on Exception catch (error) {
      if (mounted) {
        final reason = error is GuideException
            ? error.message
            : 'Falha ao salvar.';
        _message(
          _createdId == null
              ? reason
              : 'Lugar salvo. Tente enviar a foto novamente. $reason',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    double? max,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      enabled: !_busy && _createdId == null,
      keyboardType: max == null
          ? TextInputType.text
          : const TextInputType.numberWithOptions(decimal: true, signed: true),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return 'Campo obrigatório.';
        if (max == null) return null;
        final number = _number(value);
        return number == null || !number.isFinite || number.abs() > max
            ? 'Coordenada inválida.'
            : null;
      },
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Cadastrar lugar')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _text(_name, 'Nome'),
            _text(_description, 'Descrição'),
            DropdownButtonFormField<int>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Categoria'),
              items: [
                for (final category in widget.categories)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
              ],
              onChanged: _busy || _createdId != null
                  ? null
                  : (value) => _category = value,
              validator: (value) =>
                  value == null ? 'Escolha a categoria.' : null,
            ),
            const SizedBox(height: 16),
            _text(_latitude, 'Latitude', max: 90),
            _text(_longitude, 'Longitude', max: 180),
            OutlinedButton.icon(
              onPressed: _busy || _createdId != null ? null : _locate,
              icon: const Icon(Icons.my_location),
              label: const Text('Usar minha localização'),
            ),
            if (_photo != null) Text('Foto: ${_photo!.name}'),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _choose(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeria'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _choose(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Câmera'),
                ),
              ],
            ),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(
                _createdId == null ? 'Salvar lugar' : 'Reenviar foto',
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
          ],
        ),
      ),
    ),
  );
}
