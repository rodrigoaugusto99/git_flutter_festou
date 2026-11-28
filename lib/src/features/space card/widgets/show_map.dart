import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:festou/src/features/space%20card/widgets/dialog_map.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ShowMap extends StatefulWidget {
  final bool zoomControlsEnabled;
  final bool scrollGesturesEnabled;
  final bool zoomGesturesEnabled;
  final double height;
  final double width;
  final SpaceModel space;
  final bool x;
  const ShowMap({
    super.key,
    required this.space,
    required this.scrollGesturesEnabled,
    required this.zoomControlsEnabled,
    required this.zoomGesturesEnabled,
    required this.height,
    required this.width,
    required this.x,
  });

  @override
  State<ShowMap> createState() => _ShowMapState();
}

class _ShowMapState extends State<ShowMap> {
  static const _bg = Color(0xFFFAF7FC);
  static const _accent = Color(0xFF7C3AED);
  static const _fallback = LatLng(-22.9068, -43.1729); // Rio de Janeiro

  GoogleMapController? mapController;
  LatLng? selectedLocation;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _resolveLocation();
  }

  @override
  void dispose() {
    mapController?.dispose();
    mapController = null;
    super.dispose();
  }

  bool _hasStoredCoordinates() {
    return widget.space.latitude != 0.0 && widget.space.longitude != 0.0;
  }

  Future<void> _resolveLocation() async {
    if (_hasStoredCoordinates()) {
      final coords = LatLng(widget.space.latitude, widget.space.longitude);
      if (!mounted) return;
      setState(() {
        selectedLocation = coords;
        _loading = false;
        _failed = false;
      });
      await _moveCamera(coords);
      return;
    }

    await _geocodeFromAddress();
  }

  Future<void> _geocodeFromAddress() async {
    try {
      final parts = <String>[
        if (widget.space.logradouro.trim().isNotEmpty) widget.space.logradouro,
        if (widget.space.numero.trim().isNotEmpty) widget.space.numero,
        if (widget.space.bairro.trim().isNotEmpty) widget.space.bairro,
        if (widget.space.cidade.trim().isNotEmpty) widget.space.cidade,
      ];

      if (parts.isEmpty) {
        log('Nenhum dado de endereço fornecido.');
        if (!mounted) return;
        setState(() {
          selectedLocation = _fallback;
          _loading = false;
          _failed = true;
        });
        return;
      }

      final fullAddress = parts.join(', ');
      final locations = await locationFromAddress(fullAddress);

      if (!mounted) return;

      if (locations.isNotEmpty) {
        final coordinates = LatLng(
          locations.first.latitude,
          locations.first.longitude,
        );
        setState(() {
          selectedLocation = coordinates;
          _loading = false;
          _failed = false;
        });
        await _moveCamera(coordinates);
      } else {
        log('Nenhum resultado encontrado para o endereço: $fullAddress');
        setState(() {
          selectedLocation = _fallback;
          _loading = false;
          _failed = true;
        });
      }
    } catch (e) {
      log('Erro ao obter coordenadas a partir do endereço: $e');
      if (!mounted) return;
      setState(() {
        selectedLocation = _fallback;
        _loading = false;
        _failed = true;
      });
    }
  }

  Future<void> _moveCamera(LatLng coordinates) async {
    final controller = mapController;
    if (controller == null) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(coordinates, 13.5),
      );
    } catch (e) {
      log('Erro ao mover câmera do mapa: $e');
    }
  }

  Future<void> _onMapCreated(GoogleMapController controller) async {
    mapController = controller;
    if (selectedLocation != null) {
      // Garante o posicionamento mesmo se o mapa montou antes do animate.
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await _moveCamera(selectedLocation!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: widget.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.0),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Stack(
          children: [
            if (_loading || selectedLocation == null)
              Container(
                color: _bg,
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: _accent,
                  ),
                ),
              )
            else
              GoogleMap(
                key: ValueKey(
                  '${selectedLocation!.latitude}_${selectedLocation!.longitude}',
                ),
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(
                  target: selectedLocation!,
                  zoom: 13.5,
                ),
                circles: {
                  Circle(
                    circleId: const CircleId('locationCircle'),
                    center: selectedLocation!,
                    radius: 1000,
                    strokeWidth: 0,
                    fillColor: Colors.red.withOpacity(0.3),
                    strokeColor: Colors.red,
                  ),
                },
                zoomControlsEnabled: widget.zoomControlsEnabled,
                scrollGesturesEnabled: widget.scrollGesturesEnabled,
                zoomGesturesEnabled: widget.zoomGesturesEnabled,
                myLocationButtonEnabled: false,
                compassEnabled: false,
                mapToolbarEnabled: false,
              ),
            if (_failed && !_loading)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Não foi possível localizar o endereço exato.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF8A8096),
                    ),
                  ),
                ),
              ),
            Visibility(
              visible: widget.x,
              child: const Positioned(
                left: 25,
                right: 25,
                top: 20,
                child: DialogMap(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
