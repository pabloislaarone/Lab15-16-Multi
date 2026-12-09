// TechStore · Laboratorio S15-16
// CRUD de productos que consume una API REST (carpeta api/ del repo).
import 'package:flutter/cupertino.dart';

import 'data/app_data.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TechStoreApp());

  // Pide los productos a la API (GET /api/productos) al abrir la app.
  // Mientras responde, las pantallas muestran "Conectando...".
  AppData.cargarProductos();
}

class TechStoreApp extends StatelessWidget {
  const TechStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'TechStore',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
