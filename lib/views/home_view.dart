import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../widgets/mountain_header_art.dart';
import 'andinista_view.dart';
import 'rescatista_view.dart';

/// Pantalla de inicio inmersiva de Cumbre SOS.
///
/// Presenta la fotografía del Cotopaxi a pantalla completa con la marca oficial
/// y la selección directa de roles en alto contraste. La atribución legal de la
/// fotografía y recursos se consulta desde la sección accesible de créditos.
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

  void _showCreditsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.ivory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Créditos y licencias',
                        style: Theme.of(sheetContext).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.graphite,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const _CreditItem(
                  title: 'Fotografía de portada',
                  detail:
                      'Volcán Cotopaxi (File:Cotopaxi 01.jpg) · Autor: Bernard Gagnon · Wikimedia Commons · Licencia CC BY-SA 3.0.',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                const _CreditItem(
                  title: 'Cartografía',
                  detail: 'Colaboradores de OpenStreetMap (ODbL).',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                const _CreditItem(
                  title: 'Tipografía',
                  detail: 'Manrope · SIL Open Font License 1.1.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.graphite,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Fotografía inmersiva del Cotopaxi a pantalla completa
            Image.asset(
              'assets/images/cotopaxi_andes.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0.0, -0.12),
              errorBuilder: (_, _, _) => const ColoredBox(
                color: AppColors.pineGreen,
              ),
            ),

            // Velo atmosférico alpino para contraste limpio sin ocultar la cumbre
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.24, 0.50, 0.72, 1.0],
                  colors: [
                    AppColors.graphite.withValues(alpha: 0.46),
                    AppColors.graphite.withValues(alpha: 0.08),
                    AppColors.graphite.withValues(alpha: 0.14),
                    AppColors.surfacePineDeep.withValues(alpha: 0.86),
                    AppColors.graphite.withValues(alpha: 0.97),
                  ],
                ),
              ),
            ),

            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxHeight < 660;

                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Cabecera superior: marca oficial y acceso discreto a créditos
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const CumbreBrandMark(
                                  size: 48,
                                  darkSurface: false,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Cumbre SOS',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          color: AppColors.ivory,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.4,
                                          height: 1.08,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Cotopaxi · Chimborazo',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          color: AppColors.ivory.withValues(
                                            alpha: 0.88,
                                          ),
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _showCreditsSheet(context),
                                  tooltip: 'Créditos y licencias',
                                  icon: const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.ivory,
                                    size: 22,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.graphite
                                        .withValues(alpha: 0.42),
                                    shape: const CircleBorder(),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: isCompact ? 64 : 110),

                            // Bloque protagonista sobre el lienzo fotográfico
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Expedición segura\nen alta montaña',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    color: AppColors.ivory,
                                    fontSize: isCompact ? 28 : 33,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.9,
                                    height: 1.08,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Telemetría de caídas, ubicación GPS y comunicación directa en cordillera.',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    color: AppColors.inkOnDarkMuted,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    height: 1.42,
                                  ),
                                ),
                                SizedBox(height: isCompact ? 22 : 28),

                                // Botón Andinista (marfil sobre pino oscuro: máximo contraste)
                                SizedBox(
                                  height: 60,
                                  child: FilledButton.icon(
                                    onPressed: () => _openAndinista(context),
                                    icon: const Icon(
                                      Icons.terrain_rounded,
                                      size: 22,
                                    ),
                                    label: const Text('Entrar como andinista'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.ivory,
                                      foregroundColor: AppColors.graphite,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusMd,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Botón Rescatista (coral de rescate)
                                SizedBox(
                                  height: 60,
                                  child: FilledButton.icon(
                                    onPressed: () => _openRescatista(context),
                                    icon: const Icon(
                                      Icons.explore_rounded,
                                      size: 22,
                                    ),
                                    label: const Text('Entrar como rescatista'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.coral,
                                      foregroundColor: AppColors.ivory,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusMd,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreditItem extends StatelessWidget {
  const _CreditItem({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          detail,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
