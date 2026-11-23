import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class LatLng {
  final double latitude;
  final double longitude;

  const LatLng(this.latitude, this.longitude);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatLng &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'LatLng($latitude, $longitude)';
}

class CameraPosition {
  final LatLng target;
  final double zoom;

  const CameraPosition({
    required this.target,
    this.zoom = 13.0,
  });
}

class CameraUpdate {
  final LatLng? target;
  final double? zoom;
  final double? zoomDelta;

  const CameraUpdate._({
    this.target,
    this.zoom,
    this.zoomDelta,
  });

  static CameraUpdate newCameraPosition(CameraPosition cameraPosition) {
    return CameraUpdate._(
      target: cameraPosition.target,
      zoom: cameraPosition.zoom,
    );
  }

  static CameraUpdate newLatLng(LatLng latLng) {
    return CameraUpdate._(target: latLng);
  }

  static CameraUpdate newLatLngZoom(LatLng latLng, double zoom) {
    return CameraUpdate._(target: latLng, zoom: zoom);
  }

  static CameraUpdate zoomIn() {
    return const CameraUpdate._(zoomDelta: 1.0);
  }

  static CameraUpdate zoomOut() {
    return const CameraUpdate._(zoomDelta: -1.0);
  }

  static CameraUpdate zoomTo(double zoom) {
    return CameraUpdate._(zoom: zoom);
  }
}

enum MapType {
  none,
  normal,
  satellite,
  terrain,
  hybrid,
}

class MarkerId {
  final String value;
  const MarkerId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarkerId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;
}

class BitmapDescriptor {
  final double hue;

  const BitmapDescriptor._(this.hue);

  static const double hueRed = 0.0;
  static const double hueOrange = 30.0;
  static const double hueYellow = 60.0;
  static const double hueGreen = 120.0;
  static const double hueCyan = 180.0;
  static const double hueAzure = 210.0;
  static const double hueBlue = 240.0;
  static const double hueViolet = 270.0;
  static const double hueMagenta = 300.0;
  static const double hueRose = 330.0;

  static const BitmapDescriptor defaultMarker = BitmapDescriptor._(hueRed);

  static BitmapDescriptor defaultMarkerWithHue(double hue) {
    return BitmapDescriptor._(hue);
  }

  Color toColor() {
    return HSLColor.fromAHSL(1.0, hue % 360, 0.85, 0.48).toColor();
  }
}

class InfoWindow {
  final String? title;
  final String? snippet;
  final VoidCallback? onTap;

  const InfoWindow({
    this.title,
    this.snippet,
    this.onTap,
  });

  static const InfoWindow noText = InfoWindow();
}

class Marker {
  final MarkerId markerId;
  final LatLng position;
  final InfoWindow infoWindow;
  final BitmapDescriptor icon;
  final bool visible;
  final VoidCallback? onTap;

  const Marker({
    required this.markerId,
    required this.position,
    this.infoWindow = InfoWindow.noText,
    this.icon = BitmapDescriptor.defaultMarker,
    this.visible = true,
    this.onTap,
  });
}

class PolylineId {
  final String value;
  const PolylineId(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PolylineId &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;
}

class Polyline {
  final PolylineId polylineId;
  final List<LatLng> points;
  final Color color;
  final int width;
  final bool visible;

  const Polyline({
    required this.polylineId,
    this.points = const <LatLng>[],
    this.color = const Color(0xFF1A73E8),
    this.width = 5,
    this.visible = true,
  });
}

typedef MapCreatedCallback = void Function(GoogleMapController controller);
typedef ArgumentCallback<T> = void Function(T argument);

class GoogleMapController {
  _GoogleMapState? _state;

  void _attach(_GoogleMapState state) {
    _state = state;
  }

  Future<void> animateCamera(CameraUpdate cameraUpdate) async {
    _state?._applyCameraUpdate(cameraUpdate, animate: true);
  }

  void dispose() {
    _state = null;
  }
}

class GoogleMap extends StatefulWidget {
  static String defaultApiKey =
      const String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  final CameraPosition initialCameraPosition;
  final MapCreatedCallback? onMapCreated;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final MapType mapType;
  final bool myLocationEnabled;
  final LatLng userLocation;
  final ArgumentCallback<LatLng>? onTap;

  const GoogleMap({
    super.key,
    required this.initialCameraPosition,
    this.onMapCreated,
    this.markers = const <Marker>{},
    this.polylines = const <Polyline>{},
    this.mapType = MapType.normal,
    this.myLocationEnabled = false,
    this.userLocation = const LatLng(-5.0892, -42.8096),
    this.onTap,
  });

  @override
  State<GoogleMap> createState() => _GoogleMapState();
}

class _GoogleMapState extends State<GoogleMap>
    with SingleTickerProviderStateMixin {
  final GoogleMapController _controller = GoogleMapController();
  late LatLng _center;
  late double _zoom;
  MarkerId? _selectedMarkerId;

  late AnimationController _animController;
  LatLng? _animStartCenter;
  LatLng? _animEndCenter;
  double? _animStartZoom;
  double? _animEndZoom;

  @override
  void initState() {
    super.initState();
    _center = widget.initialCameraPosition.target;
    _zoom = widget.initialCameraPosition.zoom.clamp(10.0, 18.0);
    _controller._attach(this);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..addListener(() {
        final t = Curves.easeInOutCubic.transform(_animController.value);
        if (_animStartCenter != null && _animEndCenter != null) {
          final lat = _animStartCenter!.latitude +
              (_animEndCenter!.latitude - _animStartCenter!.latitude) * t;
          final lng = _animStartCenter!.longitude +
              (_animEndCenter!.longitude - _animStartCenter!.longitude) * t;
          final z = (_animStartZoom ?? _zoom) +
              ((_animEndZoom ?? _zoom) - (_animStartZoom ?? _zoom)) * t;
          setState(() {
            _center = LatLng(lat, lng);
            _zoom = z.clamp(10.0, 18.0);
          });
        }
      });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onMapCreated?.call(_controller);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _applyCameraUpdate(CameraUpdate update, {required bool animate}) {
    final targetCenter = update.target ?? _center;
    double targetZoom = _zoom;
    if (update.zoom != null) {
      targetZoom = update.zoom!;
    } else if (update.zoomDelta != null) {
      targetZoom = _zoom + update.zoomDelta!;
    }
    targetZoom = targetZoom.clamp(10.0, 18.0);

    if (!animate) {
      setState(() {
        _center = targetCenter;
        _zoom = targetZoom;
      });
      return;
    }

    _animStartCenter = _center;
    _animEndCenter = targetCenter;
    _animStartZoom = _zoom;
    _animEndZoom = targetZoom;
    _animController.forward(from: 0.0);
  }

  /// Converte coordenadas geográficas (WGS84) para pixels globais usando
  /// a projeção esférica Web Mercator (EPSG:3857) no nível de zoom atual.
  Offset _latLngToWorldPixel(LatLng point, double zoom) {
    final scale = 256.0 * math.pow(2.0, zoom);
    final x = (point.longitude + 180.0) / 360.0 * scale;
    final sinLat =
        math.sin(point.latitude * math.pi / 180.0).clamp(-0.9999, 0.9999);
    final y =
        (0.5 - math.log((1.0 + sinLat) / (1.0 - sinLat)) / (4.0 * math.pi)) *
            scale;
    return Offset(x, y);
  }

  LatLng _screenOffsetToLatLng(Offset screenPos, Size viewportSize) {
    final centerWorld = _latLngToWorldPixel(_center, _zoom);
    final worldX = centerWorld.dx + (screenPos.dx - viewportSize.width / 2);
    final worldY = centerWorld.dy + (screenPos.dy - viewportSize.height / 2);

    final scale = 256.0 * math.pow(2.0, _zoom);
    final lng = (worldX / scale) * 360.0 - 180.0;
    final n = math.pi - (2.0 * math.pi * worldY) / scale;
    final lat =
        (180.0 / math.pi) * math.atan(0.5 * (math.exp(n) - math.exp(-n)));
    return LatLng(lat, lng);
  }

  Offset _latLngToScreenOffset(LatLng point, Size viewportSize) {
    final centerWorld = _latLngToWorldPixel(_center, _zoom);
    final pointWorld = _latLngToWorldPixel(point, _zoom);
    return Offset(
      viewportSize.width / 2 + (pointWorld.dx - centerWorld.dx),
      viewportSize.height / 2 + (pointWorld.dy - centerWorld.dy),
    );
  }

  void _handlePanUpdate(DragUpdateDetails details, Size viewportSize) {
    final newCenter = _screenOffsetToLatLng(
      Offset(
        viewportSize.width / 2 - details.delta.dx,
        viewportSize.height / 2 - details.delta.dy,
      ),
      viewportSize,
    );
    setState(() {
      _center = newCenter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportSize = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 400,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 600,
        );

        Marker? selectedMarker;
        for (final m in widget.markers) {
          if (m.markerId == _selectedMarkerId) {
            selectedMarker = m;
            break;
          }
        }

        return ClipRect(
          child: Listener(
            onPointerSignal: (pointerSignal) {
              if (pointerSignal is PointerScrollEvent) {
                final delta = pointerSignal.scrollDelta.dy < 0 ? 0.5 : -0.5;
                _applyCameraUpdate(
                  CameraUpdate.zoomTo(_zoom + delta),
                  animate: false,
                );
              }
            },
            child: GestureDetector(
              onPanUpdate: (details) => _handlePanUpdate(details, viewportSize),
              onTapUp: (details) {
                setState(() {
                  _selectedMarkerId = null;
                });
                final tappedLatLng = _screenOffsetToLatLng(
                  details.localPosition,
                  viewportSize,
                );
                widget.onTap?.call(tappedLatLng);
              },
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _TeresinaGoogleMapPainter(
                        center: _center,
                        zoom: _zoom,
                        mapType: widget.mapType,
                        latLngToScreen: (pt) =>
                            _latLngToScreenOffset(pt, viewportSize),
                      ),
                    ),
                  ),
                  ..._buildGoogleMapTiles(viewportSize),
                  if (widget.polylines.isNotEmpty)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _RoutePolylinePainter(
                            polylines: widget.polylines,
                            latLngToScreen: (pt) =>
                                _latLngToScreenOffset(pt, viewportSize),
                          ),
                        ),
                      ),
                    ),
                  if (widget.myLocationEnabled)
                    _buildUserLocationDot(viewportSize),
                  ...widget.markers
                      .where((m) => m.visible)
                      .map((marker) => _buildMarkerWidget(marker, viewportSize)),
                  if (selectedMarker != null &&
                      (selectedMarker.infoWindow.title != null ||
                          selectedMarker.infoWindow.snippet != null))
                    _buildInfoWindowWidget(selectedMarker, viewportSize),
                  Positioned(
                    left: 10,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.map_rounded,
                            size: 12,
                            color: Color(0xFF4285F4),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Google Maps',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                              color: Color(0xFF5F6368),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildGoogleMapTiles(Size viewportSize) {
    final tileZoom = _zoom.floor().clamp(10, 18);
    final zoomScale = math.pow(2.0, _zoom - tileZoom).toDouble();
    final tileSize = 256.0 * zoomScale;

    final centerWorld = _latLngToWorldPixel(_center, _zoom);
    final centerTileX = (centerWorld.dx / tileSize).floor();
    final centerTileY = (centerWorld.dy / tileSize).floor();

    final radiusX = (viewportSize.width / tileSize / 2).ceil() + 1;
    final radiusY = (viewportSize.height / tileSize / 2).ceil() + 1;

    final lyrs = switch (widget.mapType) {
      MapType.satellite => 's',
      MapType.hybrid => 'y',
      MapType.terrain => 'p',
      _ => 'm',
    };

    const cleanStyle =
        's.t%3A2%7Cp.v%3Aoff%2Cs.t%3A4%7Cp.v%3Aoff%2Cs.t%3A3%7Cs.e%3Al.i%7Cp.v%3Aoff';
    const mutedMatrix = ColorFilter.matrix(<double>[
      0.58, 0.34, 0.08, 0, 22,
      0.24, 0.68, 0.08, 0, 22,
      0.24, 0.34, 0.42, 0, 22,
      0, 0, 0, 1, 0,
    ]);

    final tiles = <Widget>[];
    for (int dx = -radiusX; dx <= radiusX; dx++) {
      for (int dy = -radiusY; dy <= radiusY; dy++) {
        final tx = centerTileX + dx;
        final ty = centerTileY + dy;
        final tileLeft =
            viewportSize.width / 2 + (tx * tileSize - centerWorld.dx);
        final tileTop =
            viewportSize.height / 2 + (ty * tileSize - centerWorld.dy);

        final url =
            'https://mt1.google.com/vt/lyrs=$lyrs&x=$tx&y=$ty&z=$tileZoom&apistyle=$cleanStyle&key=${GoogleMap.defaultApiKey}';

        tiles.add(
          Positioned(
            left: tileLeft,
            top: tileTop,
            width: tileSize + 0.5,
            height: tileSize + 0.5,
            child: ColorFiltered(
              colorFilter: mutedMatrix,
              child: Image.network(
                url,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
        );
      }
    }
    return tiles;
  }

  Widget _buildUserLocationDot(Size viewportSize) {
    final pos = _latLngToScreenOffset(widget.userLocation, viewportSize);
    return Positioned(
      left: pos.dx - 22,
      top: pos.dy - 22,
      child: IgnorePointer(
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF4285F4).withValues(alpha: 0.20),
            border: Border.all(
              color: const Color(0xFF4285F4).withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF4285F4),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMarkerWidget(Marker marker, Size viewportSize) {
    final pos = _latLngToScreenOffset(marker.position, viewportSize);
    final isSelected = _selectedMarkerId == marker.markerId;
    final pinColor = marker.icon.toColor();
    final label = marker.infoWindow.title;

    return Positioned(
      left: pos.dx - 64,
      top: pos.dy - 50,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMarkerId = marker.markerId;
          });
          marker.onTap?.call();
        },
        child: AnimatedScale(
          scale: isSelected ? 1.16 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: SizedBox(
            width: 128,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 50,
                  height: 52,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        bottom: 1,
                        child: Container(
                          width: 16,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.location_on_rounded,
                        size: 50,
                        color: pinColor,
                        shadows: const [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      Positioned(
                        top: 9,
                        child: Container(
                          width: 21,
                          height: 21,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.pets_rounded,
                            size: 13,
                            color: pinColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (label != null && label.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? pinColor : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? Colors.white : pinColor,
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color:
                            isSelected ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoWindowWidget(Marker marker, Size viewportSize) {
    final pos = _latLngToScreenOffset(marker.position, viewportSize);
    final maxLeft = math.max(8.0, viewportSize.width - 238.0);
    final maxTop = math.max(8.0, viewportSize.height - 110.0);

    return Positioned(
      left: (pos.dx - 115).clamp(8.0, maxLeft),
      top: (pos.dy - 108).clamp(8.0, maxTop),
      child: GestureDetector(
        onTap: marker.infoWindow.onTap,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          child: Container(
            width: 230,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.teal.shade200),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.pets,
                      size: 15,
                      color: Color(0xFF00796B),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        marker.infoWindow.title ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  ],
                ),
                if (marker.infoWindow.snippet != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    marker.infoWindow.snippet!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TeresinaGoogleMapPainter extends CustomPainter {
  final LatLng center;
  final double zoom;
  final MapType mapType;
  final Offset Function(LatLng) latLngToScreen;

  _TeresinaGoogleMapPainter({
    required this.center,
    required this.zoom,
    required this.mapType,
    required this.latLngToScreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final isSatellite =
        mapType == MapType.satellite || mapType == MapType.hybrid;

    final bgPaint = Paint()
      ..color = isSatellite ? const Color(0xFF1B2E22) : const Color(0xFFF2EFE9);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final parkPaint = Paint()
      ..color = isSatellite
          ? const Color(0xFF23422B)
          : const Color(0xFFC8E6C9).withValues(alpha: 0.75);

    const parks = [
      (LatLng(-5.0410, -42.7710), 48.0),
      (LatLng(-5.0865, -42.7915), 26.0),
      (LatLng(-5.0840, -42.8015), 22.0),
      (LatLng(-5.0338, -42.8380), 34.0),
      (LatLng(-5.0565, -42.7905), 36.0),
    ];

    final zoomScale = math.pow(2.0, zoom - 12.5).clamp(0.4, 4.0).toDouble();
    for (final park in parks) {
      final pos = latLngToScreen(park.$1);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: pos,
            width: park.$2 * zoomScale * 1.4,
            height: park.$2 * zoomScale,
          ),
          const Radius.circular(18),
        ),
        parkPaint,
      );
    }

    final gridPaint = Paint()
      ..color = isSatellite
          ? Colors.white.withValues(alpha: 0.06)
          : const Color(0xFFE4E0D8)
      ..strokeWidth = 1.0;

    const double step = 0.006;
    for (double lat = -5.18; lat <= -4.98; lat += step) {
      final p1 = latLngToScreen(LatLng(lat, -42.90));
      final p2 = latLngToScreen(LatLng(lat, -42.70));
      canvas.drawLine(p1, p2, gridPaint);
    }
    for (double lng = -42.90; lng <= -42.70; lng += step) {
      final p1 = latLngToScreen(LatLng(-5.18, lng));
      final p2 = latLngToScreen(LatLng(-4.98, lng));
      canvas.drawLine(p1, p2, gridPaint);
    }

    final riverPaint = Paint()
      ..color = isSatellite ? const Color(0xFF154360) : const Color(0xFF90CAF9)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = (14.0 * zoomScale).clamp(6.0, 38.0);

    const parnaibaPoints = [
      LatLng(-5.1650, -42.8250),
      LatLng(-5.1350, -42.8220),
      LatLng(-5.1100, -42.8210),
      LatLng(-5.0890, -42.8215),
      LatLng(-5.0680, -42.8260),
      LatLng(-5.0480, -42.8330),
      LatLng(-5.0338, -42.8380),
      LatLng(-5.0150, -42.8420),
    ];

    const potiPoints = [
      LatLng(-5.1580, -42.7550),
      LatLng(-5.1250, -42.7750),
      LatLng(-5.1050, -42.7890),
      LatLng(-5.0870, -42.7945),
      LatLng(-5.0690, -42.7995),
      LatLng(-5.0520, -42.8110),
      LatLng(-5.0420, -42.8240),
      LatLng(-5.0338, -42.8380),
    ];

    _drawPolyline(canvas, parnaibaPoints, riverPaint);
    _drawPolyline(
      canvas,
      potiPoints,
      riverPaint..strokeWidth = (11.0 * zoomScale).clamp(5.0, 30.0),
    );

    final highwayPaint = Paint()
      ..color = isSatellite
          ? const Color(0xFFF5B041).withValues(alpha: 0.75)
          : const Color(0xFFFDE293)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (4.5 * zoomScale).clamp(2.5, 10.0);

    final highwayBorderPaint = Paint()
      ..color = isSatellite ? Colors.black38 : const Color(0xFFE6C26E)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (6.0 * zoomScale).clamp(3.5, 12.0);

    const mainAvenues = <List<LatLng>>[
      [
        LatLng(-5.0890, -42.8200),
        LatLng(-5.0850, -42.8030),
        LatLng(-5.0815, -42.7900),
        LatLng(-5.0785, -42.7700),
        LatLng(-5.0750, -42.7420),
      ],
      [
        LatLng(-5.0650, -42.8200),
        LatLng(-5.0880, -42.8080),
        LatLng(-5.1150, -42.8010),
        LatLng(-5.1400, -42.7950),
      ],
      [
        LatLng(-5.0420, -42.7650),
        LatLng(-5.0620, -42.7850),
        LatLng(-5.0750, -42.7910),
        LatLng(-5.0950, -42.7920),
      ],
      [
        LatLng(-5.0930, -42.8110),
        LatLng(-5.1120, -42.7990),
        LatLng(-5.1380, -42.7910),
      ],
      [
        LatLng(-5.0800, -42.8060),
        LatLng(-5.0580, -42.8120),
        LatLng(-5.0390, -42.8200),
      ],
    ];

    for (final avenue in mainAvenues) {
      _drawPolyline(canvas, avenue, highwayBorderPaint);
      _drawPolyline(canvas, avenue, highwayPaint);
    }

    const neighborhoods = <(String, LatLng, bool)>[
      ('TERESINA - CENTRO', LatLng(-5.0892, -42.8096), true),
      ('Fátima', LatLng(-5.0705, -42.7915), false),
      ('Ininga / UFPI', LatLng(-5.0585, -42.7880), false),
      ('São Cristóvão', LatLng(-5.0760, -42.7680), false),
      ('Noivos', LatLng(-5.0825, -42.7795), false),
      ('Piçarra', LatLng(-5.1060, -42.8020), false),
      ('São Pedro', LatLng(-5.1180, -42.8035), false),
      ('Mocambinho', LatLng(-5.0415, -42.8255), false),
      ('Poti Velho', LatLng(-5.0380, -42.8340), false),
      ('Dirceu Arcoverde', LatLng(-5.1085, -42.7530), false),
      ('Parque Piauí', LatLng(-5.1420, -42.7920), false),
      ('Zoobotânico', LatLng(-5.0415, -42.7715), false),
      ('Rio Parnaíba', LatLng(-5.0980, -42.8235), false),
      ('Rio Poti', LatLng(-5.0790, -42.7965), false),
    ];

    for (final item in neighborhoods) {
      final pos = latLngToScreen(item.$2);
      if (pos.dx < -80 ||
          pos.dx > size.width + 80 ||
          pos.dy < -30 ||
          pos.dy > size.height + 30) {
        continue;
      }

      final textSpan = TextSpan(
        text: item.$1,
        style: TextStyle(
          fontSize: item.$3 ? 12.5 : 10.5,
          fontWeight: item.$3 ? FontWeight.w800 : FontWeight.w600,
          letterSpacing: item.$3 ? 0.8 : 0.2,
          color: isSatellite
              ? Colors.white.withValues(alpha: 0.88)
              : (item.$3 ? const Color(0xFF37474F) : const Color(0xFF546E7A)),
          shadows: [
            Shadow(
              color: isSatellite ? Colors.black87 : Colors.white,
              blurRadius: 4,
            ),
          ],
        ),
      );
      final tp = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }
  }

  void _drawPolyline(Canvas canvas, List<LatLng> points, Paint paint) {
    if (points.length < 2) return;
    final path = Path();
    final first = latLngToScreen(points.first);
    path.moveTo(first.dx, first.dy);
    for (int i = 1; i < points.length; i++) {
      final pt = latLngToScreen(points[i]);
      path.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRebuildSemantics(_TeresinaGoogleMapPainter oldDelegate) => false;

  @override
  bool shouldRepaint(covariant _TeresinaGoogleMapPainter oldDelegate) {
    return oldDelegate.center != center ||
        oldDelegate.zoom != zoom ||
        oldDelegate.mapType != mapType;
  }
}

class _RoutePolylinePainter extends CustomPainter {
  final Set<Polyline> polylines;
  final Offset Function(LatLng) latLngToScreen;

  _RoutePolylinePainter({
    required this.polylines,
    required this.latLngToScreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final poly in polylines) {
      if (!poly.visible || poly.points.length < 2) continue;

      final path = Path();
      final first = latLngToScreen(poly.points.first);
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < poly.points.length; i++) {
        final pt = latLngToScreen(poly.points[i]);
        path.lineTo(pt.dx, pt.dy);
      }

      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = poly.width.toDouble() + 4.0;

      final routePaint = Paint()
        ..color = poly.color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = poly.width.toDouble();

      canvas.drawPath(path, borderPaint);
      canvas.drawPath(path, routePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePolylinePainter oldDelegate) =>
      oldDelegate.polylines != polylines;
}
