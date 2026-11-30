import 'package:flutter/material.dart';

class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.place_outlined)),
    );
    final imageUrl = url;
    if (imageUrl == null) return placeholder;
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
