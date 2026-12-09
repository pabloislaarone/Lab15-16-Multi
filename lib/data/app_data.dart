// Datos de la app: los productos vienen de la API REST (ApiService)
// y se reflejan en pantalla con ValueNotifier.
import 'package:flutter/cupertino.dart';

import '../models/producto.dart';
import '../models/usuario.dart';
import 'api_service.dart';

/// Estado de la conexión con la API
enum EstadoApi { cargando, enLinea, sinConexion }

/// Imagen del catálogo que se puede elegir al registrar un producto
class ImagenCatalogo {
  final String nombre;
  final String categoria;
  final String ruta;
  const ImagenCatalogo(this.nombre, this.categoria, this.ruta);
}

/// Estado compartido de la app con ValueNotifier: cuando cambia `.value`,
/// todas las pantallas que lo escuchan se redibujan solas.
class AppData {
  AppData._(); // constructor privado: no se crean instancias

  // Ruta de las fotos en la API (public/img)
  static const String _img = '/img';

  /// Usuario de la app (pestaña Perfil)
  static final ValueNotifier<Usuario> usuario = ValueNotifier(
    const Usuario(
      nombre: 'Pablo Isla',
      email: 'pablo.isla@tecsup.edu.pe',
      telefono: '987654321',
      rol: 'Administrador',
    ),
  );

  /// Categorías con su ícono de respaldo
  static const Map<String, IconData> categorias = {
    'Laptops': CupertinoIcons.device_laptop,
    'Celulares': CupertinoIcons.device_phone_portrait,
    'Tablets': CupertinoIcons.rectangle,
    'Audio': CupertinoIcons.headphones,
    'Wearables': CupertinoIcons.clock,
    'Accesorios': CupertinoIcons.bolt,
    'Otro': CupertinoIcons.cube_box,
  };

  static IconData iconoDe(String categoria) =>
      categorias[categoria] ?? CupertinoIcons.cube_box;

  /// Productos recibidos de la API. Las pantallas lo escuchan.
  static final ValueNotifier<List<Producto>> productos = ValueNotifier([]);

  /// Estado de la conexión y último error (para mostrarlo en pantalla)
  static final ValueNotifier<EstadoApi> estado = ValueNotifier(EstadoApi.cargando);
  static String ultimoError = '';

  /// Galería de fotos para elegir al REGISTRAR un producto nuevo
  static const List<ImagenCatalogo> galeria = [
    ImagenCatalogo('MacBook Pro', 'Laptops',
        '$_img/apple-macbook-pro-14-inch-space-grey.webp'),
    ImagenCatalogo('Matebook X Pro', 'Laptops',
        '$_img/huawei-matebook-x-pro.webp'),
    ImagenCatalogo('Dell XPS 13', 'Laptops',
        '$_img/new-dell-xps-13-9300-laptop.webp'),
    ImagenCatalogo('Lenovo Yoga', 'Laptops',
        '$_img/lenovo-yoga-920.webp'),
    ImagenCatalogo('iPhone 13 Pro', 'Celulares',
        '$_img/iphone-13-pro.webp'),
    ImagenCatalogo(
        'iPhone X', 'Celulares', '$_img/iphone-x.webp'),
    ImagenCatalogo('Galaxy S10', 'Celulares',
        '$_img/samsung-galaxy-s10.webp'),
    ImagenCatalogo('Oppo F19 Pro+', 'Celulares',
        '$_img/oppo-f19-pro-plus.webp'),
    ImagenCatalogo('iPad Mini', 'Tablets',
        '$_img/ipad-mini-2021-starlight.webp'),
    ImagenCatalogo('Galaxy Tab', 'Tablets',
        '$_img/samsung-galaxy-tab-white.webp'),
    ImagenCatalogo('AirPods', 'Audio',
        '$_img/apple-airpods.webp'),
    ImagenCatalogo('AirPods Max', 'Audio',
        '$_img/apple-airpods-max-silver.webp'),
    ImagenCatalogo('HomePod Mini', 'Audio',
        '$_img/apple-homepod-mini-cosmic-grey.webp'),
    ImagenCatalogo('Echo Plus', 'Audio',
        '$_img/amazon-echo-plus.webp'),
    ImagenCatalogo('Apple Watch', 'Wearables',
        '$_img/apple-watch-series-4-gold.webp'),
    ImagenCatalogo('MagSafe Battery', 'Accesorios',
        '$_img/apple-magsafe-battery-pack.webp'),
    ImagenCatalogo('Cargador iPhone', 'Accesorios',
        '$_img/apple-iphone-charger.webp'),
    ImagenCatalogo('Funda MagSafe', 'Accesorios',
        '$_img/iphone-12-silicone-case-with-magsafe-plum.webp'),
  ];

  // ---------- Operaciones CRUD (API REST) ----------

  /// R · GET /api/productos. Si falla, guarda el error y cambia el estado.
  static Future<void> cargarProductos() async {
    estado.value = EstadoApi.cargando;
    try {
      productos.value = await ApiService.listar();
      estado.value = EstadoApi.enLinea;
    } catch (e) {
      ultimoError = ApiService.mensajeDe(e);
      estado.value = EstadoApi.sinConexion;
    }
  }

  /// C · POST /api/productos. El nuevo queda primero en la lista.
  static Future<void> agregarProducto(Producto p) async {
    final creado = await ApiService.crear(p);
    productos.value = [creado, ...productos.value];
  }

  /// U · PUT /api/productos/:id. Se reemplaza con lo que devolvió la API.
  static Future<void> actualizarProducto(Producto p) async {
    final actualizado = await ApiService.actualizar(p);
    productos.value = [
      for (final x in productos.value) x.id == actualizado.id ? actualizado : x,
    ];
  }

  /// D · DELETE /api/productos/:id
  static Future<void> eliminarProducto(int id) async {
    await ApiService.eliminar(id);
    productos.value = productos.value.where((p) => p.id != id).toList();
  }

  /// Total de unidades en stock
  static int get totalUnidades =>
      productos.value.fold<int>(0, (suma, p) => suma + p.stock);

  /// Valor total del inventario (precio x stock)
  static double get valorInventario =>
      productos.value.fold<double>(0.0, (suma, p) => suma + p.precio * p.stock);

  /// Productos con 8 unidades o menos
  static List<Producto> get stockBajo =>
      productos.value.where((p) => p.stock <= 8).toList()
        ..sort((a, b) => a.stock.compareTo(b.stock));
}
