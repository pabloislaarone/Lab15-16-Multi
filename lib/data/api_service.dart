// Conexión con la API REST (carpeta api/ del repositorio).
// Cada método hace una petición HTTP y devuelve el resultado ya convertido.
//
//   C -> crear()       POST   /api/productos
//   R -> listar()      GET    /api/productos
//   U -> actualizar()  PUT    /api/productos/:id
//   D -> eliminar()    DELETE /api/productos/:id
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/producto.dart';

class ApiService {
  ApiService._();

  /// Si pruebas en un CELULAR REAL, escribe aquí la IP de tu laptop
  /// (la muestra la API al iniciar), por ejemplo: '192.168.1.15'.
  /// Con el emulador déjalo vacío.
  static const String ipLaptop = '';

  static const int puerto = 3000;

  /// Dirección del servidor según dónde corre la app
  static String get servidor {
    if (ipLaptop.isNotEmpty) return 'http://$ipLaptop:$puerto';
    // El emulador de Android ve a la laptop como 10.0.2.2
    if (Platform.isAndroid) return 'http://10.0.2.2:$puerto';
    return 'http://localhost:$puerto'; // simulador de iOS o escritorio
  }

  static String get _productos => '$servidor/api/productos';

  static const _json = {'Content-Type': 'application/json'};
  static const _espera = Duration(seconds: 8);

  /// URL completa de una foto que sirve la API ("/img/x.webp")
  static String? urlImagen(String? ruta) =>
      (ruta == null || ruta.isEmpty) ? null : '$servidor$ruta';

  /// GET /api: estado del servidor ({api, estado, productos})
  static Future<Map<String, dynamic>> info() async {
    final res = await http.get(Uri.parse('$servidor/api')).timeout(_espera);
    _revisar(res);
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  // R · GET: todos los productos
  static Future<List<Producto>> listar() async {
    final res = await http.get(Uri.parse(_productos)).timeout(_espera);
    _revisar(res);
    final lista = jsonDecode(utf8.decode(res.bodyBytes)) as List;
    return lista.map((e) => Producto.fromJson(e)).toList();
  }

  // C · POST: registra y devuelve el producto con su id nuevo
  static Future<Producto> crear(Producto p) async {
    final res = await http
        .post(Uri.parse(_productos), headers: _json, body: jsonEncode(p.toJson()))
        .timeout(_espera);
    _revisar(res);
    return Producto.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  // U · PUT: actualiza por id
  static Future<Producto> actualizar(Producto p) async {
    final res = await http
        .put(Uri.parse('$_productos/${p.id}'), headers: _json, body: jsonEncode(p.toJson()))
        .timeout(_espera);
    _revisar(res);
    return Producto.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  // D · DELETE: elimina por id
  static Future<void> eliminar(int id) async {
    final res = await http.delete(Uri.parse('$_productos/$id')).timeout(_espera);
    _revisar(res);
  }

  /// Si la API respondió con error (400, 404, 500...), lanza una excepción
  static void _revisar(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    String mensaje = 'Error ${res.statusCode}';
    try {
      mensaje = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['error'] ?? mensaje;
    } catch (_) {}
    throw ApiException(mensaje);
  }

  /// Texto entendible para cualquier error de conexión
  static String mensajeDe(Object error) {
    if (error is ApiException) return error.mensaje;
    if (error is SocketException || error is http.ClientException) {
      return 'No se pudo conectar con la API en $servidor. Revisa que esté encendida (npm start).';
    }
    return 'La API tardó demasiado en responder.';
  }
}

class ApiException implements Exception {
  final String mensaje;
  ApiException(this.mensaje);

  @override
  String toString() => mensaje;
}
