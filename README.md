# BookFlix

> Base de app Flutter siguiendo el diseño de Figma (BookFlix): navegación con GoRouter, estado con Riverpod, modo claro/oscuro y servicios para Google Books y OMDb.

## Estructura

```
lib/
├─ main.dart                      # App + GoRouter + Shell (BottomNav + FAB expandible)
├─ config/
│  ├─ theme.dart                  # AppTheme (colores/material 3)
│  └─ api_keys.dart               # ApiKeys (Google Books / OMDb)
├─ providers/
│  ├─ theme_provider.dart         # ThemeMode StateProvider
│  ├─ books_provider.dart         # AsyncNotifier búsqueda libros
│  └─ movies_provider.dart        # AsyncNotifier búsqueda películas
├─ services/
│  ├─ books_service.dart          # Servicio Google Books (http)
│  └─ movies_service.dart         # Servicio OMDb (http)
├─ views/
│  ├─ login/login_page.dart       # Pantalla bienvenida + "Continuar como invitado"
│  ├─ home/home_page.dart         # Inicio (saludo + tarjetas de stats)
│  ├─ library/library_page.dart   # Pestañas + filtros (estructura)
│  ├─ favorites/favorites_page.dart
│  ├─ search/search_books_page.dart
│  ├─ search/search_movies_page.dart
│  └─ profile/profile_page.dart
└─ widgets/
	├─ custom_button.dart
	├─ custom_card.dart
	└─ search_bar.dart
```

## Dependencias clave
- google_fonts
- hooks_riverpod, flutter_hooks
- go_router
- http

## Cómo ejecutar

1) Instala dependencias
```powershell
flutter pub get
```
2) Ejecuta la app
```powershell
flutter run -d android
```

Opcional: ejecutar tests
```powershell
flutter test
```

## Notas
- El botón "Continuar como invitado" navega a Home.
- FAB expandible con acciones Libro (azul) y Película (rojo).
- El ícono de luna en la AppBar alterna tema claro/oscuro (StateProvider ThemeMode).
- Los servicios y providers están listos para consultar APIs reales (revisar `api_keys.dart`).
- La UI respeta colores y tipografías especificadas; integra Poppins con GoogleFonts globalmente.
