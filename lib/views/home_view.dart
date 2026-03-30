import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/aqi_model.dart';
import '../viewmodels/route_viewmodel.dart';
import '../utils/aqi_helper.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _destController = TextEditingController();
  final MapController _mapController = MapController();
  bool _isInitCenter = false;

  @override
  void dispose() {
    _destController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onPlanRoute(RouteViewModel viewModel) {
    FocusScope.of(context).unfocus();
    if (_destController.text.isNotEmpty) {
      viewModel.planRoute(_destController.text).then((_) {
        // Fit bounds to route
        if (viewModel.routeCoordinates.isNotEmpty) {
          final bounds = LatLngBounds.fromPoints(viewModel.routeCoordinates);
          _mapController.fitCamera(CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(50.0),
          ));
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a destination')),
      );
    }
  }

  Future<void> _openGoogleMaps(LatLng origin, LatLng destination) async {
    final url = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}');
    
    // In Android 11+, canLaunchUrl requires AndroidManifest queries.
    // Instead of checking, simply launch to map or browser.
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps.')),
        );
      }
    }
  }

  void _showAqiDetails(BuildContext context, AqiModel aqiData) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white, // Forcing white background so text colors work 100% perfectly
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final color = AqiHelper.getAqiColor(aqiData.aqi);
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.air, color: color, size: 36),
                  const SizedBox(width: 12),
                  Text(
                    "AQI Level: ${aqiData.aqi}",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                AqiHelper.getHealthMessage(aqiData.aqi),
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 20),
              const Text("Pollutants Detail:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12, runSpacing: 12,
                children: [
                  _pollutantChip('PM2.5', aqiData.pm25),
                  _pollutantChip('PM10', aqiData.pm10),
                  _pollutantChip('CO', aqiData.co),
                  _pollutantChip('O3', aqiData.o3),
                  _pollutantChip('NO2', aqiData.no2),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _pollutantChip(String name, double value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade200)
      ),
      child: Text(
        "$name: ${value.toStringAsFixed(1)}", 
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<RouteViewModel>(
        builder: (context, viewModel, child) {
          // Center on origin automatically
          if (viewModel.origin != null && !_isInitCenter) {
            _isInitCenter = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _mapController.move(viewModel.origin!, 14.0);
            });
          }

          return Stack(
            children: [
              Container(
                color: const Color(0xFF111111), // Deep black void instead of grey when zoomed out
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: viewModel.origin ?? const LatLng(20.0, 77.0),
                    initialZoom: viewModel.origin != null ? 14.0 : 4.0,
                    minZoom: 2.5,
                    cameraConstraint: CameraConstraint.contain(
                      bounds: LatLngBounds(const LatLng(-90, -180), const LatLng(90, 180)),
                    ),
                  ),
                  children: [
                    TileLayer(
                      // Premium Dark Mode (Equivalent to Mapbox Dark)
                      urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                      subdomains: const ['a', 'b', 'c', 'd'],
                      userAgentPackageName: 'com.example.airquality',
                    ),
                    if (viewModel.routeCoordinates.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: viewModel.routeCoordinates,
                            strokeWidth: 6.0,
                            color: Colors.cyanAccent.withOpacity(0.9),
                          ),
                        ],
                      ),
                  
                  MarkerLayer(
                    markers: [
                      // Origin Marker
                      if (viewModel.origin != null)
                        Marker(
                          point: viewModel.origin!,
                          width: 50.0,
                          height: 50.0,
                          child: const Icon(Icons.my_location, color: Colors.blue, size: 35.0),
                        ),
                      // Destination Marker
                      if (viewModel.destination != null)
                         Marker(
                          point: viewModel.destination!,
                          width: 50.0,
                          height: 50.0,
                          child: const Icon(Icons.location_on, color: Colors.red, size: 40.0),
                        ),
                      // AQI Marker Points
                      ...viewModel.aqiPoints.map((point) {
                        final color = AqiHelper.getAqiColor(point.aqi.aqi);
                        return Marker(
                          point: point.position,
                          width: 60.0,
                          height: 60.0,
                          child: GestureDetector(
                            onTap: () => _showAqiDetails(context, point.aqi),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      point.aqi.aqi.toString(),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ],
              ),
            ),
              
              // Top Action Container (Search Bar + Error overlay)
              Positioned(
                top: MediaQuery.of(context).padding.top + 20,
                left: 16,
                right: 16,
                child: Column(
                  children: [
                    // Search Bar
                    Card(
                      elevation: 8,
                      color: Colors.grey.shade900, // Match the dark UI
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.grey),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _destController,
                                style: const TextStyle(color: Colors.white, fontSize: 16),
                                decoration: const InputDecoration(
                                  hintText: 'Where to?',
                                  hintStyle: TextStyle(color: Colors.white54),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) => _onPlanRoute(viewModel),
                              ),
                            ),
                            if (viewModel.isLoading)
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            else
                              IconButton(
                                icon: const Icon(Icons.directions, color: Colors.blue),
                                onPressed: () => _onPlanRoute(viewModel),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Area (Navigation Button)
              if (viewModel.origin != null && viewModel.destination != null)
                Positioned(
                  bottom: 30,
                  left: 16,
                  right: 16,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 8,
                    ),
                    icon: const Icon(Icons.map, size: 28),
                    label: const Text(
                      'Open Route in Google Maps',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _openGoogleMaps(viewModel.origin!, viewModel.destination!),
                  ),
                ),

              // Floating action button to center map
              if (viewModel.destination == null && viewModel.error == null)
               Positioned(
                  bottom: 30,
                  right: 20,
                  child: FloatingActionButton(
                    backgroundColor: Colors.white,
                    elevation: 4,
                    child: const Icon(Icons.my_location, color: Colors.blue),
                    onPressed: () {
                      if (viewModel.origin != null) {
                        _mapController.move(viewModel.origin!, 14.0);
                      }
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
