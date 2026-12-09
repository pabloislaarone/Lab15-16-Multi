// Prueba la conversión del Producto a JSON y desde JSON (lo que viaja a la API).
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab15_16_isla/models/producto.dart';

void main() {
  test('fromJson lee la respuesta de la API', () {
    final p = Producto.fromJson({
      'id': 7,
      'nombre': 'Pixel 9',
      'marca': 'Google',
      'categoria': 'Celulares',
      'descripcion': 'Prueba',
      'precio': 3299,
      'stock': 3,
      'imagen': null,
    });
    expect(p.id, 7);
    expect(p.precio, 3299.0);
    expect(p.icono, CupertinoIcons.device_phone_portrait);
  });

  test('toJson arma el cuerpo del POST / PUT', () {
    const p = Producto(
      nombre: 'Pixel 9',
      marca: 'Google',
      descripcion: 'Prueba',
      precio: 3299,
      stock: 3,
      categoria: 'Celulares',
      icono: CupertinoIcons.device_phone_portrait,
    );
    final json = p.toJson();
    expect(json['nombre'], 'Pixel 9');
    expect(json['stock'], 3);
    expect(json.containsKey('id'), isFalse); // el id lo pone la API
  });
}
