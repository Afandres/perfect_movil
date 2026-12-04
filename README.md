# Perfect Móvil — App Flutter de seguimiento estudiantil

Cliente móvil de [Perfect](https://github.com/Afandres/perfect). Consume la API REST en Laravel para consultar estudiantes y registrar novedades desde el celular.

> Proyecto académico — Ingeniería de Software, FET.

## Funcionalidades

- Inicio de sesión con token Sanctum, guardado de forma segura en el dispositivo (`flutter_secure_storage`).
- Panel principal y perfil del usuario.
- Listado y búsqueda de estudiantes, con el historial de novedades de cada uno.
- Registro y consulta de novedades.

## Estructura

```
lib/
├── pages/      # Pantallas: login, dashboard, estudiantes, historial, novedades, perfil
├── services/   # Cliente HTTP de la API: auth, estudiantes, novedades
└── widgets/    # Tarjetas reutilizables de estudiante y novedad
```

## Stack

Flutter · Dart · `http` · `provider` · `flutter_secure_storage` · `shared_preferences`

## Ejecutar

1. Levanta la API de [Perfect](https://github.com/Afandres/perfect) (`php artisan serve --host=0.0.0.0`).
2. Cambia `baseUrl` en `lib/services/*_service.dart` por la IP de tu máquina.
3. Ejecuta:

```bash
flutter pub get
flutter run
```

## Autor

**Andrés Felipe Almario Navarro** — Desarrollador Full Stack Junior (PHP · Laravel)
[LinkedIn](https://www.linkedin.com/in/andres-almario-dev) · [GitHub](https://github.com/Afandres)
