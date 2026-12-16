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

/// Vista principal del rol Rescatista ("Guardia activa").
///
/// Comparte la cabecera de expedición en verde pino con el andinista,
/// presenta el mapa OpenStreetMap delimitado (con marcador, botón Centrar y
/// atribución OSM) y organiza de forma compacta última posición, clima y
/// alertas confirmadas (siempre usando `confirmedAlertCount`).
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
  // Encuadre neutro del corredor andino ecuatoriano cuando aún no existe señal GPS.
  // No representa ninguna ubicación del andinista (no se dibuja marcador).
  static const LatLng _neutralAndesViewport = LatLng(-1.15, -78.60);
  static const double _neutralZoom = 8.0;
  static const double _trackingZoom = 14.5;

  late final SessionViewModel _vm;
  late final bool _ownsViewModel;
  final MapController _mapController = MapController();

  int _selectedTab = 0;
  bool _isExiting = false;
  bool _isRefreshingWeather = false;
  bool _mapReady = false;
  bool _hasAutoCenteredOnce = false;
  bool _messagesInitialized = false;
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
    _syncVisualState();
  }

  void _syncVisualState() {
    final loc = _vm.location;
    if (loc != null && loc != _lastRecordedLocation) {
      _lastRecordedLocation = loc;
      _lastPositionReceivedAt = DateTime.now();
    }

    if (!_messagesInitialized && _vm.messages.isNotEmpty) {
      _messagesInitialized = true;
      _lastSeenMessageCount = _vm.messages.length;
    } else if (_selectedTab == 1) {
      _lastSeenMessageCount = _vm.messages.length;
    }
  }

  void _onViewModelChanged() {
    _syncVisualState();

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
          final activeAlert = _vm.activeAlert;
          final confirmedCount = _vm.confirmedAlertCount;
          final unreadChat = _selectedTab == 1
              ? 0
              : (_vm.messages.length - _lastSeenMessageCount).clamp(0, 99);
          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;
          final navPaddingBottom = MediaQuery.paddingOf(context).bottom;

          final headerStatus = activeAlert != null
              ? 'Rescatista · Caída confirmada'
              : _vm.location != null
              ? 'Rescatista · Señal recibida'
              : 'Rescatista · Esperando GPS';

          final headerStatusColor = activeAlert != null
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
                  Column(
                    children: [
                      ExpeditionTopBar(
                        title: 'Guardia activa',
                        statusText: headerStatus,
                        statusColor: headerStatusColor,
                        onExit: _handleExit,
                        isExiting: _isExiting,
                      ),
                      Expanded(
                        child: IndexedStack(
                          index: _selectedTab,
                          children: [
                            _buildRescueDashboardTab(
                              context,
                              activeAlert: activeAlert,
                              confirmedCount: confirmedCount,
                              bottomClearance: 88 + navPaddingBottom,
                            ),
                            ChatSection(
                              currentRole: Role.rescatista,
                              messages: _vm.messages,
                              onSend: _vm.sendMessage,
                              bottomReservedHeight: keyboardOpen
                                  ? 0
                                  : 86 + navPaddingBottom,
                              errorMessage:
                                  _vm.errors['send'] ??
                                  _vm.errors['messages'] ??
                                  _vm.errors['backend'],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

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
                              _messagesInitialized = true;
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

  Widget _buildRescueDashboardTab(
    BuildContext context, {
    required FallEvent? activeAlert,
    required int confirmedCount,
    required double bottomClearance,
  }) {
    final loc = _vm.location;
    final errors = _vm.errors;
    final backendError = errors['backend'];
    final positionsError = errors['positions'];
    final eventsError = errors['events'];
    final weatherHasError = errors.containsKey('weather');

    // Solo alertas confirmadas (excluye eventos cancelados)
    final confirmedEvents = _vm.events
        .where((e) => e.status == 'confirmed')
        .toList(growable: false)
        .reversed
        .toList(growable: false);

    final screenHeight = MediaQuery.sizeOf(context).height;
    final mapHeight = (screenHeight * 0.27).clamp(225.0, 270.0);

    final trackPoints = _vm.positions
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList(growable: false);

    return ListView(
      padding: EdgeInsets.fromLTRB(0, 12, 0, bottomClearance),
      children: [
        if (backendError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: StateNoticeBanner(
              message: 'Sin conexión con el servidor: $backendError',
              severity: NoticeSeverity.error,
            ),
          ),
        if (positionsError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: StateNoticeBanner(
              message: 'Error al recibir posiciones: $positionsError',
              severity: NoticeSeverity.error,
            ),
          ),

        if (activeAlert != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: _ActiveFallAlertBanner(
              event: activeAlert,
              formattedTime: _formatDateTime(activeAlert.createdAt),
              onLocate:
                  activeAlert.latitude != null && activeAlert.longitude != null
                  ? () => _centerOnCoordinates(
                      activeAlert.latitude!,
                      activeAlert.longitude!,
                    )
                  : null,
            ),
          ),

        // Mapa OpenStreetMap delimitado (no a pantalla completa)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Container(
            height: mapHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(color: AppColors.borderSoft, width: 1.2),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                FlutterMap(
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
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            child: _MountaineerMarker(
                              isAlert: activeAlert != null,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                if (loc == null)
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.graphite.withValues(alpha: 0.86),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusPill,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_searching_rounded,
                              size: 16,
                              color: AppColors.ivory,
                            ),
                            SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Sin ubicación del andinista',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  color: AppColors.ivory,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Atribución OpenStreetMap visible
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.ivory.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '© OpenStreetMap',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),

                // Botón Centrar dentro del mapa
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: FilledButton.icon(
                    onPressed: loc != null ? _centerOnMountaineer : null,
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: const Text('Centrar'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.pineGreen,
                      foregroundColor: AppColors.ivory,
                      disabledBackgroundColor: AppColors.ivory.withValues(
                        alpha: 0.9,
                      ),
                      disabledForegroundColor: AppColors.inkMuted,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Última posición compacta
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: _LastPositionSection(
            location: loc,
            receivedAt: _lastPositionReceivedAt,
            formatClock: _formatClock,
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Divider(),
        ),

        // Clima horizontal compacto
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: WeatherCard(
            weather: _vm.weather,
            hasError: weatherHasError,
            isLoading: _isRefreshingWeather,
            hasLocation: loc != null,
            onRetry: _handleRefreshWeather,
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Divider(),
        ),

        // Sección exclusiva de alertas confirmadas (contador = confirmedAlertCount)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: _ConfirmedAlertsSection(
            confirmedEvents: confirmedEvents,
            confirmedCount: confirmedCount,
            errorMessage: eventsError,
            formatDateTime: _formatDateTime,
            onLocate: _centerOnCoordinates,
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
          width: 44,
          height: 44,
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

class _ActiveFallAlertBanner extends StatelessWidget {
  const _ActiveFallAlertBanner({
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
                  'Caída confirmada',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.ivory,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${event.source == SensorSource.simulated ? 'Simulada' : 'Real'} · $formattedTime',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.ivory.withValues(alpha: 0.92),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (onLocate != null) ...[
            const SizedBox(width: 8),
            FilledButton(
              onPressed: onLocate,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ivory,
                foregroundColor: AppColors.emergencyRed,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 7,
                ),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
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

class _LastPositionSection extends StatelessWidget {
  const _LastPositionSection({
    required this.location,
    required this.receivedAt,
    required this.formatClock,
  });

  final GeoPoint? location;
  final DateTime? receivedAt;
  final String Function(DateTime) formatClock;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.pin_drop_outlined,
              size: 19,
              color: AppColors.pineGreen,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Última posición',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (receivedAt != null)
              Text(
                formatClock(receivedAt!),
                style: AppTheme.telemetryMono(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.pineGreen,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (location == null)
          Text(
            'Aún no se ha recibido ubicación del andinista.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.inkSecondary,
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: _PositionStat(
                  label: 'Latitud',
                  value: location!.latitude.toStringAsFixed(5),
                ),
              ),
              Container(
                width: 1,
                height: 32,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: AppColors.dividerSubtle,
              ),
              Expanded(
                child: _PositionStat(
                  label: 'Longitud',
                  value: location!.longitude.toStringAsFixed(5),
                ),
              ),
              Container(
                width: 1,
                height: 32,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: AppColors.dividerSubtle,
              ),
              _PositionStat(
                label: 'Precisión',
                value: '±${location!.accuracy.toStringAsFixed(0)} m',
              ),
            ],
          ),
      ],
    );
  }
}

class _PositionStat extends StatelessWidget {
  const _PositionStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTheme.telemetryMono(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfirmedAlertsSection extends StatelessWidget {
  const _ConfirmedAlertsSection({
    required this.confirmedEvents,
    required this.confirmedCount,
    required this.errorMessage,
    required this.formatDateTime,
    required this.onLocate,
  });

  final List<FallEvent> confirmedEvents;
  final int confirmedCount;
  final String? errorMessage;
  final String Function(DateTime) formatDateTime;
  final void Function(double latitude, double longitude) onLocate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.notifications_active_outlined,
              size: 19,
              color: confirmedCount > 0
                  ? AppColors.emergencyRed
                  : AppColors.pineGreen,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Alertas confirmadas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            StatusPill(
              label: '$confirmedCount',
              backgroundColor:
                  confirmedCount > 0 ? AppColors.redTint : AppColors.surfaceSoft,
              foregroundColor: confirmedCount > 0
                  ? AppColors.emergencyRed
                  : AppColors.inkSecondary,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (errorMessage != null) ...[
          StateNoticeBanner(
            message: 'Error al cargar alertas: $errorMessage',
            severity: NoticeSeverity.error,
          ),
          const SizedBox(height: 12),
        ],
        if (confirmedEvents.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 19,
                  color: AppColors.pineGreen,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sin alertas confirmadas en la guardia actual.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: confirmedEvents.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final event = confirmedEvents[index];
              final isSimulated = event.source == SensorSource.simulated;
              final hasCoords =
                  event.latitude != null && event.longitude != null;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.redTint,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(
                    color: AppColors.emergencyRed.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_rounded,
                          size: 19,
                          color: AppColors.emergencyRed,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Caída confirmada',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: AppColors.emergencyRed,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        StatusPill(
                          label: isSimulated ? 'Simulada' : 'Real',
                          backgroundColor: AppColors.surfacePure,
                          foregroundColor: isSimulated
                              ? AppColors.coral
                              : AppColors.pineGreen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            hasCoords
                                ? '${event.latitude!.toStringAsFixed(5)}, ${event.longitude!.toStringAsFixed(5)}'
                                : 'Sin coordenadas registradas',
                            style: AppTheme.telemetryMono(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.graphite,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatDateTime(event.createdAt),
                          style: AppTheme.telemetryMono(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (hasCoords) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              onLocate(event.latitude!, event.longitude!),
                          icon: const Icon(
                            Icons.my_location_rounded,
                            size: 16,
                          ),
                          label: const Text('Ver en mapa'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.emergencyRed,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
