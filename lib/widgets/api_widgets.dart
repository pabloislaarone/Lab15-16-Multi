// Componentes para mostrar el estado de la conexión con la API.
import 'package:flutter/cupertino.dart';

import '../data/api_service.dart';
import '../data/app_data.dart';
import '../theme/app_theme.dart';

/// Alerta de iOS con el error que devolvió la API (o de conexión)
void mostrarErrorApi(BuildContext context, Object error) {
  showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: const Text('No se pudo completar'),
      content: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(ApiService.mensajeDe(error)),
      ),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}

/// Píldora con el estado de la API: en línea, conectando o sin conexión
class ApiEstadoPill extends StatelessWidget {
  const ApiEstadoPill({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<EstadoApi>(
      valueListenable: AppData.estado,
      builder: (context, estado, _) {
        final (color, texto) = switch (estado) {
          EstadoApi.enLinea => (AppColors.success, 'API en línea'),
          EstadoApi.cargando => (AppColors.warning, 'Conectando...'),
          EstadoApi.sinConexion => (AppColors.danger, 'API sin conexión'),
        };
        final host = ApiService.servidor.replaceFirst('http://', '');
        return Container(
          padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
          decoration: BoxDecoration(
            color: CupertinoColors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: CupertinoColors.white.withValues(alpha: 0.18)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              Text(
                '$texto · $host',
                style: const TextStyle(
                  color: CupertinoColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Pantalla cuando no hay conexión con la API, con botón para reintentar
class SinConexion extends StatelessWidget {
  const SinConexion({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.wifi_slash,
                size: 34, color: AppColors.danger),
          ),
          const SizedBox(height: 16),
          const Text('Sin conexión con la API', style: AppText.title),
          const SizedBox(height: 6),
          Text(
            AppData.ultimoError,
            textAlign: TextAlign.center,
            style: AppText.subhead,
          ),
          const SizedBox(height: 20),
          CupertinoButton.filled(
            borderRadius: BorderRadius.circular(14),
            onPressed: AppData.cargarProductos,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}
