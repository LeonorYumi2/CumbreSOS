import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../viewmodels/session_view_model.dart';
import '../widgets/chat_section.dart';
import '../widgets/expedition_panel.dart';
import '../widgets/expedition_scaffold_chrome.dart';
import '../widgets/weather_card.dart';

/// Vista principal del rol Rescatista.
///
/// Integra mapa OpenStreetMap (Flutter Map) con marcador reactivo del andinista
/// sin recargar la pantalla, botón para centrar, última posición recibida,
/// sección de alertas, tarjeta de clima y chat cronológico.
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
  // Encuadre neutro del corredor andino ecuatoriano mientras no exista señal GPS.
  // No representa una posición del andinista (no se dibuja ningún marcador).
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
  int _lastSeenMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _vm = widget.viewModel ?? SessionViewModel(role: Role.rescatista);
    _vm.addListener(_onViewModelChanged);
    if (!_vm.active) {
      _vm.start();
    }
  }

  void _onViewModelChanged() {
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

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return '$dd/$mo · $hh:$mm:$ss';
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

          final statusText = hasConfirmedAlert
              ? 'Alerta de caída confirmada'
              : _vm.location != null
              ? 'Señal de andinista recibida'
              : 'Esperando señal GPS';

          final statusColor = hasConfirmedAlert
              ? AppColors.alertRed
              : _vm.location != null
              ? const Color(0xFF56C292)
              : AppColors.expeditionOrange;

          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;

          return Scaffold(
            backgroundColor: AppColors.snowBackground,
            resizeToAvoidBottomInset: true,
            body: Column(
              children: [
                ExpeditionTopBar(
                  roleLabel: 'Rescatista',
                  onExit: _handleExit,
                  isExiting: _isExiting,
                  statusText: statusText,
                  statusAccentColor: statusColor,
                ),
                if (hasConfirmedAlert && latestEvent != null)
                  _ActiveRescueAlertStrip(
                    event: latestEvent,
                    formattedTime: _formatDateTime(latestEvent.createdAt),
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
                Expanded(
                  child: IndexedStack(
                    index: _selectedTab,
                    children: [
                      _buildRescueMapTab(context, hasConfirmedAlert),
                      ChatSection(
                        currentRole: Role.rescatista,
                        messages: _vm.messages,
                        onSend: _vm.sendMessage,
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
            bottomNavigationBar: keyboardOpen
                ? null
                : ExpeditionBottomNav(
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
                  label: 'Mapa y alertas',
                  icon: Icons.map_outlined,
                  activeIcon: Icons.map_rounded,
                  badgeCount: confirmedCount,
                  badgeIsAlert: true,
                ),
                ExpeditionNavItem(
                  label: 'Chat',
                  icon: Icons.forum_outlined,
                  activeIcon: Icons.forum_rounded,
                  badgeCount: unreadChat,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRescueMapTab(BuildContext context, bool hasConfirmedAlert) {
    final loc = _vm.location;
    final errors = _vm.errors;
    final backendError = errors['backend'];
    final positionsError = errors['positions'];
    final eventsError = errors['events'];
    final weatherHasError = errors.containsKey('weather');

    final screenHeight = MediaQuery.sizeOf(context).height;
    final mapHeight = (screenHeight * 0.34).clamp(210.0, 310.0);

    final trackPoints = _vm.positions
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
      children: [
        if (backendError != null) ...[
          StateNoticeBanner(
            message: 'Sin conexión con el servidor: $backendError',
            severity: NoticeSeverity.error,
          ),
          const SizedBox(height: 12),
        ],
        if (positionsError != null) ...[
          StateNoticeBanner(
            message: 'Error al recibir posiciones: $positionsError',
            severity: NoticeSeverity.error,
          ),
          const SizedBox(height: 12),
        ],

        // Panel del mapa OpenStreetMap (Flutter Map)
        ExpeditionPanel(
          title: 'Mapa de seguimiento',
          icon: Icons.explore_outlined,
          padding: EdgeInsets.zero,
          trailing: StatusPill(
            label: loc != null ? 'EN LÍNEA' : 'SIN SEÑAL',
            backgroundColor:
                loc != null ? AppColors.greenTint : AppColors.surfaceMuted,
            foregroundColor:
                loc != null ? AppColors.forestGreen : AppColors.inkSecondary,
          ),
          child: SizedBox(
            height: mapHeight,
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
                            strokeWidth: 3.0,
                            color: AppColors.secondaryGreen.withValues(
                              alpha: 0.85,
                            ),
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
                              isAlert: hasConfirmedAlert,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // Etiqueta superior si aún no hay ubicación del andinista
                if (loc == null)
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.forestGreen.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusSm,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_searching_rounded,
                              size: 15,
                              color: AppColors.inkOnDark,
                            ),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Sin ubicación del andinista',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.inkOnDark,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Botón para centrar mapa sobre el andinista
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: FilledButton.icon(
                    onPressed: loc != null ? _centerOnMountaineer : null,
                    icon: const Icon(Icons.my_location_rounded, size: 17),
                    label: const Text('Centrar'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.forestGreen,
                      foregroundColor: AppColors.inkOnDark,
                      disabledBackgroundColor: AppColors.surfacePanel
                          .withValues(alpha: 0.88),
                      disabledForegroundColor: AppColors.inkMuted,
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                // Atribución compacta OSM
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfacePanel.withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '© OpenStreetMap',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Última posición recibida
        _LastPositionPanel(
          location: loc,
          totalPositions: _vm.positions.length,
        ),

        const SizedBox(height: 12),

        // Tarjeta de clima
        WeatherCard(
          weather: _vm.weather,
          hasError: weatherHasError,
          isLoading: _isRefreshingWeather,
          hasLocation: loc != null,
          onRetry: _handleRefreshWeather,
        ),

        const SizedBox(height: 12),

        // Sección de alertas
        _AlertsSection(
          events: _vm.events,
          errorMessage: eventsError,
          formatDateTime: _formatDateTime,
          onSelectEventLocation: _centerOnCoordinates,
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
    final fillColor =
        isAlert ? AppColors.alertRed : AppColors.expeditionOrange;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fillColor.withValues(alpha: 0.22),
            border: Border.all(
              color: fillColor.withValues(alpha: 0.7),
              width: 1.5,
            ),
          ),
        ),
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fillColor,
            border: Border.all(color: AppColors.surfacePanel, width: 2.5),
          ),
          child: Icon(
            isAlert ? Icons.priority_high_rounded : Icons.hiking_rounded,
            size: 14,
            color: AppColors.inkOnDark,
          ),
        ),
      ],
    );
  }
}

class _ActiveRescueAlertStrip extends StatelessWidget {
  const _ActiveRescueAlertStrip({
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
      width: double.infinity,
      color: AppColors.alertRed,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.sos_rounded, color: AppColors.inkOnDark, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'CAÍDA CONFIRMADA DEL ANDINISTA',
                  style: TextStyle(
                    color: AppColors.inkOnDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Fuente: ${event.source == SensorSource.simulated ? 'Simulada' : 'Real'} · $formattedTime',
                  style: const TextStyle(
                    color: AppColors.inkOnDark,
                    fontSize: 11,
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
                backgroundColor: AppColors.snowBackground,
                foregroundColor: AppColors.alertRed,
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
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

class _LastPositionPanel extends StatelessWidget {
  const _LastPositionPanel({
    required this.location,
    required this.totalPositions,
  });

  final GeoPoint? location;
  final int totalPositions;

  @override
  Widget build(BuildContext context) {
    return ExpeditionPanel(
      title: 'Última posición recibida',
      icon: Icons.pin_drop_outlined,
      trailing: totalPositions > 0
          ? StatusPill(
              label: '$totalPositions REG.',
              backgroundColor: AppColors.surfaceMuted,
              foregroundColor: AppColors.inkSecondary,
            )
          : null,
      child: location == null
          ? Row(
              children: [
                const Icon(
                  Icons.location_off_outlined,
                  size: 18,
                  color: AppColors.inkMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aún no se ha recibido ninguna ubicación del andinista.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _PositionCell(
                        label: 'LATITUD',
                        value: location!.latitude.toStringAsFixed(5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PositionCell(
                        label: 'LONGITUD',
                        value: location!.longitude.toStringAsFixed(5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PositionCell(
                        label: 'PRECISIÓN',
                        value: '±${location!.accuracy.toStringAsFixed(0)} m',
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _PositionCell extends StatelessWidget {
  const _PositionCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.snowBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTheme.telemetryMono(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertsSection extends StatelessWidget {
  const _AlertsSection({
    required this.events,
    required this.errorMessage,
    required this.formatDateTime,
    required this.onSelectEventLocation,
  });

  final List<FallEvent> events;
  final String? errorMessage;
  final String Function(DateTime) formatDateTime;
  final void Function(double latitude, double longitude) onSelectEventLocation;

  @override
  Widget build(BuildContext context) {
    final orderedEvents = events.reversed.toList(growable: false);

    return ExpeditionPanel(
      title: 'Alertas registradas',
      icon: Icons.notifications_active_outlined,
      trailing: StatusPill(
        label: '${events.length}',
        backgroundColor: events.any((e) => e.status == 'confirmed')
            ? AppColors.redTint
            : AppColors.surfaceMuted,
        foregroundColor: events.any((e) => e.status == 'confirmed')
            ? AppColors.alertRed
            : AppColors.inkSecondary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (errorMessage != null) ...[
            StateNoticeBanner(
              message: 'Error al cargar alertas: $errorMessage',
              severity: NoticeSeverity.error,
            ),
            const SizedBox(height: 10),
          ],
          if (orderedEvents.isEmpty)
            Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 18,
                  color: AppColors.secondaryGreen,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sin alertas registradas en la sesión actual.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orderedEvents.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final event = orderedEvents[index];
                final isConfirmed = event.status == 'confirmed';
                final isSimulated = event.source == SensorSource.simulated;
                final hasCoords =
                    event.latitude != null && event.longitude != null;

                return Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: isConfirmed
                        ? AppColors.redTint
                        : AppColors.snowBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(
                      color: isConfirmed
                          ? AppColors.alertRed.withValues(alpha: 0.65)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isConfirmed
                                ? Icons.warning_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 18,
                            color: isConfirmed
                                ? AppColors.alertRed
                                : AppColors.secondaryGreen,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isConfirmed
                                  ? 'Caída confirmada'
                                  : 'Alerta cancelada · Estoy bien',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: isConfirmed
                                        ? AppColors.alertRed
                                        : AppColors.inkPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          StatusPill(
                            label: isSimulated ? 'Simulada' : 'Real',
                            backgroundColor: isSimulated
                                ? AppColors.orangeTint
                                : AppColors.greenTint,
                            foregroundColor: isSimulated
                                ? AppColors.expeditionOrange
                                : AppColors.forestGreen,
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
                                fontSize: 12,
                                color: AppColors.inkSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatDateTime(event.createdAt),
                            style: AppTheme.telemetryMono(
                              fontSize: 11,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      if (hasCoords) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => onSelectEventLocation(
                              event.latitude!,
                              event.longitude!,
                            ),
                            icon: const Icon(
                              Icons.center_focus_strong_rounded,
                              size: 15,
                            ),
                            label: const Text('Ver en mapa'),
                            style: TextButton.styleFrom(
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
      ),
    );
  }
}
