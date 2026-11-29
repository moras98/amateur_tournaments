# Notificaciones

Tande tiene **dos capas** de avisos, deliberadamente separadas:

| Capa | Cuándo | Qué necesita |
| --- | --- | --- |
| **Realtime (en la app)** | La app está abierta | Nada: ya funciona con Supabase |
| **Push remoto** | La app está en segundo plano o cerrada | Claves APNs (iOS) y FCM (Android) |

La app **publica sin la segunda capa**: el organizador ve el badge de
solicitudes pendientes en la pestaña Organizar, y con la app abierta recibe
un toast en vivo cuando entra una solicitud (y el jugador cuando le
confirman o rechazan). El push remoto es una mejora, no un requisito de
publicación.

---

## 1. Realtime (ya activo)

`supabase/migrations/0016_notifications.sql` agrega `inscriptions` a la
publicación `supabase_realtime` y le pone `replica identity full` (para que
un UPDATE traiga el estado anterior).

La app se suscribe en `lib/data/notifications/inscription_realtime.dart` y
las reglas de “¿esto merece un aviso?” viven en
`lib/features/notifications/notification_logic.dart`:

- **Organizador**: INSERT (o reapertura) en estado `pending`/`waitlisted` de
  uno de sus torneos → toast + badge actualizado.
- **Jugador**: UPDATE a `confirmed`/`rejected`/`waitlisted` de su propia
  inscripción → toast + refresco de “Mis inscripciones”.
- El jugador no recibe aviso de su propia solicitud; el organizador no
  recibe aviso de su propia decisión.

RLS hace el filtrado: Realtime sólo entrega las filas que el usuario puede
leer (el jugador las suyas, el organizador las de sus torneos). No hay que
filtrar por id en el cliente.

Al volver del segundo plano, `pushCoordinatorProvider` invalida el badge y
“Mis inscripciones” por si el socket se perdió mientras el teléfono dormía.

---

## 2. Arquitectura del push remoto

```
inscriptions INSERT/UPDATE (status)
        │  trigger notify_inscription_push (pg_net)
        ▼
Edge Function notify-inscription
        │  service role: lee torneo + device_tokens
        ├──► APNs  (iOS, HTTP/2 + JWT ES256)   ← sin Firebase
        └──► FCM   (Android, HTTP v1 + OAuth)  ← sólo el service account
        ▼
device_tokens (user_id, token, platform, locale)
```

- **iOS**: la Edge Function firma un JWT con la clave `.p8` y hace POST a
  `api.push.apple.com`. No hay SDK de Firebase en la app iOS.
- **Android**: Google sólo entrega push en segundo plano por FCM. La app usa
  el SDK de FCM (sin Analytics, sin Firestore) y la Edge Function llama a
  FCM HTTP v1 con un service account.
- El destinatario lo decide el **estado** de la fila:
  - `pending` / `waitlisted` → dueño del torneo.
  - `confirmed` / `rejected` → jugador.
  - `cancelled` → nadie.

---

## 3. Migración y despliegue

```bash
supabase db push
supabase functions deploy notify-inscription --no-verify-jwt
```

`--no-verify-jwt` es necesario porque el webhook no lleva un JWT de Supabase:
la función se autentica con el header `x-webhook-secret`.

### Secrets de la función

```bash
supabase secrets set \
  PUSH_WEBHOOK_SECRET="$(openssl rand -hex 32)" \
  APNS_KEY_ID=ABC123DEFG \
  APNS_TEAM_ID=TEAM123456 \
  APNS_PRIVATE_KEY="$(cat AuthKey_ABC123DEFG.p8)" \
  APNS_BUNDLE_ID=com.tande.app \
  APNS_ENVIRONMENT=production \
  FCM_SERVICE_ACCOUNT="$(cat service-account.json)"
```

`APNS_ENVIRONMENT` acepta `production` (App Store/TestFlight) o `sandbox`
(compilaciones de Xcode con perfil de desarrollo). Un token de sandbox
contra producción devuelve `BadDeviceToken`; no es un token inválido.

### Vault: URL y secreto del webhook

El trigger lee la URL y el secreto de **Supabase Vault** para que el repo no
contenga secretos. Ejecutar una vez en el SQL editor (con el proyecto
correcto):

```sql
select vault.create_secret(
  'https://<project-ref>.supabase.co/functions/v1/notify-inscription',
  'push_function_url',
  'Edge Function que envía los push de inscripciones'
);

select vault.create_secret(
  '<el mismo PUSH_WEBHOOK_SECRET>',
  'push_webhook_secret',
  'Header x-webhook-secret del webhook de inscripciones'
);
```

Sin esos dos secretos (o sin `pg_net`) el trigger no hace nada: no rompe la
inscripción ni la decisión.

---

## 4. iOS (APNs)

1. Apple Developer → **Keys** → crear una key con *Apple Push Notifications
   service (APNs)* habilitado. Descargar el `.p8` (sólo se puede una vez).
2. Anotar el **Key ID** y el **Team ID**.
3. El proyecto ya trae:
   - `ios/Runner/Runner.entitlements` con `aps-environment`;
   - la capability `com.apple.Push` en `project.pbxproj`;
   - `PushBridge.swift` registrando el dispositivo y manejando el tap.
4. En Xcode, verificar **Signing & Capabilities → Push Notifications** con el
   team correcto (y que el provisioning profile incluya push).
5. `APNS_BUNDLE_ID` tiene que ser exactamente `com.tande.app`.

El token APNs se guarda en `UserDefaults` y se reenvía a Dart por el canal
`tande/push`; la app lo registra en `device_tokens` con
`claim_device_token`.

---

## 5. Android (FCM)

1. Crear un proyecto en Firebase (basta con FCM; no hace falta Analytics ni
   Firestore) y agregar una app Android con el package `com.tande.app`.
2. Descargar `google-services.json` y dejarlo en
   **`android/app/google-services.json`** (está en `.gitignore`).
3. Crear una **cuenta de servicio** (Project settings → Service accounts →
   Generate new private key) y usar ese JSON como `FCM_SERVICE_ACCOUNT`.
4. Recompilar. El plugin `com.google.gms.google-services` se aplica solo si
   el archivo existe: sin él, el proyecto compila y la app funciona, pero
   `getToken` devuelve `null`.

El canal de notificación `inscriptions` y el ícono blanco
(`res/drawable/ic_notification.png`) ya están declarados en el manifest.

Android 13+ pide `POST_NOTIFICATIONS`; la app lo solicita una vez por
instalación al iniciar sesión y, si se rechaza, sigue funcionando con
Realtime. Si el usuario lo habilita después en Ajustes, el token se registra
en el siguiente arranque.

---

## 6. Cómo probar

1. Iniciar sesión en un dispositivo real (los emuladores sin Google Play no
   reciben FCM).
2. Verificar la fila:

   ```sql
   select user_id, platform, locale, created_at
   from public.device_tokens
   order by created_at desc;
   ```

3. Con la app **cerrada**, pedir una inscripción desde otra cuenta (o
   insertar una fila `pending` desde el SQL editor).
4. Revisar los logs de la función:

   ```bash
   supabase functions logs notify-inscription
   ```

   Una respuesta esperada es `{"sent":1,"removed":0,"failed":0}`.

5. Probar el tap: debe abrir `/organize/event/<id>` (organizador) o
   `/inscriptions` (jugador).

Si la app está abierta, el aviso llega por Realtime (toast). En iOS además
se muestra el banner del sistema; en Android el mensaje de foreground se
reenvía a Dart y no se duplica la notificación del sistema.

---

## 7. Limpieza y privacidad

- `device_tokens` tiene RLS: cada usuario sólo ve/edita sus filas.
- `claim_device_token` reasigna el token cuando otra cuenta inicia sesión en
  el mismo teléfono (el token es del dispositivo, no de la cuenta).
- Al cerrar sesión o eliminar la cuenta, la app borra su token **antes** de
  limpiar el JWT (si no, RLS rechaza el DELETE).
- La Edge Function borra el token cuando APNs responde `410` o FCM responde
  `404` (app desinstalada). No lo borra por `BadDeviceToken`, que suele ser
  una confusión sandbox/producción.
- El push no lleva datos personales: sólo el título del torneo, un texto
  genérico y una ruta interna.

---

## 8. Costos

- Supabase Realtime y la Edge Function entran en el plan gratuito para este
  volumen; `pg_net` no tiene costo extra.
- APNs es gratuito.
- FCM es gratuito.
- El único costo indirecto es el proyecto de Firebase (gratuito en el plan
  Spark para FCM).

---

## 9. Problemas típicos

| Síntoma | Causa probable |
| --- | --- |
| `getToken` devuelve `null` en Android | Falta `android/app/google-services.json` o la app no está registrada en Firebase con `com.tande.app`. |
| APNs `BadDeviceToken` | Token de sandbox enviado a producción (o al revés): revisar `APNS_ENVIRONMENT`. |
| APNs `403 InvalidProviderToken` | `APNS_KEY_ID`/`APNS_TEAM_ID`/`.p8` no coinciden o la key no tiene APNs habilitado. |
| FCM `404 NOT_FOUND` | Token viejo o app desinstalada; la función lo borra sola. |
| No llega nada y la tabla está vacía | El usuario no concedió notificaciones, o el `ready`/`getToken` no corrió (revisar que `hasSupabase` sea true). |
| El trigger no llama a la función | Faltan los secretos de Vault, o `pg_net` no está habilitado. |
