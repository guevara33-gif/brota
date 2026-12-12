# Brota — Hábitos diarios en tiempo real (Flutter + Firebase)

**Autora:** Ana Gabriela Guevara Martinez
**Materia:** Programación de Dispositivos Móviles — Proyecto final

Brota es una app móvil para crear hábitos pequeños, marcarlos cada día y ver cómo crecen tus rachas. Todo se sincroniza en tiempo real con Cloud Firestore: si marcas un hábito en un teléfono, aparece marcado al instante en cualquier otro dispositivo con la misma cuenta.

## Cumplimiento de requisitos

| Requisito | Cómo se cumple |
|---|---|
| 1. Firebase | `firebase_core`, configurado con FlutterFire (`lib/firebase_options.dart`, `android/app/google-services.json`). |
| 2. Autenticación usuario/contraseña | Firebase Auth con correo y contraseña: registro, inicio de sesión, recuperación de contraseña y cierre de sesión (`lib/services/auth_service.dart`). |
| 3. Cloud Firestore en tiempo real | `snapshots()` sobre `users/{uid}/habits` y `users/{uid}` (`lib/services/habit_service.dart`). |
| 4. Mínimo 3 pantallas | Login, Registro, Inicio (pestañas *Hoy* y *Progreso*) y Formulario de hábito. |
| 5. IA 100 % | Todo el código se generó con IA siguiendo el plan por fases de abajo. |

## Pantallas

1. **Login:** correo y contraseña, mostrar/ocultar contraseña, recuperar contraseña.
2. **Registro:** nombre, correo, contraseña con medidor de fuerza y confirmación.
3. **Inicio > Hoy (funcionalidad principal):** saludo, anillo de progreso del día, lista de hábitos con botón para marcarlos, racha 🔥, avance semanal y los últimos 7 días.
4. **Inicio > Progreso:** mejor racha, % de cumplimiento en 30 días, mapa de calor de 4 semanas, metas semanales y perfil con cierre de sesión.
5. **Nuevo/Editar hábito:** nombre (con sugerencias), ícono, color, meta semanal (1–7 días) y eliminar.

## Arquitectura

```
lib/
├── core/        constantes, tema y utilidades (validadores, fechas, mensajes)
├── models/      UserProfile, Habit
├── services/    AuthService, HabitService (acceso a Firebase)
├── providers/   AuthProvider, HabitProvider (estado con provider)
├── screens/     login, register, home, progress_view, habit_form
└── widgets/     auth_scaffold, habit_card, progress_ring, brand_image
```

### Modelo de datos (Firestore)

```
users/{uid}
  uid, displayName, email, createdAt
users/{uid}/habits/{habitId}
  name, iconIndex, colorIndex, weeklyGoal, completedDates[ "yyyy-MM-dd" ], createdAt
```

## Requisitos para abrir el proyecto

- **Flutter 3.50 o superior** (Dart 3.14). Verifica con `flutter --version`.
- Android Studio con Android SDK. El NDK lo descarga Gradle en la primera compilación.
- Un teléfono Android con depuración USB o un emulador.

El repositorio ya trae la configuración de Firebase del proyecto `brota-anagabriela`, con Authentication y Firestore activos y las reglas publicadas. Para probarlo basta con:

```bash
flutter pub get
flutter run
```

## Configuración (solo si quieres usar otro proyecto de Firebase)

1. Crea **tu propio** proyecto en la consola de Firebase y activa **Authentication > Correo/contraseña** y **Cloud Firestore**.
2. Regenera la configuración con tu proyecto (sustituye la del proyecto anterior):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --android-package-name com.anagabrielaguevaramartinez.brota --ios-bundle-id com.anagabrielaguevaramartinez.brota
   ```
3. Publica las reglas de seguridad:
   ```bash
   firebase deploy --only firestore:rules
   ```
4. Ejecuta:
   ```bash
   flutter pub get
   flutter test
   flutter run
   ```

## Imágenes de marca

Están en `assets/images/`. Son PNG con fondo transparente y, si falta alguno, la app dibuja un ícono de respaldo.

| Archivo | Dónde aparece |
|---|---|
| `logo.png` | Carga inicial, Login y Registro |
| `empty_habits.png` | Inicio sin hábitos |
| `all_done.png` | Tarjeta resumen al completar el día |

El ícono de la app se genera desde `assets/icon/` con `flutter_launcher_icons`:

```bash
dart run flutter_launcher_icons
```

---|---|---|
| `logo.png` | Carga inicial y Registro | 512×512 |
| `login_hero.png` | Encabezado del Login | 600×600 |
| `empty_habits.png` | Inicio sin hábitos | 600×600 |
| `all_done.png` | Tarjeta resumen al completar el día | 256×256 |

El ícono del launcher (Android `mipmap-*` / iOS `AppIcon.appiconset`) se reemplaza aparte, por ejemplo con el paquete `flutter_launcher_icons`.

---

## Metodología con IA

### Prompt inicial

> Actúa como Senior Developer y experto en UI/UX y desarrolla una aplicación móvil, utilizando el proyecto actual, preconfigurado con Firebase.

### Límites que se le pusieron a la IA

- Flutter + Firebase (Auth y Cloud Firestore) únicamente. Sin Docker y sin backend propio.
- Una app completa y pulida, no un MVP.
- Arquitectura por capas (`core / models / services / providers / screens / widgets`).
- Textos de la interfaz en español; sin dependencias innecesarias.
- No escribir ni registrar secretos ni datos sensibles en logs.

### Plan por fases (un prompt por fase)

1. **Fase 1. Base:** limpiar el proyecto, renombrar el paquete, definir el tema visual, las constantes y los validadores.
2. **Fase 2. Autenticación:** `AuthService`, `AuthProvider` y las pantallas de Login y Registro con manejo de errores.
3. **Fase 3. Datos en tiempo real:** modelo `Habit`, `HabitService` con streams y transacciones, y `HabitProvider`.
4. **Fase 4. Funcionalidad principal:** pantalla Hoy, tarjeta de hábito, anillo de progreso y formulario de hábito.
5. **Fase 5. Progreso:** estadísticas, mapa de calor, metas semanales y perfil.
6. **Fase 6. Seguridad:** reglas de Firestore y revisión OWASP (abajo).
7. **Fase 7. Pruebas y documentación:** pruebas unitarias y este README.

## Revisión de seguridad (OWASP Mobile Top 10 2024 / MASVS)

| Riesgo OWASP | Medida aplicada |
|---|---|
| **M1 Uso indebido de credenciales** | No hay credenciales de servidor en el cliente. La API key de Firebase es un identificador público; la protección real está en las reglas de Firestore. |
| **M3 Autenticación/autorización insegura** | Firebase Auth. Todas las rutas de datos exigen `request.auth.uid == uid`. Contraseña mínima de 8 caracteres con letras y números. Mensaje genérico ante credenciales incorrectas. La recuperación de contraseña responde igual exista o no la cuenta (evita enumerar usuarios). Firebase limita los intentos (`too-many-requests`). |
| **M4 Validación insuficiente de entradas** | Validación con listas blancas (regex) en el cliente **y** en `firestore.rules`: longitud, tipo, rango de índices, `weeklyGoal` de 1 a 7, historial de 130 elementos como máximo, `createdAt == request.time`, claves permitidas con `hasOnly`/`hasAll` y campos inmutables vía `affectedKeys`. |
| **M5 Comunicación insegura** | Los SDK de Firebase usan TLS siempre; la app no hace peticiones HTTP propias. |
| **M6 Controles de privacidad** | Solo se guarda nombre, correo y hábitos. Cada usuario ve únicamente sus datos y no hay colecciones públicas. |
| **M7 Protección de binarios** | Recomendado para el release: `flutter build apk --obfuscate --split-debug-info=build/symbols`. |
| **M8 Configuración incorrecta** | Regla final `match /{document=**}` que niega todo; `allow delete: if false` en perfiles. *Pendiente:* configurar firma de release propia (hoy usa la de debug) y activar Firebase App Check. |
| **M9 Almacenamiento inseguro** | La app no guarda contraseñas ni tokens en el dispositivo; la sesión la maneja el SDK de Firebase. Los campos de contraseña desactivan sugerencias y autocorrección, y la contraseña se borra tras un login fallido. |
| **M10 Criptografía insuficiente** | No hay criptografía propia: se delega en Firebase (hash de contraseñas en el servidor, TLS). |
