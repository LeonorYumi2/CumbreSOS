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

/// Vista principal del rol Andinista ("Mi ascenso").
///
/// Combina cabecera de expedición en verde pino, instrumento técnico de
/// acelerómetro, bloque GPS con confirmación real en Supabase, simulador
/// independiente y alerta circular persistente incluso en Chat.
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

  // Buffers puramente visuales para gráfica, deslizador y mensajes nuevos
  final List<double> _readingHistory = <double>[];
  SensorSource? _lastSource;
  double? _lastRecordedReading;
  double _sliderValue = 9.81;
  bool _messagesInitialized = false;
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

    if (!_messagesInitialized && _vm.messages.isNotEmpty) {
      _messagesInitialized = true;
      _lastSeenMessageCount = _vm.messages.length;
    } else if (_selectedTab == 1) {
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

          final headerStatus = isCountdown
              ? 'Posible caída · ${_vm.secondsLeft}s'
              : _vm.alert == AlertState.confirmed
              ? (_vm.alertDelivery == AlertDeliveryState.registered
                    ? 'Alerta registrada'
                    : 'Caída confirmada')
              : isSimulated
              ? 'Andinista · Fuente simulada'
              : 'Andinista · Sensor real';

          final headerStatusColor =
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
                        title: 'Mi ascenso',
                        statusText: headerStatus,
                        statusColor: headerStatusColor,
                        onExit: _handleExit,
                        isExiting: _isExiting,
                      ),

                      // Emergencia persistente sobre Monitoreo y Chat
                      FallAlertBanner(
                        alertState: _vm.alert,
                        alertDelivery: _vm.alertDelivery,
                        secondsLeft: _vm.secondsLeft,
                        onConfirmSafe: _handleConfirmSafe,
                        isBusy: _isConfirmingSafe,
                      ),

                      Expanded(
                        child: IndexedStack(
                          index: _selectedTab,
                          children: [
                            _buildTelemetryTab(
                              context,
                              bottomClearance: 120 + navPaddingBottom,
                            ),
                            ChatSection(
                              currentRole: Role.andinista,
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
                          const ExpeditionNavItem(
                            label: 'Monitoreo',
                            icon: Icons.sensors_outlined,
                            activeIcon: Icons.sensors_rounded,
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

  Widget _buildTelemetryTab(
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
    final confirmedSentAt = _vm.lastLocationSentAt;
    final isSimulated = _vm.source == SensorSource.simulated;
    final isCountdown = _vm.alert == AlertState.countdown;

    return ListView(
      padding: EdgeInsets.fromLTRB(18, 14, 18, bottomClearance),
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
            message: 'Error al guardar alerta: $saveEventError',
            severity: NoticeSeverity.error,
          ),
          const SizedBox(height: 12),
        ],

        // 1. Instrumento técnico de acelerómetro (Real o Simulada)
        AccelerometerTelemetryPanel(
          source: _vm.source,
          reading: _vm.reading,
          history: List<double>.unmodifiable(_readingHistory),
          isLoading: _vm.active && _vm.reading == null && sensorError == null,
          errorMessage: sensorError,
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Divider(),
        ),

        // 2. Ubicación GPS y confirmación real de escritura
        _GpsSection(
          location: point,
          confirmedSentAt: confirmedSentAt,
          locationError: locationError,
          savePositionError: savePositionError,
          isLoading:
              _isRequestingGps || (point == null && locationError == null),
          onRetryGps: _handleRequestLocation,
          formatTime: _formatTime,
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Divider(),
        ),

        // 3. Simulador independiente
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

class _GpsSection extends StatelessWidget {
  const _GpsSection({
    required this.location,
    required this.confirmedSentAt,
    required this.locationError,
    required this.savePositionError,
    required this.isLoading,
    required this.onRetryGps,
    required this.formatTime,
  });

  final GeoPoint? location;
  final DateTime? confirmedSentAt;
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
              Icons.gps_fixed_rounded,
              size: 19,
              color: AppColors.pineGreen,
            ),
            const SizedBox(width: 8),
            Text(
              'Ubicación GPS',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(width: 10),
            StatusPill(
              label: pillLabel,
              backgroundColor: pillBg,
              foregroundColor: pillFg,
              dotColor: pillFg,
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
        const SizedBox(height: 12),
        if (location == null)
          Row(
            children: [
              if (isLoading && locationError == null) ...[
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.pineGreen,
                  ),
                ),
                const SizedBox(width: 10),
              ] else ...[
                const Icon(
                  Icons.location_off_outlined,
                  size: 20,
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
                  ),
                ),
              ),
              TextButton(
                onPressed: onRetryGps,
                child: const Text('Actualizar'),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _GpsMetric(
                  label: 'Latitud',
                  value: location!.latitude.toStringAsFixed(5),
                ),
              ),
              Container(
                width: 1,
                height: 34,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.dividerSubtle,
              ),
              Expanded(
                child: _GpsMetric(
                  label: 'Longitud',
                  value: location!.longitude.toStringAsFixed(5),
                ),
              ),
              Container(
                width: 1,
                height: 34,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.dividerSubtle,
              ),
              _GpsMetric(
                label: 'Precisión',
                value: '±${location!.accuracy.toStringAsFixed(0)} m',
              ),
            ],
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.cloud_done_outlined,
              size: 18,
              color: AppColors.inkSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                confirmedSentAt != null
                    ? 'Último envío · ${formatTime(confirmedSentAt!)}'
                    : 'Sin envíos confirmados',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: confirmedSentAt != null
                      ? AppColors.pineGreen
                      : AppColors.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (location != null)
              TextButton(
                onPressed: onRetryGps,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Actualizar'),
              ),
          ],
        ),
      ],
    );
  }
}

class _GpsMetric extends StatelessWidget {
  const _GpsMetric({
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
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
