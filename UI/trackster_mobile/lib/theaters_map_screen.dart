import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/models/theater.dart';
import 'package:trackster_mobile/providers/settings_provider.dart';
import 'package:trackster_mobile/providers/theater_provider.dart';

// The phone's position, separate so tests can run without a phone
class DeviceLocator {
  // Null when it can't be found, for example when GPS is off
  Future<LatLng?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } catch (error) {
      final position = await Geolocator.getLastKnownPosition();
      return position == null
          ? null
          : LatLng(position.latitude, position.longitude);
    }
  }
}

class TheatersScreen extends StatefulWidget {
  // Where the map opens when the user's location isn't available (Sarajevo)
  static const defaultCenter = LatLng(43.8563, 18.4131);
  static const openingZoom = 13.0;
  static const singleTheaterZoom = 15.0;

  static const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  final DeviceLocator? locator;
  // Lets tests draw the map without downloading tiles
  final TileProvider? tileProvider;

  const TheatersScreen({super.key, this.locator, this.tileProvider});

  @override
  _TheatersScreenState createState() => _TheatersScreenState();
}

class _TheatersScreenState extends State<TheatersScreen> {
  static const _boundsPadding = EdgeInsets.all(72);
  // Moving less than this doesn't change which theaters are near the user
  static const _reloadDistanceMeters = 1000.0;
  static const _pinSize = 44.0;

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  final _mapController = MapController();

  late final DeviceLocator _locator = widget.locator ?? DeviceLocator();

  bool _mapReady = false;
  LatLng _center = TheatersScreen.defaultCenter;
  LatLng? _userPosition;
  LatLng? _nearbyLoadedFor;
  List<Theater> _theaters = [];
  Theater? _selected;
  bool _loading = false;
  int _latestSearch = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _onMapReady() async {
    _mapReady = true;

    final settings = context.read<SettingsProvider>();
    await settings.refreshPermissions();
    if (!mounted) return;

    if (settings.locationEnabled) {
      await _showNearMe();
    } else {
      _showMessage(
        context.l10n.theatersLocationHint,
        actionLabel: context.l10n.turnOn,
        onAction: _onMyLocationPressed,
      );
      await _search();
    }
  }

  Future<void> _onMyLocationPressed() async {
    final settings = context.read<SettingsProvider>();

    if (!settings.locationEnabled) {
      final outcome = await settings.setLocationEnabled(true);
      if (!mounted) return;

      if (outcome == PermissionOutcome.serviceOff) {
        _showLocationServiceOff();
        return;
      }
      if (outcome != PermissionOutcome.granted) {
        final blocked = outcome == PermissionOutcome.blocked;
        _showMessage(
          context.l10n.locationDenied,
          actionLabel: blocked ? context.l10n.openSettings : null,
          onAction: blocked ? settings.openPhoneSettings : null,
        );
        return;
      }
    } else if (!await settings.turnOnLocationService()) {
      // Allowed, but the phone's location is off and the user kept it off
      if (mounted) _showLocationServiceOff();
      return;
    }

    await _showNearMe();
  }

  void _showLocationServiceOff() {
    _showMessage(
      context.l10n.locationServiceOff,
      actionLabel: context.l10n.openSettings,
      onAction: context.read<SettingsProvider>().openLocationSettings,
    );
  }

  Future<void> _showNearMe() async {
    final position = await _locator.current();
    if (!mounted) return;

    if (position == null) {
      // Usually because the phone's location is off, which the button can fix
      _showMessage(
        context.l10n.locationUnavailable,
        actionLabel: context.l10n.turnOn,
        onAction: _onMyLocationPressed,
      );
      await _search();
      return;
    }

    setState(() {
      _userPosition = position;
    });
    _center = position;

    final loadedFor = _nearbyLoadedFor;
    final alreadyLoaded =
        _searchController.text.trim().isEmpty &&
        loadedFor != null &&
        Geolocator.distanceBetween(
              loadedFor.latitude,
              loadedFor.longitude,
              position.latitude,
              position.longitude,
            ) <
            _reloadDistanceMeters;

    _moveTo(position, TheatersScreen.openingZoom);
    if (alreadyLoaded) return;

    _searchController.clear();
    await _search(userPosition: position);
  }

  Future<void> _search({LatLng? userPosition}) async {
    final query = _searchController.text.trim();
    final center = _center;
    final language = context.read<SettingsProvider>().language;
    final search = ++_latestSearch;

    setState(() {
      _loading = true;
    });

    try {
      final theaters = await context.read<TheaterProvider>().search(
        latitude: center.latitude,
        longitude: center.longitude,
        language: language,
        query: query,
      );
      // A newer search has started, and its results are the ones to show
      if (!mounted || search != _latestSearch) return;

      setState(() {
        _theaters = theaters;
        _selected = null;
        _loading = false;
        _nearbyLoadedFor = userPosition;
      });

      if (theaters.isEmpty) {
        _showMessage(context.l10n.noTheatersFound);
      } else {
        _fitToTheaters(theaters, userPosition);
      }
    } catch (error) {
      if (!mounted || search != _latestSearch) return;
      setState(() {
        _loading = false;
      });
      _showMessage(context.l10n.theaterSearchFailed);
    }
  }

  void _fitToTheaters(List<Theater> theaters, LatLng? userPosition) {
    final points = [
      for (final theater in theaters)
        LatLng(theater.latitude, theater.longitude),
      ?userPosition,
    ];

    final bounds = LatLngBounds.fromPoints(points);
    // One place, or several in the same spot, can't be fitted, so zoom to it
    if (bounds.southWest == bounds.northEast) {
      _moveTo(points.first, TheatersScreen.singleTheaterZoom);
      return;
    }

    if (!_mapReady) return;
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: _boundsPadding,
        maxZoom: TheatersScreen.singleTheaterZoom,
      ),
    );
  }

  void _moveTo(LatLng point, double zoom) {
    if (!_mapReady) return;
    _mapController.move(point, zoom);
  }

  void _showMessage(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: actionLabel == null || onAction == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: onAction),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final locationEnabled = context.watch<SettingsProvider>().locationEnabled;
    final userPosition = locationEnabled ? _userPosition : null;
    final selected = _selected;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
        titleSpacing: 0,
        title: SizedBox(
          height: 40,
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: context.l10n.search,
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white70,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            tooltip: context.l10n.myLocation,
            onPressed: _onMyLocationPressed,
          ),
        ],
      ),
      drawer: Menu(),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: TheatersScreen.defaultCenter,
              initialZoom: TheatersScreen.openingZoom,
              // Turning the map isn't useful here, and is easy to do by accident
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onMapReady: _onMapReady,
              onPositionChanged: (camera, hasGesture) =>
                  _center = camera.center,
              onTap: (_, _) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate: TheatersScreen.tileUrl,
                // OpenStreetMap asks apps to identify themselves
                userAgentPackageName: 'com.trackster_mobile',
                tileProvider: widget.tileProvider,
              ),
              if (userPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: userPosition,
                      width: 22,
                      height: 22,
                      child: const _UserDot(key: Key('user-location')),
                    ),
                  ],
                ),
              MarkerLayer(
                key: const Key('theater-pins'),
                alignment: Alignment.topCenter,
                markers: [
                  for (final theater in _theaters)
                    Marker(
                      point: LatLng(theater.latitude, theater.longitude),
                      width: _pinSize,
                      height: _pinSize,
                      child: GestureDetector(
                        key: ValueKey('theater-${theater.place_id}'),
                        onTap: () => setState(() => _selected = theater),
                        child: Icon(
                          Icons.location_on,
                          size: _pinSize,
                          color: theater == selected
                              ? const Color(0xFF51376C)
                              : const Color(0xFFD32F2F),
                        ),
                      ),
                    ),
                ],
              ),
              // Required by OpenStreetMap's tile terms
              SimpleAttributionLayer(
                builder: (_) => const Text('OpenStreetMap contributors'),
              ),
            ],
          ),
          if (_loading) const LinearProgressIndicator(),
          if (selected != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 32,
              child: _TheaterCard(
                theater: selected,
                onClose: () => setState(() => _selected = null),
              ),
            ),
        ],
      ),
    );
  }
}

class _UserDot extends StatelessWidget {
  const _UserDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E88E5),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
    );
  }
}

class _TheaterCard extends StatelessWidget {
  final Theater theater;
  final VoidCallback onClose;

  const _TheaterCard({required this.theater, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            const Icon(Icons.theaters, color: Color(0xFF81689D)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    theater.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (theater.address.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      theater.address,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}
