import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../widgets/mountain_header_art.dart';
import 'andinista_view.dart';
import 'rescatista_view.dart';

/// Pantalla inicial inmersiva de Cumbre SOS.
///
/// Presenta fotografía local del volcán Cotopaxi en los Andes ecuatorianos,
/// identidad original de marca y selección directa de roles sin registro.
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.graphite,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fotografía protagonista local de los Andes ecuatorianos (Cotopaxi)
          Image.asset(
            'assets/images/cotopaxi_andes.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.25),
            errorBuilder: (_, _, _) => const ColoredBox(
              color: AppColors.pineGreen,
            ),
          ),

          // Velo atmosférico superior e inferior para contraste editorial limpio
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.22, 0.48, 0.72, 1.0],
                colors: [
                  AppColors.graphite.withValues(alpha: 0.42),
                  AppColors.graphite.withValues(alpha: 0.08),
                  AppColors.graphite.withValues(alpha: 0.18),
                  AppColors.graphite.withValues(alpha: 0.86),
                  AppColors.graphite.withValues(alpha: 0.97),
                ],
              ),
            ),
          ),

          // Contenido inmersivo con protección contra desbordamientos
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isShort = constraints.maxHeight < 640;

                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Marca y ubicación geográfica
                          Row(
                            children: [
                              const CumbreBrandMark(
                                size: 42,
                                darkSurface: false,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Cumbre SOS',
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        color: AppColors.ivory,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                        height: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Cotopaxi · Chimborazo',
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        color: AppColors.ivory.withValues(
                                          alpha: 0.85,
                                        ),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.graphite.withValues(
                                    alpha: 0.45,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusPill,
                                  ),
                                  border: Border.all(
                                    color: AppColors.ivory.withValues(
                                      alpha: 0.22,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'ANDES · EC',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    color: AppColors.ivory,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: isShort ? 72 : 140),

                          // Bloque editorial inferior y selección elegante de roles
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Seguimiento y rescate en alta montaña',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  color: AppColors.ivory,
                                  fontSize: isShort ? 26 : 31,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.8,
                                  height: 1.12,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Detección de caídas, ubicación GPS en vivo y comunicación directa en cordillera.',
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  color: AppColors.inkOnDarkMuted,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  height: 1.45,
                                ),
                              ),
                              SizedBox(height: isShort ? 22 : 28),

                              // Botón principal: Andinista
                              _RoleActionButton(
                                label: 'Entrar como andinista',
                                subtitle: 'Acelerómetro, GPS, simulador y alertas',
                                icon: Icons.terrain_rounded,
                                backgroundColor: AppColors.ivory,
                                foregroundColor: AppColors.graphite,
                                subtitleColor: AppColors.inkSecondary,
                                iconBackgroundColor: AppColors.pineTint,
                                iconColor: AppColors.pineGreen,
                                onTap: () => _openAndinista(context),
                              ),

                              const SizedBox(height: 12),

                              // Botón secundario: Rescatista
                              _RoleActionButton(
                                label: 'Entrar como rescatista',
                                subtitle: 'Mapa en vivo, clima, alertas y chat',
                                icon: Icons.explore_rounded,
                                backgroundColor: AppColors.coral,
                                foregroundColor: AppColors.ivory,
                                subtitleColor: AppColors.ivory.withValues(
                                  alpha: 0.86,
                                ),
                                iconBackgroundColor: Colors.black.withValues(
                                  alpha: 0.16,
                                ),
                                iconColor: AppColors.ivory,
                                onTap: () => _openRescatista(context),
                              ),

                              const SizedBox(height: 18),
                              Text(
                                'Acceso inmediato sin registro · Foto: Cotopaxi, B. Gagnon (CC BY-SA 3.0)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  color: AppColors.ivory.withValues(
                                    alpha: 0.56,
                                  ),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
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

class _RoleActionButton extends StatelessWidget {
  const _RoleActionButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.subtitleColor,
    required this.iconBackgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color subtitleColor;
  final Color iconBackgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: foregroundColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: subtitleColor,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: foregroundColor.withValues(alpha: 0.78),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
