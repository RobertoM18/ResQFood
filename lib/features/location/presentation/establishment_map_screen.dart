import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../catalog/domain/catalog.dart';

class EstablishmentMapScreen extends StatefulWidget {
  const EstablishmentMapScreen({super.key});

  @override
  State<EstablishmentMapScreen> createState() => _EstablishmentMapScreenState();
}

class _EstablishmentMapScreenState extends State<EstablishmentMapScreen> {
  List<Establishment> places = [];
  Position? position;
  bool loading = true;
  bool locating = false;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final repo = context.read<CatalogRepository>();
      final result = <Establishment>[];

      for (int offset = 0; ; offset += CatalogFilter.pageSize) {
        final page = await repo.establishments(CatalogFilter(offset: offset));

        result.addAll(
          page.items.where((e) => e.latitude != null && e.longitude != null),
        );

        if (!page.hasMore) break;
      }

      if (!mounted) return;
      setState(() => places = result);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'No se pudieron cargar los establecimientos.');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _locate() async {
    if (locating) return;

    setState(() => locating = true);

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Activa el servicio de ubicación.');
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Permiso de ubicación no concedido.');
      }

      final value = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (mounted) setState(() => position = value);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo obtener tu ubicación. Revisa los permisos.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  double? distance(Establishment place) {
    final p = position;
    if (p == null) return null;

    return Geolocator.distanceBetween(
          p.latitude,
          p.longitude,
          place.latitude!,
          place.longitude!,
        ) /
        1000;
  }

  @override
  Widget build(BuildContext context) {
    final p = position;
    final sorted = [...places];

    if (p != null) {
      sorted.sort((a, b) => distance(a)!.compareTo(distance(b)!));
    }

    final center = p != null
        ? LatLng(p.latitude, p.longitude)
        : places.isNotEmpty
        ? LatLng(places.first.latitude!, places.first.longitude!)
        : const LatLng(0, 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Establecimientos cercanos'),
        actions: [
          IconButton(
            onPressed: loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Mi ubicación',
            onPressed: locating ? null : _locate,
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!))
          : Column(
              children: [
                if (locating) const LinearProgressIndicator(),
                Expanded(
                  flex: 3,
                  child: FlutterMap(
                    key: ValueKey('${center.latitude}:${center.longitude}'),
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: places.isEmpty && p == null ? 2 : 13,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'resqfood.app',
                      ),
                      MarkerLayer(
                        markers: [
                          for (final e in places)
                            Marker(
                              point: LatLng(e.latitude!, e.longitude!),
                              width: 48,
                              height: 48,
                              child: IconButton(
                                tooltip: e.name,
                                icon: const Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                  size: 36,
                                ),
                                onPressed: () => showDialog<void>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(e.name),
                                    content: Text(e.address),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Cerrar'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          if (p != null)
                            Marker(
                              point: LatLng(p.latitude, p.longitude),
                              child: const Icon(
                                Icons.my_location,
                                color: Colors.blue,
                                size: 30,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Text('© OpenStreetMap contributors'),
                Expanded(
                  flex: 2,
                  child: sorted.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay establecimientos con coordenadas.',
                          ),
                        )
                      : ListView(
                          children: [
                            for (final e in sorted)
                              ListTile(
                                leading: const Icon(Icons.storefront),
                                title: Text(e.name),
                                subtitle: Text(
                                  distance(e) == null
                                      ? e.address
                                      : '${e.address}\n${distance(e)!.toStringAsFixed(2)} km',
                                ),
                                trailing: const Icon(Icons.place),
                              ),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}
