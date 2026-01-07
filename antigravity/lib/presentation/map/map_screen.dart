import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/utils/haptic_utils.dart';
import '../common/async_value_widget.dart';
import 'map_controller.dart';
import '../../domain/entities/station.dart';

// Clustering removed due to unresolvable dependency conflicts with google_maps_flutter ^2.5.3

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  // Map State
  GoogleMapController? _mapController;
  
  // Custom Marker Icons
  BitmapDescriptor? _safeIcon;
  BitmapDescriptor? _semiCriticalIcon;
  BitmapDescriptor? _criticalIcon;
  BitmapDescriptor? _overExploitedIcon;
  BitmapDescriptor? _defaultIcon;

  // Filter State
  String? _selectedState;
  
  // Markers for the map
  Set<Marker> _markers = {};

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(20.5937, 78.9629), // Center of India
    zoom: 5,
  );

  @override
  void initState() {
    super.initState();
    _loadCustomMarkers();
  }
  
  // Method to update markers based on selected state without clustering
  void _updateMarkersForState(List<Station> stations) {
      if (_selectedState == null) {
          setState(() {
             _markers = {};
          });
          return;
      }
      
      final filtered = stations.where((s) => s.state == _selectedState).toList();
      final markerSet = filtered.map((station) {
          return Marker(
            markerId: MarkerId(station.id),
            position: LatLng(station.latitude, station.longitude),
            onTap: () => _showStationDetails(station),
            icon: _getIconForStatus(station.status),
          );
      }).toSet();
      
      setState(() {
          _markers = markerSet;
      });
      
      _fitBounds(filtered);
  }

  Future<void> _loadCustomMarkers() async {
    _safeIcon = await _bitmapDescriptorFromCanvas(Colors.green);
    _semiCriticalIcon = await _bitmapDescriptorFromCanvas(Colors.yellow.shade700);
    _criticalIcon = await _bitmapDescriptorFromCanvas(Colors.orange);
    _overExploitedIcon = await _bitmapDescriptorFromCanvas(Colors.red);
    _defaultIcon = await _bitmapDescriptorFromCanvas(Colors.blue);
    setState(() {});
  }

  Future<BitmapDescriptor> _bitmapDescriptorFromCanvas(Color color) async {
    final Uint8List markerIcon = await _getBytesFromCanvas(color, 40, 40);
    return BitmapDescriptor.fromBytes(markerIcon);
  }

  Future<Uint8List> _getBytesFromCanvas(Color color, int width, int height) async {
    final PictureRecorder pictureRecorder = PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..color = color;
    final Radius radius = Radius.circular(width / 2);

    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0.0, 0.0, width.toDouble(), height.toDouble()),
          topLeft: radius,
          topRight: radius,
          bottomLeft: radius,
          bottomRight: radius,
        ),
        paint);
    
    // Add a white border
    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
      
    canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0.0, 0.0, width.toDouble(), height.toDouble()),
          topLeft: radius,
          topRight: radius,
          bottomLeft: radius,
          bottomRight: radius,
        ),
        borderPaint);

    final img = await pictureRecorder.endRecording().toImage(width, height);
    final data = await img.toByteData(format: ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  BitmapDescriptor _getIconForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'over-exploitation':
        return _overExploitedIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      case 'critical':
        return _criticalIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      case 'semi critical':
        return _semiCriticalIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);
      case 'safe':
      case 'normal': // Fallback for old data
        return _safeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      default:
        return _defaultIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure);
    }
  }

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
          final availableStates = stations.map((s) => s.state).toSet().toList()..sort();
          
          return Stack(
            children: [
              // Map Layer
              RepaintBoundary(
                child: GoogleMap(
                  initialCameraPosition: _initialPosition,
                  markers: _markers,
                  style: _mapStyle, // Use new API as we are back to ^2.5.3
                  onMapCreated: (controller) {
                    _mapController = controller;
                    // controller.setMapStyle(_mapStyle); // Handled by style property
                  },
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                ),
              ),
              
              // State Filter Dropdown
              Positioned(
                top: 100, // Below AppBar
                left: 16,
                right: 16,
                child: _buildStateFilter(availableStates, stations),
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
                          _mapController?.animateCamera(CameraUpdate.zoomIn());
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
                          _mapController?.animateCamera(CameraUpdate.zoomOut());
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
                           _mapController?.animateCamera(
                              CameraUpdate.newCameraPosition(_initialPosition));
                          HapticUtils.mediumImpact();
                        },
                        backgroundColor: Theme.of(context).colorScheme.primary,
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

  Widget _buildStateFilter(List<String> availableStates, List<Station> allStations) {
     return Card(
       color: Colors.white.withValues(alpha: 0.95),
       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
       elevation: 4,
       child: Padding(
         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
         child: DropdownButtonHideUnderline(
           child: DropdownButton<String>(
             isExpanded: true,
             hint: const Text('Select State to View Stations', style: TextStyle(fontWeight: FontWeight.w600)),
             value: _selectedState,
             icon: const Icon(Icons.arrow_drop_down_circle, color: Colors.blue),
             items: [
               const DropdownMenuItem(value: null, child: Text('No State Selected (Clear Map)')),
               ...availableStates.map((state) => DropdownMenuItem(
                 value: state,
                 child: Text(state),
               )),
             ],
             onChanged: (val) {
               setState(() {
                 _selectedState = val;
                 
                  if (val != null) {
                    final filtered = allStations.where((s) => s.state == val).toList();
                    final markerSet = filtered.map((station) {
                          return Marker(
                            markerId: MarkerId(station.id),
                            position: LatLng(station.latitude, station.longitude),
                            onTap: () => _showStationDetails(station),
                            icon: _getIconForStatus(station.status),
                          );
                      }).toSet();
                      _markers = markerSet;
                    _fitBounds(filtered);
                 } else {
                    _markers = {};
                    _mapController?.animateCamera(CameraUpdate.newCameraPosition(_initialPosition));
                 }
               });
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
                     backgroundColor: _getStatusColor(station.status).withValues(alpha: 0.2),
                     child: Icon(Icons.water_drop, color: _getStatusColor(station.status)),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text(station.name, 
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                         Text('ID: ${station.code}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                       ],
                     ),
                   ),
                   const SizedBox(width: 8),
                   Chip(
                     label: Text(station.status.toUpperCase(), 
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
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
                   _detailItem(Icons.waves, 'Water Level', '${station.latestWaterLevel} m'),
                   _detailItem(Icons.update, 'Last Updated', station.lastUpdatedAt.toString().split(' ')[0]),
                 ],
               ),
               const SizedBox(height: 20),
               Container(
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(
                   color: Colors.grey.shade100,
                   borderRadius: BorderRadius.circular(8),
                   border: Border.all(color: Colors.grey.shade300)
                 ),
                 child: Row(
                   children: [
                     Icon(Icons.location_city, color: Colors.blueGrey.shade400, size: 20),
                     const SizedBox(width: 12),
                     const Text('District: ', style: TextStyle(fontWeight: FontWeight.w600)),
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
                   border: Border.all(color: Colors.grey.shade300)
                 ),
                 child: Row(
                   children: [
                     Icon(Icons.map, color: Colors.blueGrey.shade400, size: 20),
                     const SizedBox(width: 12),
                     const Text('State: ', style: TextStyle(fontWeight: FontWeight.w600)),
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
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'over-exploitation': return Colors.red;
      case 'critical': return Colors.orange;
      case 'semi critical': return Colors.yellow.shade700;
      case 'safe': 
      case 'normal': return Colors.green;
      default: return Colors.blue;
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
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(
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
        Icon(Icons.circle,
            color: color, size: 12),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black)),
      ],
    );
  }

  void _fitBounds(List<Station> stations) {
    if (stations.isEmpty) return;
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

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.5, minLng - 0.5),
          northeast: LatLng(maxLat + 0.5, maxLng + 0.5),
        ),
        50, // padding
      ),
    );
  }

  // Light Map Style (Default)
  static const String _mapStyle = '[]';
}
