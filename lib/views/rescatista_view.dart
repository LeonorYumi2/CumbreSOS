import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../viewmodels/session_view_model.dart';
import '../widgets/chat_section.dart';
import '../widgets/expedition_panel.dart';
import '../widgets/expedition_scaffold_chrome.dart';
import '../widgets/weather_card.dart';

/// Vista principal del rol Rescatista con experiencia geográfica inmersiva.
///
/// El mapa OpenStreetMap ocupa la mayor superficie útil de la pantalla,
/// acompañado de un panel inferior compacto con última posición, actualización,
/// clima (temperatura y viento), alertas desplegables y barra inferior flotante.
class RescatistaView extends StatefulWidget {
  const RescatistaView({
    super.key,
    this.viewModel,
    this.tileLayer,
  });

  final SessionViewModel? viewModel;

  /// Permite inyectar una capa de tiles alternativa en pruebas si es necesario.
  final Widget? tileLayer;

  @override
  State<RescatistaView> createState() => _RescatistaViewState();
}

class _RescatistaViewState extends State<RescatistaView> {
  // Encuadre neutro del corredor andino ecuatoriano cuando aún no hay señal GPS.
  // No representa ninguna posición del andinista (no se dibuja marcador).
  static const LatLng _neutralAndesViewport = LatLng(-1.15, -78.60);
  static const double _neutralZoom = 8.2;
  static const double _trackingZoom = 14.5;

  late final SessionViewModel _vm;
  late final bool _ownsViewModel;
  final MapController _mapController = MapController();

  int _selectedTab = 0;
  bool _isExiting = false;
  bool _isRefreshingWeather = false;
  bool _mapReady = false;
  bool _hasAutoCenteredOnce = false;
  bool _alertsExpanded = false;
  int _lastSeenMessageCount = 0;

  GeoPoint? _lastRecordedLocation;
  DateTime? _lastPositionReceivedAt;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _vm = widget.viewModel ?? SessionViewModel(role: Role.rescatista);
    _vm.addListener(_onViewModelChanged);
    if (!_vm.active) {
      _vm.start();
    }
    _syncPositionTimestamp();
  }

  void _syncPositionTimestamp() {
    final loc = _vm.location;
    if (loc != null && loc != _lastRecordedLocation) {
      _lastRecordedLocation = loc;
      _lastPositionReceivedAt = DateTime.now();
    }
  }

  void _onViewModelChanged() {
    _syncPositionTimestamp();

    if (_selectedTab == 1) {
      _lastSeenMessageCount = _vm.messages.length;
    }

    final loc = _vm.location;
    if (loc != null && _mapReady && !_hasAutoCenteredOnce) {
      _hasAutoCenteredOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_mapReady) return;
        _mapController.move(
          LatLng(loc.latitude, loc.longitude),
          _trackingZoom,
        );
      });
    }
  }

  void _centerOnMountaineer() {
    final loc = _vm.location;
    if (loc == null || !_mapReady) return;
    _mapController.move(LatLng(loc.latitude, loc.longitude), _trackingZoom);
  }

  void _centerOnCoordinates(double latitude, double longitude) {
    if (!_mapReady) return;
    _mapController.move(LatLng(latitude, longitude), _trackingZoom);
  }

  Future<void> _handleRefreshWeather() async {
    if (_isRefreshingWeather) return;
    setState(() => _isRefreshingWeather = true);
    try {
      await _vm.refreshWeather();
    } finally {
      if (mounted) {
        setState(() => _isRefreshingWeather = false);
      }
    }
  }

  Future<void> _handleExit() async {
    if (_isExiting) return;
    setState(() => _isExiting = true);
    try {
      await _vm.endSession();
    } finally {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onViewModelChanged);
    _mapController.dispose();
    if (_ownsViewModel) {
      _vm.dispose();
    }
    super.dispose();
  }

  String _formatClock(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    return '$dd/$mo · ${_formatClock(local)}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleExit();
        }
      },
      child: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final latestEvent = _vm.events.lastOrNull;
          final hasConfirmedAlert = latestEvent?.status == 'confirmed';
          final unreadChat = _selectedTab == 1
              ? 0
              : (_vm.messages.length - _lastSeenMessageCount).clamp(0, 99);
          final confirmedCount = _vm.events
              .where((e) => e.status == 'confirmed')
              .length;
          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;
          final navPaddingBottom = MediaQuery.paddingOf(context).bottom;

          final statusText = hasConfirmedAlert
              ? 'Caída confirmada'
              : _vm.location != null
              ? 'Señal recibida'
              : 'Esperando señal GPS';

          final statusColor = hasConfirmedAlert
              ? AppColors.emergencyRed
              : _vm.location != null
              ? AppColors.pineGreen
              : AppColors.coral;

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: Scaffold(
              backgroundColor: AppColors.ivory,
            resizeToAvoidBottomInset: true,
            body: Stack(
              children: [
                IndexedStack(
                  index: _selectedTab,
                  children: [
                    // Pestaña 0: Mapa protagonista a pantalla completa + panel inferior compacto
                    _buildImmersiveMapExperience(
                      context,
                      hasConfirmedAlert: hasConfirmedAlert,
                      latestEvent: latestEvent,
                      statusText: statusText,
                      statusColor: statusColor,
                      navPaddingBottom: navPaddingBottom,
                    ),

                    // Pestaña 1: Chat sobre lienzo marfil
                    Column(
                      children: [
                        ExpeditionTopBar(
                          roleLabel: 'Rescatista',
                          onExit: _handleExit,
                          isExiting: _isExiting,
                          statusText: statusText,
                          statusAccentColor: statusColor,
                        ),
                        if (hasConfirmedAlert && latestEvent != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                            child: _CompactRescueAlertBanner(
                              event: latestEvent,
                              formattedTime: _formatDateTime(
                                latestEvent.createdAt,
                              ),
                              onLocate:
                                  latestEvent.latitude != null &&
                                      latestEvent.longitude != null
                                  ? () {
                                      setState(() => _selectedTab = 0);
                                      _centerOnCoordinates(
                                        latestEvent.latitude!,
                                        latestEvent.longitude!,
                                      );
                                    }
                                  : null,
                            ),
                          ),
                        Expanded(
                          child: ChatSection(
                            currentRole: Role.rescatista,
                            messages: _vm.messages,
                            onSend: _vm.sendMessage,
                            bottomReservedHeight: keyboardOpen
                                ? 0
                                : 82 + navPaddingBottom,
                            errorMessage:
                                _vm.errors['send'] ??
                                _vm.errors['messages'] ??
                                _vm.errors['backend'],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Barra inferior flotante estilo píldora
                if (!keyboardOpen)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ExpeditionFloatingPillNav(
                      currentIndex: _selectedTab,
                      onSelected: (index) {
                        setState(() {
                          _selectedTab = index;
                          if (index == 1) {
                            _lastSeenMessageCount = _vm.messages.length;
                          }
                        });
                      },
                      items: [
                        ExpeditionNavItem(
                          label: 'Mapa',
                          icon: Icons.map_outlined,
                          activeIcon: Icons.map_rounded,
                          badgeCount: confirmedCount,
                          badgeIsAlert: true,
                        ),
                        ExpeditionNavItem(
                          label: 'Chat',
                          icon: Icons.chat_bubble_outline_rounded,
                          activeIcon: Icons.chat_bubble_rounded,
                          badgeCount: unreadChat,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImmersiveMapExperience(
    BuildContext context, {
    required bool hasConfirmedAlert,
    required FallEvent? latestEvent,
    required String statusText,
    required Color statusColor,
    required double navPaddingBottom,
  }) {
    final loc = _vm.location;
    final errors = _vm.errors;
    final backendError = errors['backend'];
    final positionsError = errors['positions'];
    final eventsError = errors['events'];
    final weatherHasError = errors.containsKey('weather');
    final operationalError = backendError ?? positionsError ?? eventsError;

    final trackPoints = _vm.positions
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList(growable: false);

    return Stack(
      children: [
        // Mapa OpenStreetMap ocupando toda la superficie útil
        Positioned.fill(
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: loc != null
                  ? LatLng(loc.latitude, loc.longitude)
                  : _neutralAndesViewport,
              initialZoom: loc != null ? _trackingZoom : _neutralZoom,
              onMapReady: () {
                _mapReady = true;
                final current = _vm.location;
                if (current != null && !_hasAutoCenteredOnce) {
                  _hasAutoCenteredOnce = true;
                  _mapController.move(
                    LatLng(current.latitude, current.longitude),
                    _trackingZoom,
                  );
                }
              },
            ),
            children: [
              widget.tileLayer ??
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.cumbresos.app',
                  ),
              if (trackPoints.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: trackPoints,
                      strokeWidth: 3.5,
                      color: AppColors.pineGreen.withValues(alpha: 0.85),
                    ),
                  ],
                ),
              if (loc != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(loc.latitude, loc.longitude),
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      child: _MountaineerMarker(isAlert: hasConfirmedAlert),
                    ),
                  ],
                ),
            ],
          ),
        ),

        // Cabecera flotante superior y avisos compactos sin obstruir el mapa
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExpeditionTopBar(
                roleLabel: 'Rescatista',
                onExit: _handleExit,
                isExiting: _isExiting,
                statusText: statusText,
                statusAccentColor: statusColor,
                floatingOverlay: true,
              ),
              if (hasConfirmedAlert && latestEvent != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
                  child: _CompactRescueAlertBanner(
                    event: latestEvent,
                    formattedTime: _formatDateTime(latestEvent.createdAt),
                    onLocate:
                        latestEvent.latitude != null &&
                            latestEvent.longitude != null
                        ? () => _centerOnCoordinates(
                            latestEvent.latitude!,
                            latestEvent.longitude!,
                          )
                        : null,
                  ),
                ),
              if (loc == null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.graphite.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_searching_rounded,
                          size: 14,
                          color: AppColors.ivory,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Sin ubicación del andinista',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            color: AppColors.ivory,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Panel inferior compacto + controles del mapa sobre la píldora flotante
        Positioned(
          left: 14,
          right: 14,
          bottom: 82 + navPaddingBottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Fila flotante sobre el panel: atribución OSM + botón Centrar
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.ivory.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.graphite.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Text(
                        '© OpenStreetMap',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ),
                    Material(
                      color: loc != null
                          ? AppColors.pineGreen
                          : AppColors.ivory.withValues(alpha: 0.92),
                      shape: const StadiumBorder(),
                      elevation: 0,
                      child: InkWell(
                        onTap: loc != null ? _centerOnMountaineer : null,
                        customBorder: const StadiumBorder(),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusPill,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.graphite.withValues(
                                  alpha: 0.2,
                                ),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.my_location_rounded,
                                size: 17,
                                color: loc != null
                                    ? AppColors.ivory
                                    : AppColors.inkMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Centrar',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: loc != null
                                      ? AppColors.ivory
                                      : AppColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Panel inferior compacto: última posición, actualización, clima y alertas
              Container(
                decoration: BoxDecoration(
                  color: AppColors.ivory.withValues(alpha: 0.97),
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  border: Border.all(
                    color: AppColors.surfacePure.withValues(alpha: 0.9),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.graphite.withValues(alpha: 0.16),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Fila 1: Última posición + hora de actualización + acceso a Alertas
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.pin_drop_rounded,
                                    size: 14,
                                    color: AppColors.pineGreen,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      _lastPositionReceivedAt != null
                                          ? 'Posición · ${_formatClock(_lastPositionReceivedAt!)}'
                                          : 'Última posición',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 11.5,
                                            color: AppColors.inkMuted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                loc != null
                                    ? '${loc.latitude.toStringAsFixed(5)}, ${loc.longitude.toStringAsFixed(5)}  ·  ±${loc.accuracy.toStringAsFixed(0)} m'
                                    : 'Sin ubicación recibida',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.telemetryMono(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: loc != null
                                      ? AppColors.graphite
                                      : AppColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _AlertsTogglePill(
                          count: _vm.events.length,
                          hasConfirmed: hasConfirmedAlert,
                          isExpanded: _alertsExpanded,
                          onTap: () {
                            setState(() => _alertsExpanded = !_alertsExpanded);
                          },
                        ),
                      ],
                    ),

                    // Error de conexión o streams (compacto sin cubrir el mapa)
                    if (operationalError != null) ...[
                      const SizedBox(height: 10),
                      StateNoticeBanner(
                        message: operationalError,
                        severity: NoticeSeverity.error,
                      ),
                    ],

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 11),
                      child: Divider(),
                    ),

                    // Fila 2: Clima compacto (Temperatura + Viento o error exacto + Reintentar)
                    WeatherCard(
                      weather: _vm.weather,
                      hasError: weatherHasError,
                      isLoading: _isRefreshingWeather,
                      hasLocation: loc != null,
                      onRetry: _handleRefreshWeather,
                    ),

                    // Sección desplegable de alertas bajo demanda
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: _alertsExpanded
                          ? _CompactAlertsList(
                              events: _vm.events,
                              formatDateTime: _formatDateTime,
                              onSelectLocation: (lat, lon) {
                                setState(() => _alertsExpanded = false);
                                _centerOnCoordinates(lat, lon);
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MountaineerMarker extends StatelessWidget {
  const _MountaineerMarker({required this.isAlert});

  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final fillColor = isAlert ? AppColors.emergencyRed : AppColors.coral;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fillColor.withValues(alpha: 0.22),
          ),
        ),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fillColor,
            border: Border.all(color: AppColors.surfacePure, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.graphite.withValues(alpha: 0.28),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            isAlert ? Icons.priority_high_rounded : Icons.hiking_rounded,
            size: 14,
            color: AppColors.ivory,
          ),
        ),
      ],
    );
  }
}

class _CompactRescueAlertBanner extends StatelessWidget {
  const _CompactRescueAlertBanner({
    required this.event,
    required this.formattedTime,
    required this.onLocate,
  });

  final FallEvent event;
  final String formattedTime;
  final VoidCallback? onLocate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.emergencyRed,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: [
          BoxShadow(
            color: AppColors.emergencyRed.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.sos_rounded, color: AppColors.ivory, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Caída confirmada del andinista',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.ivory,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${event.source == SensorSource.simulated ? 'Simulada' : 'Real'} · $formattedTime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.ivory.withValues(alpha: 0.88),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (onLocate != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onLocate,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.ivory,
                foregroundColor: AppColors.emergencyRed,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
              ),
              child: const Text('Ubicar'),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertsTogglePill extends StatelessWidget {
  const _AlertsTogglePill({
    required this.count,
    required this.hasConfirmed,
    required this.isExpanded,
    required this.onTap,
  });

  final int count;
  final bool hasConfirmed;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = hasConfirmed ? AppColors.redTint : AppColors.surfaceSoft;
    final fg = hasConfirmed ? AppColors.emergencyRed : AppColors.graphite;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasConfirmed
                    ? Icons.warning_rounded
                    : Icons.notifications_none_rounded,
                size: 15,
                color: fg,
              ),
              const SizedBox(width: 5),
              Text(
                'Alertas ($count)',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.keyboard_arrow_up_rounded,
                size: 16,
                color: fg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactAlertsList extends StatelessWidget {
  const _CompactAlertsList({
    required this.events,
    required this.formatDateTime,
    required this.onSelectLocation,
  });

  final List<FallEvent> events;
  final String Function(DateTime) formatDateTime;
  final void Function(double lat, double lon) onSelectLocation;

  @override
  Widget build(BuildContext context) {
    final ordered = events.reversed.toList(growable: false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 11),
          child: Divider(),
        ),
        if (ordered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 17,
                  color: AppColors.pineGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sin alertas registradas en la sesión actual.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 170),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: ordered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final event = ordered[index];
                final isConfirmed = event.status == 'confirmed';
                final isSimulated = event.source == SensorSource.simulated;
                final hasCoords =
                    event.latitude != null && event.longitude != null;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isConfirmed
                        ? AppColors.redTint
                        : AppColors.surfacePure,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isConfirmed
                            ? Icons.warning_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 18,
                        color: isConfirmed
                            ? AppColors.emergencyRed
                            : AppColors.pineGreen,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isConfirmed
                                  ? 'Caída confirmada'
                                  : 'Alerta cancelada · Estoy bien',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: isConfirmed
                                        ? AppColors.emergencyRed
                                        : AppColors.graphite,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${isSimulated ? 'Simulada' : 'Real'} · ${formatDateTime(event.createdAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.telemetryMono(
                                fontSize: 11,
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (hasCoords)
                        TextButton(
                          onPressed: () => onSelectLocation(
                            event.latitude!,
                            event.longitude!,
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Ver'),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
