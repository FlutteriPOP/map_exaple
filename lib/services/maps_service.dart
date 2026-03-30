import 'dart:convert';

import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../app/env.dart';

class MapsService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api';

  static Future<List<LatLng>?> getRouteBetweenPoints(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=${Env.googleMapsApiKey}',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final encodedPolyline = route['overview_polyline']['points'];

          final result = PolylinePoints.decodePolyline(encodedPolyline);
          return result
              .map((point) => LatLng(point.latitude, point.longitude))
              .toList();
        }
      }
      return null;
    } catch (e) {
      print('Error getting route: $e');
      return null;
    }
  }

  static Future<String?> getAddressFromCoordinates(LatLng location) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/geocode/json?latlng=${location.latitude},${location.longitude}&key=${Env.googleMapsApiKey}',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'].isNotEmpty) {
          return data['results'][0]['formatted_address'];
        }
      }
      return null;
    } catch (e) {
      print('Error getting address: $e');
      return null;
    }
  }
}
