import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../widgets/expedition_panel.dart';
import '../widgets/mountain_header_art.dart';
import 'andinista_view.dart';
import 'rescatista_view.dart';

/// Pantalla inicial de Cumbre SOS.
///
/// Presenta la identidad de expedición de alta montaña (Cotopaxi y Chimborazo)
/// y el acceso directo por rol sin inicio de sesión ni registro.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    this.onEnterAndinista,
    this.onEnterRescatista,
  });

  final VoidCallback? onEnterAndinista;
  final VoidCallback? onEnterRescatista;

  void _openAndinista(BuildContext context) {
    if (onEnterAndinista != null) {
      onEnterAndinista!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AndinistaView(),
      ),
    );
  }

  void _openRescatista(BuildContext context) {
    if (onEnterRescatista != null) {
      onEnterRescatista!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const RescatistaView(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.snowBackground,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxHeight < 660;
          final heroHeight = isCompact ? 220.0 : 275.0;

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Cabecera topográfica de expedición
                      SizedBox(
                        height: heroHeight,
                        child: TopographicMountainCanvas(
                          child: SafeArea(
                            bottom: false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const CumbreBrandMark(
                                        size: 46,
                                        onDark: true,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'CUMBRE SOS',
                                              style: TextStyle(
                                                color: AppColors.inkOnDark,
                                                fontSize: 22,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'SEGUIMIENTO Y RESCATE DE ALTA MONTAÑA',
                                              style: TextStyle(
                                                color: AppColors.inkOnDark
                                                    .withValues(alpha: 0.8),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 1.1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  const Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      _AltitudeTag(
                                        peak: 'COTOPAXI',
                                        elevation: '5.897 m',
                                      ),
                                      _AltitudeTag(
                                        peak: 'CHIMBORAZO',
                                        elevation: '6.263 m',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Telemetría de caídas, ubicación GPS y coordinación directa en cordillera.',
                                    style: TextStyle(
                                      color: AppColors.inkOnDark,
                                      fontSize: 14,
                                      height: 1.35,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Selector directo de rol
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'SELECCIONA TU ROL OPERATIVO',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(letterSpacing: 1.1),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Acceso inmediato sin registro ni inicio de sesión.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),

                            // Rol Andinista
                            ExpeditionPanel(
                              padding: const EdgeInsets.all(16),
                              accentStripeColor: AppColors.forestGreen,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: AppColors.greenTint,
                                          borderRadius: BorderRadius.circular(
                                            AppTheme.radiusSm,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.terrain_rounded,
                                          color: AppColors.forestGreen,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Andinista en ruta',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Monitoreo de acelerómetro, envío GPS, simulador y alerta automática de caída.',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton.icon(
                                    onPressed: () => _openAndinista(context),
                                    icon: const Icon(
                                      Icons.hiking_rounded,
                                      size: 20,
                                    ),
                                    label: const Text(
                                      'Entrar como andinista',
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Rol Rescatista
                            ExpeditionPanel(
                              padding: const EdgeInsets.all(16),
                              accentStripeColor: AppColors.expeditionOrange,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: AppColors.orangeTint,
                                          borderRadius: BorderRadius.circular(
                                            AppTheme.radiusSm,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.medical_services_outlined,
                                          color: AppColors.expeditionOrange,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Equipo de rescate',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Mapa en tiempo real, historial de alertas, clima en montaña y chat directo.',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton.icon(
                                    onPressed: () => _openRescatista(context),
                                    icon: const Icon(
                                      Icons.map_outlined,
                                      size: 20,
                                    ),
                                    label: const Text(
                                      'Entrar como rescatista',
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          AppColors.expeditionOrange,
                                      foregroundColor: AppColors.inkOnDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Pie institucional
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            size: 14,
                            color: AppColors.inkMuted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Proyecto académico · Monitoreo de cordillera andina',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.inkMuted),
                            ),
                          ),
                        ],
                      ),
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
}

class _AltitudeTag extends StatelessWidget {
  const _AltitudeTag({
    required this.peak,
    required this.elevation,
  });

  final String peak;
  final String elevation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDarkPanel.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(
          color: AppColors.inkOnDark.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            peak,
            style: const TextStyle(
              color: AppColors.inkOnDark,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            elevation,
            style: AppTheme.telemetryMono(
              fontSize: 10,
              color: AppColors.inkOnDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
