import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../viewmodels/session_view_model.dart';
import '../widgets/accelerometer_panel.dart';
import '../widgets/chat_section.dart';
import '../widgets/expedition_panel.dart';
import '../widgets/expedition_scaffold_chrome.dart';
import '../widgets/fall_alert_banner.dart';
import '../widgets/simulator_control_panel.dart';

/// Vista principal del rol Andinista.
///
/// Integra telemetría de acelerómetro (Real o Simulada), estado y coordenadas
/// GPS, panel independiente del simulador, chat cronológico y banner persistente
/// de posible caída visible incluso al cambiar a la pestaña de Chat.
class AndinistaView extends StatefulWidget {
  const AndinistaView({
    super.key,
    this.viewModel,
  });

  final SessionViewModel? viewModel;

  @override
  State<AndinistaView> createState() => _AndinistaViewState();
}

class _AndinistaViewState extends State<AndinistaView> {
  static const int _maxHistorySamples = 45;

  late final SessionViewModel _vm;
  late final bool _ownsViewModel;

  int _selectedTab = 0;
  bool _isExiting = false;
  bool _isConfirmingSafe = false;
  bool _isRequestingGps = false;

  // Estado puramente visual para gráfica, slider, último envío y mensajes no leídos
  final List<double> _readingHistory = <double>[];
  SensorSource? _lastSource;
  double? _lastRecordedReading;
  double _sliderValue = 9.81;
  GeoPoint? _lastRecordedLocation;
  DateTime? _lastLocationSentAt;
  int _lastSeenMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _vm = widget.viewModel ?? SessionViewModel(role: Role.andinista);
    _lastSource = _vm.source;
    _vm.addListener(_onViewModelChanged);
    if (!_vm.active) {
      _vm.start();
    }
    _syncVisualBuffers();
  }

  void _onViewModelChanged() {
    _syncVisualBuffers();
  }

  void _syncVisualBuffers() {
    if (_lastSource != _vm.source) {
      _lastSource = _vm.source;
      _readingHistory.clear();
      _lastRecordedReading = null;
      if (_vm.source == SensorSource.simulated) {
        _sliderValue = (_vm.reading ?? 9.81).clamp(0.0, 40.0);
      }
    }

    final currentReading = _vm.reading;
    if (currentReading != null && currentReading != _lastRecordedReading) {
      _lastRecordedReading = currentReading;
      _readingHistory.add(currentReading);
      if (_readingHistory.length > _maxHistorySamples) {
        _readingHistory.removeAt(0);
      }
    }

    final currentLoc = _vm.location;
    if (currentLoc != null && currentLoc != _lastRecordedLocation) {
      _lastRecordedLocation = currentLoc;
      if (!_vm.errors.containsKey('savePosition') &&
          !_vm.errors.containsKey('backend')) {
        _lastLocationSentAt = DateTime.now();
      }
    }

    if (_selectedTab == 1) {
      _lastSeenMessageCount = _vm.messages.length;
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

  Future<void> _handleConfirmSafe() async {
    if (_isConfirmingSafe) return;
    setState(() => _isConfirmingSafe = true);
    try {
      await _vm.confirmSafe();
    } finally {
      if (mounted) {
        setState(() => _isConfirmingSafe = false);
      }
    }
  }

  Future<void> _handleRequestLocation() async {
    if (_isRequestingGps) return;
    setState(() => _isRequestingGps = true);
    try {
      await _vm.requestLocation();
    } finally {
      if (mounted) {
        setState(() => _isRequestingGps = false);
      }
    }
  }

  void _handleToggleSimulator(bool enabled) {
    final target = enabled ? SensorSource.simulated : SensorSource.real;
    _vm.changeSource(target);
    if (enabled) {
      setState(() => _sliderValue = 9.81);
    }
  }

  void _handleSliderChanged(double value) {
    setState(() => _sliderValue = value);
    _vm.setSimulatedReading(value);
  }

  void _handleSimulateFall() {
    if (_vm.source != SensorSource.simulated) {
      _vm.changeSource(SensorSource.simulated);
    }
    _vm.simulateFall();
  }

  @override
  void dispose() {
    _vm.removeListener(_onViewModelChanged);
    if (_ownsViewModel) {
      _vm.dispose();
    }
    super.dispose();
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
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
          final isCountdown = _vm.alert == AlertState.countdown;
          final isSimulated = _vm.source == SensorSource.simulated;
          final unreadChat = _selectedTab == 1
              ? 0
              : (_vm.messages.length - _lastSeenMessageCount).clamp(0, 99);

          final topStatusText = isCountdown
              ? 'Posible caída · ${_vm.secondsLeft}s'
              : _vm.alert == AlertState.confirmed
              ? 'Alerta SOS activa'
              : isSimulated
              ? 'Fuente simulada activa'
              : 'Sensor real activo';

          final topStatusColor =
              isCountdown || _vm.alert == AlertState.confirmed
              ? AppColors.alertRed
              : isSimulated
              ? AppColors.expeditionOrange
              : const Color(0xFF56C292);

          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;

          return Scaffold(
            backgroundColor: AppColors.snowBackground,
            resizeToAvoidBottomInset: true,
            body: Column(
              children: [
                ExpeditionTopBar(
                  roleLabel: 'Andinista',
                  onExit: _handleExit,
                  isExiting: _isExiting,
                  statusText: topStatusText,
                  statusAccentColor: topStatusColor,
                ),

                // Banner persistente de posible caída: permanece visible incluso en Chat
                FallAlertBanner(
                  alertState: _vm.alert,
                  secondsLeft: _vm.secondsLeft,
                  onConfirmSafe: _handleConfirmSafe,
                  isBusy: _isConfirmingSafe,
                ),

                Expanded(
                  child: IndexedStack(
                    index: _selectedTab,
                    children: [
                      _buildTelemetryTab(context),
                      ChatSection(
                        currentRole: Role.andinista,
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
                  label: 'Monitoreo',
                  icon: Icons.sensors_outlined,
                  activeIcon: Icons.sensors_rounded,
                  badgeCount: isCountdown ? 1 : 0,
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

  Widget _buildTelemetryTab(BuildContext context) {
    final errors = _vm.errors;
    final backendError = errors['backend'];
    final locationError = errors['location'];
    final savePositionError = errors['savePosition'];
    final sensorError = errors['sensor'];
    final saveEventError = errors['saveEvent'] ?? errors['systemMessage'];
    final point = _vm.location;
    final isSimulated = _vm.source == SensorSource.simulated;
    final isCountdown = _vm.alert == AlertState.countdown;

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
        if (saveEventError != null) ...[
          StateNoticeBanner(
            message: 'Error al registrar evento de caída: $saveEventError',
            severity: NoticeSeverity.error,
          ),
          const SizedBox(height: 12),
        ],

        // Componente unificado de acelerómetro (Real o Simulada)
        AccelerometerTelemetryPanel(
          source: _vm.source,
          reading: _vm.reading,
          history: List<double>.unmodifiable(_readingHistory),
          isLoading: _vm.active && _vm.reading == null && sensorError == null,
          errorMessage: sensorError,
        ),

        const SizedBox(height: 12),

        // Panel de estado GPS, coordenadas y último envío
        _GpsStatusPanel(
          location: point,
          lastSentAt: _lastLocationSentAt,
          locationError: locationError,
          savePositionError: savePositionError,
          isLoading: _isRequestingGps || (point == null && locationError == null),
          onRetryGps: _handleRequestLocation,
          formatTime: _formatTime,
        ),

        const SizedBox(height: 12),

        // Panel independiente de controles del simulador
        SimulatorControlPanel(
          isSimulated: isSimulated,
          sliderValue: _sliderValue,
          isLockedByCountdown: isCountdown,
          onToggleSimulated: _handleToggleSimulator,
          onSliderChanged: _handleSliderChanged,
          onSimulateFall: _handleSimulateFall,
        ),
      ],
    );
  }
}

class _GpsStatusPanel extends StatelessWidget {
  const _GpsStatusPanel({
    required this.location,
    required this.lastSentAt,
    required this.locationError,
    required this.savePositionError,
    required this.isLoading,
    required this.onRetryGps,
    required this.formatTime,
  });

  final GeoPoint? location;
  final DateTime? lastSentAt;
  final String? locationError;
  final String? savePositionError;
  final bool isLoading;
  final VoidCallback onRetryGps;
  final String Function(DateTime) formatTime;

  @override
  Widget build(BuildContext context) {
    final (pillLabel, pillBg, pillFg) = locationError != null
        ? ('ERROR GPS', AppColors.redTint, AppColors.alertRed)
        : location != null
        ? ('ACTIVO', AppColors.greenTint, AppColors.forestGreen)
        : isLoading
        ? ('BUSCANDO', AppColors.orangeTint, AppColors.expeditionOrange)
        : ('SIN SEÑAL', AppColors.surfaceMuted, AppColors.inkSecondary);

    return ExpeditionPanel(
      title: 'Ubicación GPS',
      icon: Icons.gps_fixed_rounded,
      trailing: StatusPill(
        label: pillLabel,
        backgroundColor: pillBg,
        foregroundColor: pillFg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (locationError != null) ...[
            StateNoticeBanner(
              message: locationError!,
              severity: NoticeSeverity.error,
              actionLabel: 'Reintentar',
              onAction: onRetryGps,
            ),
            const SizedBox(height: 10),
          ],
          if (savePositionError != null) ...[
            StateNoticeBanner(
              message: 'No se pudo enviar la posición: $savePositionError',
              severity: NoticeSeverity.warning,
            ),
            const SizedBox(height: 10),
          ],
          if (location == null)
            Row(
              children: [
                if (isLoading && locationError == null) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.forestGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                ] else ...[
                  const Icon(
                    Icons.location_off_outlined,
                    size: 18,
                    color: AppColors.inkMuted,
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    isLoading && locationError == null
                        ? 'Obteniendo coordenadas GPS...'
                        : 'Sin ubicación disponible',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRetryGps,
                  child: const Text('Actualizar'),
                ),
              ],
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _CoordReadout(
                    label: 'LATITUD',
                    value: location!.latitude.toStringAsFixed(5),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CoordReadout(
                    label: 'LONGITUD',
                    value: location!.longitude.toStringAsFixed(5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Precisión: ±${location!.accuracy.toStringAsFixed(0)} m',
                    style: AppTheme.telemetryMono(
                      fontSize: 12,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onRetryGps,
                  icon: const Icon(Icons.my_location_rounded, size: 15),
                  label: const Text('Actualizar'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
          const Divider(height: 18),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColors.inkSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Último envío:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  lastSentAt != null
                      ? formatTime(lastSentAt!)
                      : 'Sin envíos registrados',
                  textAlign: TextAlign.end,
                  style: AppTheme.telemetryMono(
                    fontSize: 12,
                    color: lastSentAt != null
                        ? AppColors.forestGreen
                        : AppColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoordReadout extends StatelessWidget {
  const _CoordReadout({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.snowBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTheme.telemetryMono(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
