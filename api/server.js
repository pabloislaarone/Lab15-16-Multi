// API REST de TechStore (Lab 15-16)
// CRUD de productos que consume la app Flutter.
//
//   GET    /api/productos       -> lista todos       (READ)
//   GET    /api/productos/:id   -> uno por id        (READ)
//   POST   /api/productos       -> registra uno      (CREATE)
//   PUT    /api/productos/:id   -> actualiza uno     (UPDATE)
//   DELETE /api/productos/:id   -> elimina uno       (DELETE)
//
// Los datos se guardan en data/productos.json y las fotos se sirven
// desde /img (carpeta public/img).
const express = require('express');
const fs = require('fs');
const os = require('os');
const path = require('path');

const PUERTO = process.env.PORT || 3000;
const ARCHIVO = path.join(__dirname, 'data', 'productos.json');
const INICIAL = path.join(__dirname, 'data', 'productos.inicial.json');

// ---------- Datos (archivo JSON) ----------

// La primera vez (o con "npm run reset") copia los productos de ejemplo
if (!fs.existsSync(ARCHIVO) || process.argv.includes('--reset')) {
  fs.copyFileSync(INICIAL, ARCHIVO);
}

function leer() {
  return JSON.parse(fs.readFileSync(ARCHIVO, 'utf8'));
}

function guardar(productos) {
  fs.writeFileSync(ARCHIVO, JSON.stringify(productos, null, 2));
}

// Revisa que vengan todos los campos con el tipo correcto
function validar(body) {
  const errores = [];
  for (const campo of ['nombre', 'marca', 'categoria', 'descripcion']) {
    if (typeof body[campo] !== 'string' || body[campo].trim() === '') {
      errores.push(`"${campo}" es obligatorio`);
    }
  }
  if (typeof body.precio !== 'number' || body.precio <= 0) {
    errores.push('"precio" debe ser un número mayor a 0');
  }
  if (!Number.isInteger(body.stock) || body.stock < 0) {
    errores.push('"stock" debe ser un entero mayor o igual a 0');
  }
  return errores;
}

// Arma el producto solo con los campos permitidos
function limpiar(body) {
  return {
    nombre: body.nombre.trim(),
    marca: body.marca.trim(),
    categoria: body.categoria.trim(),
    descripcion: body.descripcion.trim(),
    precio: body.precio,
    stock: body.stock,
    imagen: body.imagen || null,
  };
}

// ---------- Servidor ----------

const app = express();
app.use(express.json());
app.use('/img', express.static(path.join(__dirname, 'public', 'img')));

// Muestra en consola cada petición que llega (método, ruta y estado)
app.use((req, res, next) => {
  res.on('finish', () => {
    console.log(`${new Date().toLocaleTimeString()}  ${req.method.padEnd(6)} ${req.originalUrl}  -> ${res.statusCode}`);
  });
  next();
});

// Estado de la API
app.get('/api', (req, res) => {
  res.json({ api: 'TechStore', estado: 'en línea', productos: leer().length });
});

// READ: todos
app.get('/api/productos', (req, res) => {
  res.json(leer());
});

// READ: uno
app.get('/api/productos/:id', (req, res) => {
  const producto = leer().find((p) => p.id === Number(req.params.id));
  if (!producto) return res.status(404).json({ error: 'Producto no encontrado' });
  res.json(producto);
});

// CREATE
app.post('/api/productos', (req, res) => {
  const errores = validar(req.body);
  if (errores.length) return res.status(400).json({ error: errores.join(', ') });

  const productos = leer();
  const id = productos.reduce((max, p) => Math.max(max, p.id), 0) + 1;
  const nuevo = { id, ...limpiar(req.body) };
  productos.push(nuevo);
  guardar(productos);
  res.status(201).json(nuevo);
});

// UPDATE
app.put('/api/productos/:id', (req, res) => {
  const productos = leer();
  const i = productos.findIndex((p) => p.id === Number(req.params.id));
  if (i === -1) return res.status(404).json({ error: 'Producto no encontrado' });

  const errores = validar(req.body);
  if (errores.length) return res.status(400).json({ error: errores.join(', ') });

  productos[i] = { id: productos[i].id, ...limpiar(req.body) };
  guardar(productos);
  res.json(productos[i]);
});

// DELETE
app.delete('/api/productos/:id', (req, res) => {
  const productos = leer();
  const i = productos.findIndex((p) => p.id === Number(req.params.id));
  if (i === -1) return res.status(404).json({ error: 'Producto no encontrado' });

  const [eliminado] = productos.splice(i, 1);
  guardar(productos);
  res.json(eliminado);
});

// '0.0.0.0' para que el celular también pueda conectarse por Wi-Fi
app.listen(PUERTO, '0.0.0.0', () => {
  console.log(`API TechStore lista en http://localhost:${PUERTO}/api/productos`);
  // IP de la laptop en la red (la que va en la app si usas un celular real)
  for (const red of Object.values(os.networkInterfaces()).flat()) {
    if (red.family === 'IPv4' && !red.internal) {
      console.log(`Desde el celular: http://${red.address}:${PUERTO}/api/productos`);
    }
  }
});
