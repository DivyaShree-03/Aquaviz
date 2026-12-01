import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/utils/haptic_utils.dart';
import '../common/async_value_widget.dart';
// Hide the app's own MapController (map_controller.dart) so it does not
// clash with flutter_map's MapController, which is the one this screen uses.
import 'map_controller.dart' hide MapController;
import '../../domain/entities/station.dart';

// Map engine: flutter_map (open-source Leaflet equivalent) + OpenStreetMap
// tiles. No API key, no billing. Stations are grouped with
// flutter_map_marker_cluster: count bubbles when zoomed out, individual
// pins when zoomed in, so all ~5200 DWL stations can be shown at once.

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  // Map State
  final MapController _mapController = MapController();
  bool _mapReady = false;

  // Filter State (null = show every station in India)
  String? _selectedState;

  static const LatLng _indiaCenter = LatLng(20.5937, 78.9629);
  static const double _indiaZoom = 5;

  @override
  Widget build(BuildContext context) {
    final stationsAsync = ref.watch(mapControllerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Station Map'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.7),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      body: AsyncValueWidget(
        value: stationsAsync,
        data: (stations) {
          // Derived State for Dropdown
          final availableStates =
              stations.map((s) => s.state).toSet().toList()..sort();

          // Stations shown on the map: all of them by default, or only the
          // selected state. Clustering keeps 5200+ pins smooth.
          final visibleStations = _selectedState == null
              ? stations
              : stations.where((s) => s.state == _selectedState).toList();

          return Stack(
            children: [
              // Map Layer
              RepaintBoundary(
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _indiaCenter,
                    initialZoom: _indiaZoom,
                    minZoom: 4,
                    maxZoom: 18,
                    onMapReady: () {
                      _mapReady = true;
                    },
                  ),
                  children: [
                    // Base map: OpenStreetMap raster tiles (free, no key).
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'in.gov.antigravity.antigravity',
                    ),

                    // Station pins. Zoomed in past state level (zoom 8+):
                    // every station is its own exact pin. Zoomed further out
                    // the pins merge into small plain dots (no count numbers)
                    // so 5200 stations stay smooth; tap a dot to zoom in.
                    MarkerClusterLayerWidget(
                      options: MarkerClusterLayerOptions(
                        maxClusterRadius: 60,
                        size: const Size(14, 14),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(50),
                        disableClusteringAtZoom: 8,
                        zoomToBoundsOnClick: true,
                        spiderfyCluster: false,
                        markerChildBehavior: true,
                        markers:
                            visibleStations.map(_buildStationMarker).toList(),
                        builder: (context, clusteredMarkers) {
                          return _buildClusterDot();
                        },
                      ),
                    ),

                    // OpenStreetMap's license requires this credit line, so it
                    // must stay (Google Maps shows its own credit the same
                    // way). Kept as small and subtle as possible.
                    const SimpleAttributionWidget(
                      source: Text(
                        'OpenStreetMap contributors',
                        style: TextStyle(fontSize: 9, color: Colors.black45),
                      ),
                      backgroundColor: Color(0x80FFFFFF),
                    ),
                  ],
                ),
              ),

              // State Filter Dropdown
              Positioned(
                top: 100, // Below AppBar
                left: 16,
                right: 16,
                child: _buildStateFilter(availableStates),
              ),

              // Custom Controls (Right Side)
              Positioned(
                right: 16,
                bottom: 100,
                child: RepaintBoundary(
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'zoom_in',
                        onPressed: () {
                          _zoomBy(1);
                          HapticUtils.selectionClick();
                        },
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        child: const Icon(Icons.add),
                      ).animate().scale(delay: 400.ms, duration: 300.ms),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'zoom_out',
                        onPressed: () {
                          _zoomBy(-1);
                          HapticUtils.selectionClick();
                        },
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        child: const Icon(Icons.remove),
                      ).animate().scale(delay: 500.ms, duration: 300.ms),
                      const SizedBox(height: 16),
                      FloatingActionButton(
                        heroTag: 'my_location',
                        onPressed: () {
                          _mapController.move(_indiaCenter, _indiaZoom);
                          HapticUtils.mediumImpact();
                        },
                        backgroundColor:
                            Theme.of(context).colorScheme.primary,
                        child: const Icon(Icons.my_location),
                      ).animate().scale(delay: 600.ms, duration: 300.ms),
                    ],
                  ),
                ),
              ),

              Positioned(
                left: 16,
                bottom: 32,
                child: _buildLegend(),
              ),
            ],
          );
        },
      ),
    );
  }

  void _zoomBy(double delta) {
    if (!_mapReady) return;
    final camera = _mapController.camera;
    _mapController.move(camera.center, camera.zoom + delta);
  }

  // One tappable pin per station. The color still encodes the water-level
  // status, and tapping opens the same details sheet as before.
  Marker _buildStationMarker(Station station) {
    return Marker(
      key: ValueKey(station.id),
      point: LatLng(station.latitude, station.longitude),
      width: 36,
      height: 36,
      // Pin tip sits on the station coordinates, not the icon center.
      alignment: Alignment.bottomCenter,
      child: GestureDetector(
        onTap: () => _showStationDetails(station),
        child: Icon(
          Icons.location_on,
          size: 36,
          color: _getStatusColor(station.status),
          shadows: const [
            Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
      ),
    );
  }

  // A small plain dot shown where stations overlap when zoomed far out.
  // No count number, per the app's design.
  Widget _buildClusterDot() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
  }

  Widget _buildStateFilter(List<String> availableStates) {
    return Card(
      color: Colors.white.withValues(alpha: 0.95),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            hint: const Text('Filter by State (optional)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            value: _selectedState,
            icon: const Icon(Icons.arrow_drop_down_circle, color: Colors.blue),
            items: [
              const DropdownMenuItem(
                  value: null, child: Text('All of India (all stations)')),
              ...availableStates.map((state) => DropdownMenuItem(
                    value: state,
                    child: Text(state),
                  )),
            ],
            onChanged: (val) {
              setState(() {
                _selectedState = val;
              });
              if (val == null) {
                _mapController.move(_indiaCenter, _indiaZoom);
              } else {
                final stations =
                    ref.read(mapControllerProvider).valueOrNull ?? [];
                _fitBounds(
                    stations.where((s) => s.state == val).toList());
              }
            },
          ),
        ),
      ),
    ).animate().slideY(begin: -1, end: 0, duration: 400.ms, curve: Curves.easeOut);
  }

  void _showStationDetails(Station station) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor:
                        _getStatusColor(station.status).withValues(alpha: 0.2),
                    child: Icon(Icons.water_drop,
                        color: _getStatusColor(station.status)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(station.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('ID: ${station.code}',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(station.status.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                    backgroundColor: _getStatusColor(station.status),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const Divider(height: 30),

              // Details Grid
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _detailItem(
                      Icons.waves, 'Water Level', '${station.latestWaterLevel} m'),
                  _detailItem(Icons.update, 'Last Updated',
                      station.lastUpdatedAt.toString().split(' ')[0]),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300)),
                child: Row(
                  children: [
                    Icon(Icons.location_city,
                        color: Colors.blueGrey.shade400, size: 20),
                    const SizedBox(width: 12),
                    const Text('District: ',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(station.district),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300)),
                child: Row(
                  children: [
                    Icon(Icons.map, color: Colors.blueGrey.shade400, size: 20),
                    const SizedBox(width: 12),
                    const Text('State: ',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(station.state),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Theme.of(context).primaryColor),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'over-exploitation':
        return Colors.red;
      case 'critical':
        return Colors.orange;
      case 'semi critical':
        return Colors.yellow.shade700;
      case 'safe':
      case 'normal':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  Widget _buildLegend() {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Water Levels',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                ),
                const SizedBox(height: 8),
                _buildLegendItem('Safe', Colors.green),
                const SizedBox(height: 4),
                _buildLegendItem('Semi Critical', Colors.yellow.shade700),
                const SizedBox(height: 4),
                _buildLegendItem('Critical', Colors.orange),
                const SizedBox(height: 4),
                _buildLegendItem('Over-Exploited', Colors.red),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(
        begin: 1, end: 0, duration: 500.ms, curve: Curves.easeOutBack);
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, color: color, size: 12),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black)),
      ],
    );
  }

  void _fitBounds(List<Station> stations) {
    if (stations.isEmpty || !_mapReady) return;
    double minLat = stations.first.latitude;
    double maxLat = stations.first.latitude;
    double minLng = stations.first.longitude;
    double maxLng = stations.first.longitude;

    for (final station in stations) {
      if (station.latitude < minLat) minLat = station.latitude;
      if (station.latitude > maxLat) maxLat = station.latitude;
      if (station.longitude < minLng) minLng = station.longitude;
      if (station.longitude > maxLng) maxLng = station.longitude;
    }

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(
          LatLng(minLat - 0.5, minLng - 0.5),
          LatLng(maxLat + 0.5, maxLng + 0.5),
        ),
        padding: const EdgeInsets.all(60),
        maxZoom: 12,
      ),
    );
  }
}
