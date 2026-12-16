import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../viewmodels/session_view_model.dart';
import '../widgets/accelerometer_panel.dart';
import '../widgets/chat_section.dart';
import '../widgets/expedition_panel.dart';
import '../widgets/expedition_scaffold_chrome.dart';
import '../widgets/fall_alert_banner.dart';
import '../widgets/simulator_control_panel.dart';

/// Vista principal del rol Andinista con composición fluida sobre lienzo marfil.
///
/// Da protagonismo a la lectura numérica del acelerómetro y su gráfica, integra
/// visualmente el estado GPS, mantiene el simulador como sección independiente
/// y conserva la alerta circular de posible caída visible incluso en Chat.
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

  // Buffers puramente visuales (gráfica, deslizador, último envío, no leídos)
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
          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;
          final navPaddingBottom = MediaQuery.paddingOf(context).bottom;

          final topStatusText = isCountdown
              ? 'Posible caída · ${_vm.secondsLeft}s'
              : _vm.alert == AlertState.confirmed
              ? 'Alerta de caída enviada'
              : isSimulated
              ? 'Fuente simulada'
              : 'Sensor real';

          final topStatusColor =
              isCountdown || _vm.alert == AlertState.confirmed
              ? AppColors.emergencyRed
              : isSimulated
              ? AppColors.coral
              : AppColors.pineGreen;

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
                      roleLabel: 'Andinista',
                      onExit: _handleExit,
                      isExiting: _isExiting,
                      statusText: topStatusText,
                      statusAccentColor: topStatusColor,
                    ),

                    // Alerta persistente con indicador circular, visible en Monitoreo y Chat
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
                          _buildFluidTelemetryTab(
                            context,
                            bottomClearance: 96 + navPaddingBottom,
                          ),
                          ChatSection(
                            currentRole: Role.andinista,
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
                        ],
                      ),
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
                          label: 'Monitoreo',
                          icon: Icons.sensors_outlined,
                          activeIcon: Icons.sensors_rounded,
                          badgeCount: isCountdown ? 1 : 0,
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

  Widget _buildFluidTelemetryTab(
    BuildContext context, {
    required double bottomClearance,
  }) {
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
      padding: EdgeInsets.fromLTRB(20, 10, 20, bottomClearance),
      children: [
        if (backendError != null) ...[
          StateNoticeBanner(
            message: 'Sin conexión con el servidor: $backendError',
            severity: NoticeSeverity.error,
          ),
          const SizedBox(height: 14),
        ],
        if (saveEventError != null) ...[
          StateNoticeBanner(
            message: 'Error al registrar evento de caída: $saveEventError',
            severity: NoticeSeverity.error,
          ),
          const SizedBox(height: 14),
        ],

        // 1. Protagonista: lectura de acelerómetro y gráfica (Real o Simulada)
        AccelerometerTelemetryPanel(
          source: _vm.source,
          reading: _vm.reading,
          history: List<double>.unmodifiable(_readingHistory),
          isLoading: _vm.active && _vm.reading == null && sensorError == null,
          errorMessage: sensorError,
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: 22),
          child: Divider(),
        ),

        // 2. Estado de ubicación integrado con fluidez (sin tarjeta pesada)
        _FluidGpsSection(
          location: point,
          lastSentAt: _lastLocationSentAt,
          locationError: locationError,
          savePositionError: savePositionError,
          isLoading:
              _isRequestingGps || (point == null && locationError == null),
          onRetryGps: _handleRequestLocation,
          formatTime: _formatTime,
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: 22),
          child: Divider(),
        ),

        // 3. Sección independiente del simulador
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

class _FluidGpsSection extends StatelessWidget {
  const _FluidGpsSection({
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
        ? ('Error GPS', AppColors.redTint, AppColors.emergencyRed)
        : location != null
        ? ('Activo', AppColors.pineTint, AppColors.pineGreen)
        : isLoading
        ? ('Buscando', AppColors.coralTint, AppColors.coral)
        : ('Sin señal', AppColors.surfaceSoft, AppColors.inkSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 19,
              color: AppColors.pineGreen,
            ),
            const SizedBox(width: 7),
            Text(
              'Ubicación GPS',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.inkSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            StatusPill(
              label: pillLabel,
              backgroundColor: pillBg,
              foregroundColor: pillFg,
              dotColor: pillFg,
            ),
            const Spacer(),
            TextButton(
              onPressed: onRetryGps,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Actualizar'),
            ),
          ],
        ),
        if (locationError != null) ...[
          const SizedBox(height: 10),
          StateNoticeBanner(
            message: locationError!,
            severity: NoticeSeverity.error,
            actionLabel: 'Reintentar',
            onAction: onRetryGps,
          ),
        ],
        if (savePositionError != null) ...[
          const SizedBox(height: 10),
          StateNoticeBanner(
            message: 'No se pudo enviar la posición: $savePositionError',
            severity: NoticeSeverity.warning,
          ),
        ],
        const SizedBox(height: 14),
        if (location == null)
          Row(
            children: [
              if (isLoading && locationError == null) ...[
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.pineGreen,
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
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _InlineMetric(
                  label: 'Latitud',
                  value: location!.latitude.toStringAsFixed(5),
                ),
              ),
              Container(
                width: 1,
                height: 30,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.dividerSubtle,
              ),
              Expanded(
                child: _InlineMetric(
                  label: 'Longitud',
                  value: location!.longitude.toStringAsFixed(5),
                ),
              ),
              Container(
                width: 1,
                height: 30,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.dividerSubtle,
              ),
              _InlineMetric(
                label: 'Precisión',
                value: '±${location!.accuracy.toStringAsFixed(0)} m',
              ),
            ],
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 15,
              color: AppColors.inkMuted,
            ),
            const SizedBox(width: 6),
            Text(
              'Último envío',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
            const Spacer(),
            Text(
              lastSentAt != null
                  ? formatTime(lastSentAt!)
                  : 'Sin envíos registrados',
              style: AppTheme.telemetryMono(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: lastSentAt != null
                    ? AppColors.pineGreen
                    : AppColors.inkMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InlineMetric extends StatelessWidget {
  const _InlineMetric({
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
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11.5,
            color: AppColors.inkMuted,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTheme.telemetryMono(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
