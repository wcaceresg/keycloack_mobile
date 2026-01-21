# Guía de Configuración de Keycloak con Docker

Esta guía te ayudará a levantar un servidor Keycloak local usando Docker y configurarlo para la aplicación Flutter.

## Requisitos Previos

- Docker instalado
- Docker Compose instalado

## Paso 1: Levantar Keycloak con Docker

1. Abre una terminal en la raíz del proyecto

2. Ejecuta el siguiente comando para levantar Keycloak:

```bash
docker-compose up -d
```

Esto iniciará:
- Keycloak en el puerto 8080
- PostgreSQL como base de datos

3. Verifica que los contenedores estén corriendo:

```bash
docker-compose ps
```

4. Espera unos segundos para que Keycloak termine de inicializar. Puedes ver los logs:

```bash
docker-compose logs -f keycloak
```

Cuando veas el mensaje `Keycloak ... started`, estará listo.

## Paso 2: Acceder a Keycloak

1. Abre tu navegador y ve a:
   ```
   http://localhost:8080
   ```

2. Haz clic en "Administration Console"

3. Inicia sesión con:
   - **Usuario**: `admin`
   - **Contraseña**: `admin`

## Paso 3: Configurar Keycloak para la App Flutter

### 3.1 Crear un Realm (Opcional)

Si quieres crear un nuevo realm:

1. En el menú superior izquierdo, haz clic en el dropdown que dice "master"
2. Selecciona "Create Realm"
3. Nombre: `flutter-app` (o el que prefieras)
4. Haz clic en "Create"

**Nota**: Puedes usar el realm "master" para pruebas, pero no es recomendado para producción.

### 3.2 Crear un Client

1. En el menú lateral izquierdo, ve a **Clients**
2. Haz clic en **Create client**

3. **General Settings**:
   - **Client type**: `OpenID Connect`
   - **Client ID**: `flutter-app` (o el que prefieras)
   - Haz clic en **Next**

4. **Capability config**:
   - ✅ **Client authentication**: Desactivado (para aplicaciones públicas)
   - ✅ **Authorization**: Opcional
   - ✅ **Standard flow**: Activado (para Authorization Code Flow)
   - ✅ **Direct access grants**: Activado (opcional, para pruebas)
   - Haz clic en **Next**

5. **Login settings**:
   - **Root URL**: Deja vacío o pon `http://localhost:8080`
   - **Home URL**: Deja vacío
   - **Valid redirect URIs**: 
     ```
     com.example.flutterapp://callback
     ```
   - **Valid post logout redirect URIs**: 
     ```
     com.example.flutterapp://callback
     ```
   - **Web origins**: 
     ```
     *
     ```
     (Para desarrollo. En producción usa tu dominio específico)
   - Haz clic en **Save**

### 3.3 Crear un Usuario de Prueba

1. En el menú lateral, ve a **Users**
2. Haz clic en **Create new user**

3. Completa:
   - **Username**: `testuser` (o el que prefieras)
   - **Email**: `test@example.com`
   - **First name**: `Test`
   - **Last name**: `User`
   - Activa **Email Verified**
   - Haz clic en **Create**

4. Configurar contraseña:
   - Ve a la pestaña **Credentials**
   - Haz clic en **Set password**
   - **Password**: `test123` (o la que prefieras)
   - **Temporary**: Desactivado
   - Haz clic en **Save**

## Paso 4: Configurar la App Flutter

Edita el archivo `lib/services/keycloak_service.dart` y actualiza:

```dart
static const String _issuer = 'http://localhost:8080/realms/master';
// O si creaste un realm nuevo:
// static const String _issuer = 'http://localhost:8080/realms/flutter-app';

static const String _clientId = 'flutter-app';
static const String _redirectUrl = 'com.example.flutterapp://callback';
```

**Importante para Android/iOS**: 
- `localhost` no funcionará en dispositivos físicos o emuladores
- Para Android Emulator, usa: `http://10.0.2.2:8080`
- Para iOS Simulator, usa: `http://localhost:8080`
- Para dispositivos físicos, usa la IP de tu máquina (ej: `http://192.168.1.100:8080`)

## Paso 5: Verificar la Configuración

1. Verifica que Keycloak esté corriendo:
   ```bash
   curl http://localhost:8080/realms/master/.well-known/openid-configuration
   ```

2. Deberías ver un JSON con la configuración de OpenID Connect

## Comandos Útiles

### Detener Keycloak
```bash
docker-compose down
```

### Detener y eliminar volúmenes (borra todos los datos)
```bash
docker-compose down -v
```

### Ver logs
```bash
docker-compose logs -f keycloak
```

### Reiniciar Keycloak
```bash
docker-compose restart keycloak
```

### Acceder a la consola de administración
```
http://localhost:8080/admin
```

## Solución de Problemas

### Keycloak no inicia
- Verifica que el puerto 8080 no esté en uso:
  ```bash
  lsof -i :8080
  ```
- Si está en uso, cambia el puerto en `docker-compose.yml`:
  ```yaml
  ports:
    - "8081:8080"  # Usa 8081 en lugar de 8080
  ```

### No puedo acceder desde la app móvil
- **Android Emulator**: Usa `http://10.0.2.2:8080` en lugar de `localhost`
- **iOS Simulator**: `localhost` debería funcionar
- **Dispositivo físico**: Usa la IP de tu computadora en la red local

### Error "Invalid redirect URI"
- Verifica que el redirect URI en Keycloak sea exactamente: `com.example.flutterapp://callback`
- Asegúrate de que esté en "Valid redirect URIs" del cliente

### La base de datos se reinicia
- Los datos se guardan en un volumen de Docker
- Si ejecutas `docker-compose down -v`, se borrarán todos los datos
- Para mantener los datos, solo usa `docker-compose down`

## Configuración para Producción

⚠️ **IMPORTANTE**: La configuración actual es solo para desarrollo. Para producción:

1. Cambia las contraseñas por defecto
2. Usa HTTPS
3. Configura un dominio real
4. Desactiva características de desarrollo
5. Usa variables de entorno para secretos
6. Configura backups de la base de datos

## Recursos Adicionales

- [Documentación oficial de Keycloak](https://www.keycloak.org/documentation)
- [Keycloak Docker Image](https://quay.io/repository/keycloak/keycloak)
- [Flutter AppAuth](https://pub.dev/packages/flutter_appauth)
