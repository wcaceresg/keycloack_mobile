# Guía: Valid Redirect URIs en Keycloak

## ¿Qué son las Valid Redirect URIs?

Las **Valid Redirect URIs** (URLs de redirección válidas) son las direcciones a las que Keycloak puede redirigir al usuario después de autenticarse. Es una medida de seguridad que previene ataques de redirección maliciosa.

## ¿Por qué son importantes?

Cuando un usuario inicia sesión con Keycloak:
1. La app abre el navegador/WebView con Keycloak
2. El usuario ingresa sus credenciales
3. Keycloak autentica al usuario
4. Keycloak **redirige** de vuelta a tu app usando el redirect URI
5. La app recibe el código de autorización y lo intercambia por tokens

Si el redirect URI no está en la lista de "Valid Redirect URIs", Keycloak **rechazará** la petición por seguridad.

## ¿Qué valor poner en Keycloak?

Para tu aplicación Flutter, el redirect URI debe ser:

```
com.example.flutterapp://callback
```

### Formato del Redirect URI

El formato es: `[SCHEME]://[PATH]`

- **SCHEME**: Es el identificador único de tu app (similar a un dominio)
  - En tu caso: `com.example.flutterapp`
  - Debe coincidir con el Bundle ID (iOS) o Package Name (Android)
  
- **PATH**: Es la ruta específica donde Keycloak redirigirá
  - En tu caso: `callback`
  - Puede ser cualquier ruta, pero debe coincidir exactamente

## Configuración en Keycloak

### Paso 1: Ir a la configuración del Cliente

1. Accede a Keycloak: http://localhost:8080
2. Inicia sesión como admin
3. Ve a **Clients** → Selecciona tu cliente (ej: `flutter-app`)
4. Ve a la pestaña **Settings**

### Paso 2: Configurar Valid Redirect URIs

En el campo **Valid redirect URIs**, agrega:

```
com.example.flutterapp://callback
```

**Importante:**
- ✅ Debe ser **exactamente** igual al valor en `keycloak_service.dart`
- ✅ No incluyas espacios antes o después
- ✅ Es case-sensitive (mayúsculas/minúsculas importan)
- ✅ Puedes agregar múltiples URIs, una por línea

### Paso 3: Configurar Valid Post Logout Redirect URIs

En el campo **Valid post logout redirect URIs**, agrega:

```
com.example.flutterapp://callback
```

Esto permite que Keycloak redirija después de cerrar sesión.

### Ejemplo de configuración completa:

```
Valid redirect URIs:
com.example.flutterapp://callback

Valid post logout redirect URIs:
com.example.flutterapp://callback

Web origins:
*
```

## Variaciones comunes

### Si quieres múltiples paths:

```
com.example.flutterapp://callback
com.example.flutterapp://login
com.example.flutterapp://logout
```

### Si usas diferentes entornos:

```
com.example.flutterapp://callback
com.example.flutterapp.dev://callback
com.example.flutterapp.prod://callback
```

### Para desarrollo y producción:

```
# Desarrollo
com.example.flutterapp://callback

# Producción
com.myapp.production://callback
```

## Verificación

### 1. Verifica en tu código Flutter

En `lib/services/keycloak_service.dart`:

```dart
static const String _redirectUrl = 'com.example.flutterapp://callback';
```

### 2. Verifica en Keycloak

El valor en Keycloak debe ser **exactamente igual**.

### 3. Prueba la autenticación

Si ves el error: `Invalid redirect URI`, significa que:
- El URI en Keycloak no coincide con el de tu app
- Hay espacios o caracteres extra
- El formato es incorrecto

## Configuración en Android

Para que Android reconozca el redirect URI, necesitas configurar el `AndroidManifest.xml`:

```xml
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:launchMode="singleTop">
    
    <!-- ... otros intent-filters ... -->
    
    <!-- Deep Link para Keycloak -->
    <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="com.example.flutterapp" />
    </intent-filter>
</activity>
```

## Configuración en iOS

Para que iOS reconozca el redirect URI, necesitas configurar el `Info.plist`:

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

## Errores comunes

### ❌ Error: "Invalid redirect URI"

**Causa**: El URI en Keycloak no coincide con el de tu app

**Solución**:
1. Verifica que ambos sean exactamente iguales
2. No incluyas espacios
3. Verifica mayúsculas/minúsculas

### ❌ Error: "Redirect URI mismatch"

**Causa**: El URI usado en la petición no está en la lista de validos

**Solución**:
1. Agrega el URI exacto a "Valid redirect URIs" en Keycloak
2. Verifica que no haya diferencias de formato

### ❌ La app no recibe el redirect

**Causa**: El deep linking no está configurado en Android/iOS

**Solución**:
1. Configura el `AndroidManifest.xml` (Android)
2. Configura el `Info.plist` (iOS)
3. Reinstala la app después de los cambios

## Resumen

✅ **En Keycloak**: `com.example.flutterapp://callback`
✅ **En tu código**: `com.example.flutterapp://callback`
✅ **Deben ser exactamente iguales**
✅ **Configura deep linking en Android/iOS**

## Ejemplo visual en Keycloak

```
┌─────────────────────────────────────────┐
│ Client Settings                         │
├─────────────────────────────────────────┤
│ Client ID: flutter-app                  │
│                                          │
│ Valid redirect URIs:                    │
│ ┌─────────────────────────────────────┐ │
│ │ com.example.flutterapp://callback   │ │
│ └─────────────────────────────────────┘ │
│                                          │
│ Valid post logout redirect URIs:        │
│ ┌─────────────────────────────────────┐ │
│ │ com.example.flutterapp://callback   │ │
│ └─────────────────────────────────────┘ │
│                                          │
│ Web origins:                             │
│ ┌─────────────────────────────────────┐ │
│ │ *                                    │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```
