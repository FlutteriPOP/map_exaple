import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../data/sample_users.dart';
import '../models/user.dart';
import '../services/location_service.dart';
import '../services/maps_service.dart';

class MapController extends GetxController {
  GoogleMapController? mapController;
  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxSet<Polyline> polylines = <Polyline>{}.obs;
  final Rx<LatLng?> currentLocation = Rx<LatLng?>(null);
  final Rx<LatLng?> selectedUserLocation = Rx<LatLng?>(null);
  final Rx<User?> selectedUser = Rx<User?>(null);
  final Rx<User?> routeStartUser = Rx<User?>(null);
  final Rx<User?> routeEndUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isGettingLocation = false.obs;
  final RxSet<User> displayedUsers = <User>{}.obs;

  final List<User> users = SampleUsers.getUsers();
  final Map<String, BitmapDescriptor> _markerCache = {};

  @override
  void onInit() {
    super.onInit();
    displayedUsers.addAll(users);
    _addUserMarkers();
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  Future<BitmapDescriptor> _createUserMarker(User user) async {
    if (_markerCache.containsKey(user.id)) {
      return _markerCache[user.id]!;
    }

    final markerIcon = BitmapDescriptor.fromBytes(
      await _getMarkerIconBytes(user),
    );
    _markerCache[user.id] = markerIcon;
    return markerIcon;
  }

  Future<Uint8List> _getMarkerIconBytes(User user) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final size = Size(100.0, 120.0);

    // Draw white background circle
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(50, 50), 35, paint);

    // Draw border
    final borderPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(Offset(50, 50), 33, borderPaint);

    // Try to load user profile image
    try {
      final imageProvider = NetworkImage(user.profileImageUrl);
      final imageStream = imageProvider.resolve(
        const ImageConfiguration(size: Size(60, 60)),
      );
      final completer = Completer<ui.Image>();

      imageStream.addListener(
        ImageStreamListener((ImageInfo info, _) {
          completer.complete(info.image);
        }),
      );

      final ui.Image profileImage = await completer.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () => throw TimeoutException('Image load timeout'),
      );

      // Draw circular profile image
      final clipPath = Path()
        ..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 30));
      canvas.clipPath(clipPath);

      final paintImage = Paint();
      final destRect = Rect.fromCircle(
        center: const Offset(50, 50),
        radius: 30,
      );
      final srcRect = Rect.fromLTWH(
        0,
        0,
        profileImage.width.toDouble(),
        profileImage.height.toDouble(),
      );

      canvas.drawImageRect(profileImage, srcRect, destRect, paintImage);
      canvas.restore();
    } catch (e) {
      // Fallback to drawing initial if image fails to load
      final textPainter = TextPainter(
        text: TextSpan(
          text: user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
          style: const TextStyle(
            color: Colors.blue,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(50 - textPainter.width / 2, 50 - textPainter.height / 2),
      );
    }

    // Draw user name below
    final namePainter = TextPainter(
      text: TextSpan(
        text: user.name.split(' ').first,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    namePainter.layout();

    // Draw background for name
    final nameBgPaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    final nameBgRect = Rect.fromLTWH(10, 85, 80, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(nameBgRect, const Radius.circular(4)),
      nameBgPaint,
    );

    namePainter.paint(canvas, Offset(50 - namePainter.width / 2, 88));

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _addUserMarkers() async {
    for (User user in users) {
      try {
        final customIcon = await _createUserMarker(user);
        final marker = Marker(
          markerId: MarkerId(user.id),
          position: LatLng(user.latitude, user.longitude),
          infoWindow: InfoWindow(
            title: user.name,
            snippet: 'Tap to view profile',
          ),
          icon: customIcon,
          onTap: () {
            selectedUser.value = user;
            selectedUserLocation.value = LatLng(user.latitude, user.longitude);
            _showUserProfileBottomSheet(user);
          },
        );
        markers.add(marker);
      } catch (e) {
        // Fallback to default marker if custom marker fails
        final marker = Marker(
          markerId: MarkerId(user.id),
          position: LatLng(user.latitude, user.longitude),
          infoWindow: InfoWindow(
            title: user.name,
            snippet: 'Tap to view profile',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          onTap: () {
            selectedUser.value = user;
            selectedUserLocation.value = LatLng(user.latitude, user.longitude);
            _showUserProfileBottomSheet(user);
          },
        );
        markers.add(marker);
      }
    }
  }

  void _showUserProfileBottomSheet(User user) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: CachedNetworkImageProvider(
                    user.profileImageUrl,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: ${user.id}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 8),
                Text(
                  'Lat: ${user.latitude.toStringAsFixed(4)}, Lng: ${user.longitude.toStringAsFixed(4)}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      centerOnUser(user);
                    },
                    icon: const Icon(Icons.center_focus_strong),
                    label: const Text('Center on Map'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                    label: const Text('Close'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void centerOnUser(User user) {
    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(user.latitude, user.longitude),
            zoom: 15.0,
          ),
        ),
      );
      selectedUser.value = user;
      selectedUserLocation.value = LatLng(user.latitude, user.longitude);
    }
  }

  Future<void> getCurrentLocation() async {
    isGettingLocation.value = true;
    try {
      final position = await LocationService.getCurrentLocation();
      if (position != null) {
        currentLocation.value = LatLng(position.latitude, position.longitude);

        // Add current location marker
        final currentMarker = Marker(
          markerId: const MarkerId('current_location'),
          position: currentLocation.value!,
          infoWindow: const InfoWindow(title: 'Your Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        );
        markers.add(currentMarker);

        // Center map on current location
        if (mapController != null) {
          mapController!.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: currentLocation.value!, zoom: 15.0),
            ),
          );
        }
      }
    } finally {
      isGettingLocation.value = false;
    }
  }

  Future<void> showRouteBetweenUsers(User startUser, User endUser) async {
    if (startUser.id == endUser.id) {
      Get.snackbar('Error', 'Please select two different users');
      return;
    }

    isLoading.value = true;
    routeStartUser.value = startUser;
    routeEndUser.value = endUser;

    try {
      // Clear existing polylines
      polylines.clear();

      // Get route coordinates
      final routeData = await MapsService.getRouteBetweenPoints(
        LatLng(startUser.latitude, startUser.longitude),
        LatLng(endUser.latitude, endUser.longitude),
      );

      if (routeData != null && routeData.isNotEmpty) {
        final polyline = Polyline(
          polylineId: PolylineId('route_${startUser.id}_${endUser.id}'),
          color: Colors.blue,
          width: 5,
          points: routeData,
        );
        polylines.add(polyline);

        // Adjust camera to show the entire route
        if (mapController != null && routeData.isNotEmpty) {
          final bounds = _calculateBounds(routeData);
          mapController!.animateCamera(
            CameraUpdate.newLatLngBounds(bounds, 100),
          );
        }
      } else {
        Get.snackbar('Error', 'Could not find route between selected users');
      }
    } finally {
      isLoading.value = false;
    }
  }

  LatLngBounds _calculateBounds(List<LatLng> points) {
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      minLat = min(minLat, point.latitude);
      maxLat = max(maxLat, point.latitude);
      minLng = min(minLng, point.longitude);
      maxLng = max(maxLng, point.longitude);
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  void clearRoute() {
    polylines.clear();
    routeStartUser.value = null;
    routeEndUser.value = null;
  }
}
