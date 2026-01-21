# Keycloak Demo - Flutter Application

Esta es una aplicación de demostración que integra Keycloak para autenticación y consume una API de prueba (JSONPlaceholder).

## Características

- ✅ Autenticación con Keycloak usando OAuth2/OpenID Connect
- ✅ Consumo de API de prueba (JSONPlaceholder)
- ✅ Manejo de tokens de acceso
- ✅ Interfaz de usuario moderna y responsive

## Inicio Rápido

### Opción 1: Usar Keycloak con Docker (Recomendado para desarrollo)

1. **Levantar Keycloak con Docker:**
   ```bash
   # Linux/Mac
   ./start-keycloak.sh
   
   # Windows
   start-keycloak.bat
   
   # O manualmente
   docker-compose up -d
   ```

2. **Acceder a Keycloak:**
   - Abre: http://localhost:8080
   - Usuario: `admin`
   - Contraseña: `admin`

3. **Configurar Keycloak:**
   - Sigue las instrucciones en [KEYCLOAK_SETUP.md](KEYCLOAK_SETUP.md)
   - Crea un cliente con ID: `flutter-app`
   - Configura el redirect URI: `com.example.flutterapp://callback`

4. **Configurar la app:**
   - El archivo `lib/services/keycloak_service.dart` ya está configurado para desarrollo local
   - Para Android Emulator: cambia `localhost` por `10.0.2.2`
   - Para dispositivos físicos: usa la IP de tu máquina

### Opción 2: Usar un servidor Keycloak existente

Si ya tienes un servidor Keycloak, edita `lib/services/keycloak_service.dart`:

```dart
static const String _issuer = 'https://your-keycloak-server.com/realms/your-realm';
static const String _clientId = 'your-client-id';
static const String _redirectUrl = 'com.example.flutterapp://callback';
```

## Configuración

### 1. Instalar dependencias

```bash
flutter pub get
```

### 2. Configurar Keycloak Server

En tu servidor Keycloak:

1. Crea un nuevo Realm (o usa uno existente)
2. Crea un nuevo Client:
   - Client ID: El mismo que uses en `_clientId`
   - Client Protocol: `openid-connect`
   - Access Type: `public` (para aplicaciones móviles)
   - Valid Redirect URIs: `com.example.flutterapp://callback`
   - Web Origins: `*` (o tu dominio específico)

### 4. Configurar Android (Opcional)

Si necesitas configurar el redirect URL en Android, edita `android/app/src/main/AndroidManifest.xml`:

```xml
<activity
    android:name=".MainActivity"
    ...
    android:launchMode="singleTop">
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="com.example.flutterapp" />
    </intent-filter>
</activity>
```

### 5. Configurar iOS (Opcional)

Si necesitas configurar el redirect URL en iOS, edita `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>com.example.flutterapp</string>
        </array>
    </dict>
</array>
```

## Uso

1. Ejecuta la aplicación:
   ```bash
   flutter run
   ```

2. En la pantalla de login, presiona "Iniciar Sesión con Keycloak"

3. Serás redirigido al servidor Keycloak para autenticarte

4. Después de autenticarte, verás la pantalla principal con:
   - Posts de la API de prueba (JSONPlaceholder)
   - Botón para obtener datos protegidos (requiere token de Keycloak)

## API de Prueba

La aplicación consume la API pública de JSONPlaceholder:
- URL: `https://jsonplaceholder.typicode.com`
- Endpoints utilizados:
  - `GET /posts` - Lista de posts
  - `GET /posts/{id}` - Post específico

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada de la aplicación
├── services/
│   ├── keycloak_service.dart # Servicio de autenticación Keycloak
│   └── api_service.dart      # Servicio para consumir APIs
└── screens/
    ├── login_screen.dart     # Pantalla de login
    └── home_screen.dart      # Pantalla principal con datos de API

docker-compose.yml            # Configuración de Docker para Keycloak
start-keycloak.sh             # Script para levantar Keycloak (Linux/Mac)
start-keycloak.bat            # Script para levantar Keycloak (Windows)
KEYCLOAK_SETUP.md             # Guía detallada de configuración de Keycloak
```

## Dependencias

- `flutter_appauth`: Para autenticación OAuth2/OpenID Connect
- `http`: Para realizar peticiones HTTP
- `shared_preferences`: Para almacenar tokens localmente

## Notas

- Esta es una aplicación de demostración. En producción, asegúrate de:
  - Usar HTTPS para todas las comunicaciones
  - Almacenar tokens de forma segura
  - Implementar refresh tokens
  - Manejar errores de red adecuadamente
  - Validar certificados SSL

## Troubleshooting

### Error: "No se puede conectar al servidor Keycloak"
- Verifica que la URL del servidor sea correcta
- Asegúrate de que el servidor Keycloak esté accesible
- Verifica la configuración de red/firewall

### Error: "Invalid redirect URI"
- Verifica que el redirect URI en Keycloak coincida exactamente con el configurado en la app
- Asegúrate de que el redirect URI esté en la lista de "Valid Redirect URIs" del cliente

### La autenticación funciona pero no se guarda la sesión
- Verifica los permisos de almacenamiento en el dispositivo
- Revisa que `shared_preferences` esté correctamente configurado

### No puedo conectar desde la app móvil a Keycloak local
- **Android Emulator**: Cambia `localhost` por `10.0.2.2` en `keycloak_service.dart`
- **iOS Simulator**: `localhost` debería funcionar
- **Dispositivo físico**: Usa la IP de tu computadora (ej: `192.168.1.100`)
  - Encuentra tu IP: `ipconfig` (Windows) o `ifconfig` (Linux/Mac)

## Documentación Adicional

- [KEYCLOAK_SETUP.md](KEYCLOAK_SETUP.md) - Guía completa de configuración de Keycloak con Docker
