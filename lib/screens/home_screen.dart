import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../models/fair.dart';
import '../models/participation_record.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Fair> fairs = const [
    Fair(
      name: 'Education Fair 2026',
      locationName: 'Johor Bahru City Square',
      points: 10,
      coordinates: LatLng(1.4927, 103.7414),
      radiusInMeters: 300,
    ),
    Fair(
      name: 'Career Expo 2026',
      locationName: 'Persada Johor',
      points: 15,
      coordinates: LatLng(1.4655, 103.7640),
      radiusInMeters: 300,
    ),
    Fair(
      name: 'Job Fair 2026',
      locationName: 'Mid Valley Southkey',
      points: 20,
      coordinates: LatLng(1.4920, 103.7770),
      radiusInMeters: 300,
    ),
    Fair(
      name: 'Job Fair 2026',
      locationName: 'Southern University College',
      points: 50,
      coordinates: LatLng(1.5336, 103.6819),
      radiusInMeters: 300,
    ),
    Fair(
      name: 'Job Fair 2026',
      locationName: 'Taman Dato Chellam',
      points: 1000,
      coordinates: LatLng(1.5772, 103.8172),
      radiusInMeters: 300,
    ),
  ];

  Position? currentPosition;
  String currentAddress = 'Getting address...';
  Fair? nearestFair;
  double distanceToNearestFair = 0.0;
  bool isAtFair = false;
  int totalPoints = 0;
  bool isLoading = true;
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    initializeData();
  }

  Future<void> initializeData() async {
    await loadTotalPoints();
    await getLocationAndValidate();
  }

  Future<void> loadTotalPoints() async {
    final points = await StorageService.getTotalPoints();
    setState(() {
      totalPoints = points;
    });
  }

  Future<void> getLocationAndValidate() async {
  try {
    final position = await LocationService.getCurrentLocation();
    final address = await LocationService.getAddressFromCoordinates(
      position.latitude,
      position.longitude,
    );

    final fair = findNearestFair(position);
    final distance = LocationService.calculateDistanceInMeters(
      startLatitude: position.latitude,
      startLongitude: position.longitude,
      endLatitude: fair.coordinates.latitude,
      endLongitude: fair.coordinates.longitude,
    );

    setState(() {
      currentPosition = position;
      currentAddress = address;
      nearestFair = fair;
      distanceToNearestFair = distance;
      isAtFair = distance <= fair.radiusInMeters;
      isLoading = false;
    });
  } catch (e) {
    setState(() {
      currentAddress = e.toString();
      isLoading = false;
    });
  }
}

  Fair findNearestFair(Position position) {
    Fair nearest = fairs.first;
    double minDistance = double.infinity;

    for (final fair in fairs) {
      final distance = LocationService.calculateDistanceInMeters(
        startLatitude: position.latitude,
        startLongitude: position.longitude,
        endLatitude: fair.coordinates.latitude,
        endLongitude: fair.coordinates.longitude,
      );

      if (distance < minDistance) {
        minDistance = distance;
        nearest = fair;
      }
    }

    return nearest;
  }

  Future<void> joinFair() async {
    if (!isAtFair || nearestFair == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You are not within the fair area.'),
        ),
      );
      return;
    }

    final formattedTime = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    final record = ParticipationRecord(
      fairName: nearestFair!.name,
      points: nearestFair!.points,
      timestamp: formattedTime,
    );

    await StorageService.saveParticipation(record);
    await loadTotalPoints();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Successfully joined ${nearestFair!.name} and earned ${nearestFair!.points} points!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userLatLng = currentPosition != null
        ? LatLng(currentPosition!.latitude, currentPosition!.longitude)
        : const LatLng(1.4927, 103.7414);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fair Attendance Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: getLocationAndValidate,
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : currentPosition == null || nearestFair == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      currentAddress,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 300,
                        child: FlutterMap(
                          mapController: mapController,
                          options: MapOptions(
                            initialCenter: userLatLng,
                            initialZoom: 15,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.fair_participation_app',
                            ),
                            CircleLayer(
                              circles: [
                                CircleMarker(
                                  point: nearestFair!.coordinates,
                                  radius: nearestFair!.radiusInMeters,
                                  useRadiusInMeter: true,
                                  color: Colors.blue.withOpacity(0.2),
                                  borderColor: Colors.blue,
                                  borderStrokeWidth: 2,
                                ),
                              ],
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: userLatLng,
                                  width: 80,
                                  height: 80,
                                  child: const Column(
                                    children: [
                                      Icon(
                                        Icons.person_pin_circle,
                                        color: Colors.red,
                                        size: 40,
                                      ),
                                      Text(
                                        'You',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Marker(
                                  point: nearestFair!.coordinates,
                                  width: 120,
                                  height: 80,
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        color: Colors.green,
                                        size: 40,
                                      ),
                                      Text(
                                        nearestFair!.name,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current Address',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(currentAddress),
                            const SizedBox(height: 16),

                            const Text(
                              'Nearest Fair Information',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Name: ${nearestFair!.name}'),
                                    const SizedBox(height: 6),
                                    Text('Location: ${nearestFair!.locationName}'),
                                    const SizedBox(height: 6),
                                    Text('Points: ${nearestFair!.points}'),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Distance: ${distanceToNearestFair.toStringAsFixed(2)} meters',
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Text('Status: '),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isAtFair
                                                ? Colors.green
                                                : Colors.red,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            isAtFair ? 'At Fair' : 'Not At Fair',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: joinFair,
                                child: const Text('Join Fair'),
                              ),
                            ),
                            const SizedBox(height: 16),

                            Card(
                              color: Colors.amber.shade100,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total Points Earned',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '$totalPoints',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.deepOrange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}