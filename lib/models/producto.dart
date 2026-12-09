// Modelo: Producto
// Producto que se envía y se recibe de la API en formato JSON.
import 'package:flutter/cupertino.dart';

import '../data/app_data.dart';

class Producto {
  final int? id; // lo asigna la API; es null al registrar
  final String nombre;
  final String marca;
  final String descripcion;
  final double precio;
  final int stock;
  final String categoria;

  /// Ruta de la foto en la API ("/img/..."). Puede ser null.
  final String? imagen;

  /// Ícono de respaldo: se muestra si el producto no tiene foto
  final IconData icono;

  const Producto({
    this.id,
    required this.nombre,
    this.marca = '',
    required this.descripcion,
    required this.precio,
    required this.stock,
    required this.categoria,
    this.imagen,
    required this.icono,
  });

  /// Objeto -> JSON, para enviarlo a la API (POST / PUT)
  Map<String, Object?> toJson() {
    return {
      'nombre': nombre,
      'marca': marca,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'imagen': imagen,
    };
  }

  /// JSON -> Objeto, al recibir la respuesta de la API (GET)
  factory Producto.fromJson(Map<String, dynamic> fila) {
    return Producto(
      id: fila['id'] as int,
      nombre: fila['nombre'] as String,
      marca: fila['marca'] as String,
      descripcion: fila['descripcion'] as String,
      precio: (fila['precio'] as num).toDouble(),
      stock: fila['stock'] as int,
      categoria: fila['categoria'] as String,
      imagen: fila['imagen'] as String?,
      icono: AppData.iconoDe(fila['categoria'] as String),
    );
  }

  /// Precio con formato peruano: "S/ 3,500.00"
  String get precioFormateado => soles(precio);

  /// Da formato de soles a cualquier monto (con comas de miles)
  static String soles(double monto) {
    final partes = monto.toStringAsFixed(2).split('.');
    final entero = partes[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    return 'S/ $entero.${partes[1]}';
  }
}
