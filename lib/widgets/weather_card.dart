import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';
import 'expedition_panel.dart';

/// Tarjeta de clima para la vista de rescatista.
///
/// Muestra temperatura (°C) y velocidad del viento (km/h).
/// Cuando ocurre un error en la API, muestra exactamente el texto
/// "No se pudo obtener el clima" y el botón "Reintentar".
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.weather,
    required this.hasError,
    required this.isLoading,
    required this.onRetry,
    this.hasLocation = false,
  });

  final Weather? weather;
  final bool hasError;
  final bool isLoading;
  final bool hasLocation;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ExpeditionPanel(
      title: 'Clima en zona del andinista',
      icon: Icons.air_rounded,
      trailing: isLoading
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.forestGreen,
              ),
            )
          : IconButton(
              onPressed: onRetry,
              tooltip: 'Actualizar clima',
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
                color: AppColors.forestGreen,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              visualDensity: VisualDensity.compact,
            ),
      child: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: AppColors.alertRed,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'No se pudo obtener el clima',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.alertRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: isLoading ? null : onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reintentar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.forestGreen,
              minimumSize: const Size(double.infinity, 42),
            ),
          ),
        ],
      );
    }

    if (isLoading && weather == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.forestGreen,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Consultando condiciones meteorológicas...',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (weather == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hasLocation
                ? 'Clima aún no consultado para la posición actual.'
                : 'Esperando ubicación del andinista para consultar el clima.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: isLoading ? null : onRetry,
            icon: const Icon(Icons.cloud_download_outlined, size: 18),
            label: const Text('Reintentar'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 40),
            ),
          ),
        ],
      );
    }

    final current = weather!;
    return Row(
      children: [
        Expanded(
          child: _WeatherMetricTile(
            icon: Icons.thermostat_rounded,
            label: 'TEMPERATURA',
            value: '${current.temperature.toStringAsFixed(1)} °C',
            accentColor: AppColors.forestGreen,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _WeatherMetricTile(
            icon: Icons.wind_power_rounded,
            label: 'VIENTO',
            value: '${current.windSpeed.toStringAsFixed(1)} km/h',
            accentColor: AppColors.secondaryGreen,
          ),
        ),
      ],
    );
  }
}

class _WeatherMetricTile extends StatelessWidget {
  const _WeatherMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.snowBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTheme.telemetryNumber(
                fontSize: 22,
                color: AppColors.inkPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
