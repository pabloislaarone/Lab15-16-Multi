# TechStore · Laboratorio S15-16 (API REST)

CRUD de productos en Flutter (widgets Cupertino) que consume una API REST propia hecha con Node.js y Express.

## Cómo iniciarlo

Necesitas Node.js 18 o superior, Flutter 3.27 o superior y Android Studio (para el emulador).

**1. Encender la API** (dejar esta terminal abierta)

```bash
cd api
npm install
npm start
```

Queda en `http://localhost:3000/api/productos`. Con `npm run reset` se vuelven a cargar los productos de ejemplo.

**2. Abrir la app** (en otra terminal, desde la raíz del proyecto)

```bash
flutter pub get
flutter run
```

- **Emulador de Android:** funciona directo, la app se conecta a `10.0.2.2:3000`.
- **Celular real:** la laptop y el celular deben estar en la misma red Wi-Fi. Escribe la IP de la laptop (la muestra la API al iniciar) en `ipLaptop` de `lib/data/api_service.dart`.
- **iPhone:** necesita una Mac con Xcode.

## Endpoints

| Método | Ruta | Acción |
|---|---|---|
| GET | `/api/productos` | Lista todos |
| GET | `/api/productos/:id` | Devuelve uno |
| POST | `/api/productos` | Registra |
| PUT | `/api/productos/:id` | Actualiza |
| DELETE | `/api/productos/:id` | Elimina |

## Estructura del proyecto

```
api/
├── server.js                     # API REST con Express (rutas del CRUD)
├── data/productos.inicial.json   # Productos de ejemplo
└── public/img/                   # Fotos de los productos (/img/...)
lib/
├── main.dart                     # Arranca la app y pide los productos a la API
├── data/
│   ├── api_service.dart          # Peticiones HTTP: GET, POST, PUT, DELETE
│   └── app_data.dart             # Estado de la app (productos y conexión)
├── models/                       # Producto (toJson / fromJson) y Usuario
├── routes/app_routes.dart        # Rutas de navegación
├── theme/app_theme.dart          # Colores y estilos
├── widgets/                      # Encabezado, tarjetas, avisos y estado de la API
└── screens/                      # Inicio, Productos, Detalle, Registrar/Editar y Perfil
android/ · ios/                   # Permisos para conectarse a la API por http
docs/
├── capturas/                     # Capturas de la app
└── Lab 15-16-ISLA.pdf            # Informe
```

## Capturas

| Inicio | Productos | Registrar | Detalle |
|:---:|:---:|:---:|:---:|
| <img src="docs/capturas/02-inicio.png" width="180"> | <img src="docs/capturas/01-productos.png" width="180"> | <img src="docs/capturas/05-registrar.png" width="180"> | <img src="docs/capturas/09-actualizado.png" width="180"> |
