# Publicación iOS + Android — Tande

Auditoría técnica, plan de publicación, plan de marketing y modelo económico.
Base: `main` @ `c30ecd7` (incluye el scaffolding de Tande Pro, ya commiteado). Fecha: 26 de
octubre de 2026. **Alcance: publicación global (todas las tiendas/territorios) + emails por
Resend.** Lo global cambia tres cosas: el modelo de ingresos (§8), la estrategia de crecimiento
(§6) y dos límites del código que hoy sólo se ven con datos de un país (§4.8 y §4.9).

### Alcance del producto (confirmado 26/10/2026)

**La app ES:** un marketplace de descubrimiento. El organizador publica un evento con sede, fecha
y cupo; el jugador lo encuentra en el mapa o en la lista y lo contacta por WhatsApp (u otra app de
mensajería) para coordinar. La app no cobra, no arbitra y no gestiona el pago.

**La app NO ES (ideas para un futuro, fuera del lanzamiento):** cuadros/llaves, resultados,
posiciones, estadísticas, notificaciones push, chat interno, pagos, y venta a clubes o complejos
(B2B/white label). Todo eso queda **explícitamente fuera de alcance** en este plan: si aparece la
tentación de construirlo antes de publicar, la respuesta es no.

**La consecuencia buena:** el bloqueante #1 (la ficha que prometía cuadros) **deja de necesitar
código**. No hay que construir el cuadro para publicar: hay que reescribir la ficha para que diga
lo que la app hace (§6.6 y §6.7). Eran 2-3 semanas de desarrollo y ahora son 2 horas de texto.

**La consecuencia incómoda:** la monetización se queda sólo con la suscripción del organizador,
porque el B2B era la línea que pagaba el tiempo. Con este alcance, año 1 esperado: **US$ 0-70/mes**
en el mejor caso de un metro con tracción (§8). Es el costo de aprender si el marketplace funciona,
no un ingreso, y conviene decirlo así desde el principio.

**La decisión que vence con el primer upload: el nombre.** "Tande" promete cuadros que ya
decidiste no construir, está tomado por 5+ apps en las dos tiendas y no aporta nada al ASO de un
marketplace de eventos. Mientras no subas nada, `applicationId` todavía se puede cambiar gratis
(después es permanente). Alternativas alineadas al alcance: `Torneos`, `Cancha`, `Juega`,
`Torneo Cerca`, o un nombre propio sin significado (marca registrable). Si te quedás con Tande,
es una decisión consciente: el título de la ficha tiene que compensar con "torneos" y "eventos".
No hay una respuesta correcta; lo que no es correcto es descubrirlo después del primer upload.

---

## 1. Veredicto

El código está sano: `flutter analyze` limpio y **154/154 tests** en verde. Lo que falta
para publicar **no es código de pantallas** ni funciones nuevas: son cuatro cosas operativas y un
puñado de arreglos chicos.

1. **La ficha de tienda vende un producto que la app no es.** `store/play-store.md` promete
   "el cuadro se arma solo", "resultados", "posiciones", "notificaciones" y "compartir el
   cuadro por WhatsApp". En todo `lib/` hay **0 coincidencias** de `cuadro`, `llave`,
   `partido`, `resultado`, `fixture`, `standings`. La app es: mapa/lista de torneos +
   solicitud de inscripción + el organizador confirma. Si publicás así, ambas tiendas pueden
   rechazar por metadatos engañosos y, si pasa el filtro, cada persona que llega esperando el
   cuadro se va y deja 1 estrella. **Esto es el bloqueante #1.**
2. **iOS nunca se compiló.** No hay `ios/Podfile`, no hay `DEVELOPMENT_TEAM` en el proyecto
   Xcode, no hay cuenta Apple. No hace falta Mac para publicar (Codemagic, 500 min/mes
   gratis), pero sí hacen falta dos cosas que hoy no existen: **borrar cuenta dentro de la
   app** (Apple lo exige sin excepción si hay registro) y el **proveedor Apple configurado en
   Supabase** (el botón existe; si el provider no está activo, el revisor ve un login roto).
3. **Falta lo mínimo legal y operativo en las dos tiendas.** No hay borrado de cuenta (solo
   logout) y la política y los términos tienen `EMAIL_DE_CONTACTO` y no tienen URL pública.
   Con Resend el problema del email cambia de forma pero no desaparece: no hay **recuperar
   contraseña** (§4.4) y el link de confirmación no vuelve a la app (§4.1), así que quien se
   registra queda a mitad de camino y quien olvida la clave pierde la cuenta para siempre.
4. **Un bug real de pérdida de datos en el registro.** Si "Confirm email" está activo (default
   de Supabase), el alta en 3 pasos tira a la basura usuario, fecha de nacimiento, género y
   deportes: la fila de `profiles` solo recibe el nombre (ver §4.1).

Global agrega dos bloqueantes de código que no se notan con 20 torneos de prueba y sí con
datos de varios países: la consulta de torneos **no filtra por cercanía ni pagina** (trae todo
lo que hay, con el tope de 1000 filas de PostgREST) y la **moneda está hardcodeada** a peso
uruguayo (§4.8 y §4.9). Publicar en 175 países es gratis; lo que no es gratis es que la app
funcione igual de bien en todos.

Los números, sin maquillaje: con suscripción de organizador **no se paga el tiempo** a ninguna
escala razonable. La infraestructura global cuesta **US$ 679 el primer año** (Play 25 + Apple 99
+ dominio 15 + Supabase Pro 300 + Resend Pro 240) = **16 suscriptores**. Cubrir el tiempo
(266 h/año) son **110-267 suscriptores**. Lo que sí cambia el resultado es vender a clubes y
complejos fuera de las tiendas: **5 clubes a US$ 75/mes cubren el tiempo a US$ 15/h**, y 8 clubes
lo cubren a US$ 25/h. Ese es el modelo que escala globalmente; la suscripción individual es el
complemento.

**Recomendación en una línea:** 3-4 semanas hasta Android en producción y 5-6 hasta iOS, con
disponibilidad global desde el día 1 pero **una sola ciudad como mercado inicial**. No se
construye ninguna función nueva: se arreglan el alta, el contacto y la ficha, y se publica. Lo que
define si el producto sirve no es una feature, es si un organizador consigue llenar su torneo con
gente que llegó desde el mapa.

---

## 2. Estado verificado hoy (repetible)

| Ítem | Valor | Cómo se verifica |
|---|---|---|
| Analyze | limpio, 0 issues | `flutter analyze` |
| Tests | **132 / 132** | `flutter test` |
| Código | 59 archivos Dart, 11.130 LOC (+2.559 en `l10n/generated`) | `find lib -name '*.dart' -not -path '*/generated/*' \| wc -l` |
| Flutter / Dart | 3.44.4 stable / Dart 3.12.2 | `flutter --version` |
| Versión app | `1.0.0+1` | `pubspec.yaml` |
| applicationId | `com.tande.app` (permanente) | `android/app/build.gradle.kts` |
| targetSdk / minSdk | **36 / 26** (26 por Sentry 10; Android 8+) | `android/app/build.gradle.kts` |
| Firma Android | `~/upload-keystore.jks` + `android/key.properties` presentes | `ls -la` |
| Backend | `.release.env`: URL cargada (40 chars), **anon key vacía** → `build-release.sh` aborta | `awk -F= '{print $1, length($2)}' .release.env` (no imprime el valor) |
| Migraciones | 0001-0006 en repo | `ls supabase/migrations` |
| Proyecto iOS | bundle id `com.tande.app`, iOS 13.0, **sin Podfile, sin Team** | `ls ios/`, `grep DEVELOPMENT_TEAM ios/Runner.xcodeproj/project.pbxproj` |
| Push / analytics / crash | **0 dependencias** | `grep -rn "firebase\|sentry\|analytics" lib pubspec.yaml` |
| Borrar cuenta | **no existe** (solo `signOut`) | `grep -rn "deleteAccount" lib` |
| Compartir | **no existe** (solo abrir chat de WhatsApp con el organizador) | `grep -rn "share_plus\|Share\." lib` |
| Cuadros / resultados / posiciones | **0 coincidencias** | `grep -rn "cuadro\|llave\|partido\|resultado" lib` |
| Gráficos de tienda | **no hay** (ni feature graphic ni screenshots) | `find store -type f` |
| CI | **no hay** | `ls .github` |

---

## 3. Bloqueantes y faltantes por tienda

### 3.0 Bloqueante común a las dos tiendas: no se puede compilar un build real

`.release.env` línea 6 es `SUPABASE_ANON_KEY=` **vacía**. `scripts/build-release.sh` aborta con
"SUPABASE_URL / SUPABASE_ANON_KEY not filled", y sin las dos defines la app compila en modo
mock (datos de demo, sin backend). O sea: **todavía no existe ningún build con backend real**, y
el smoke test en device contra Supabase que pide `LAUNCH.md` §1 nunca se hizo. Es un minuto de
trabajo y desbloquea todo lo demás.

### 3.1 Android / Google Play

| # | Ítem | Estado | Bloqueante |
|---|---|---|---|
| A1 | Ficha que coincide con el producto | ❌ 5 de 8 bullets son falsos | **Sí** (metadatos engañosos) |
| A2 | Política de privacidad con URL pública + email real | ⚠️ email ok, falta URL pública | **Sí** |
| A3 | Borrado de cuenta declarado (in-app o link web) | ❌ hay sólo "escribinos" | **Sí** |
| A4 | Data safety coherente (nombre, email, foto, nacimiento, género, teléfono, ubicación, UGC) | ⬜ sin declarar | **Sí** |
| A5 | Cuenta Play Console ($25) + verificación de identidad | ⬜ | **Sí** |
| A6 | Test cerrado 12 testers × 14 días (cuenta personal) | ⬜ | **Sí** (reloj de 14 días) |
| A7 | AAB firmado con la upload key | ✅ script listo | No |
| A8 | Gráficos: feature 1024×500 + ≥2 capturas en es | ⬜ | **Sí** |
| A9 | Content rating (IARC) y público 18+ (la app y los legales exigen 18+) | ⬜ | **Sí** |
| A10 | Acceso para revisores (cuenta demo con torneo) | ⬜ | **Sí** |
| A11 | Email de confirmación de Supabase: **2/hora en Free** | ❌ | **Sí** en la práctica |
| A12 | Cuenta Supabase con backups (Free no tiene) | ❌ | Riesgo alto |

### 3.2 iOS / App Store

| # | Ítem | Estado | Bloqueante |
|---|---|---|---|
| I1 | Apple Developer Program (US$ 99/año) + 2FA | ⬜ | **Sí** |
| I2 | Ficha honesta (misma corrección que A1) | ❌ | **Sí** |
| I3 | **Borrar cuenta dentro de la app** (guía 5.1.1(v)) | ❌ | **Sí** – rechazo seguro |
| I4 | Sign in with Apple operativo (guía 4.8): botón existe, **provider en Supabase sin configurar** | ⚠️ | **Sí** – revisor ve login roto |
| I5 | Restaurar compras visible si hay suscripción (3.1.2) | ✅ ya está en el paywall | No |
| I6 | Disclosure de autorrenovación + links a términos/privacidad en el paywall | ✅ ya está | No |
| I7 | `PrivacyInfo.xcprivacy` (APIs de razón requerida) | ❌ | Riesgo (ITMS-91053) |
| I8 | `ITSAppUsesNonExemptEncryption` en Info.plist (evita la pregunta en cada envío) | ❌ | Molesto |
| I9 | `NSLocationWhenInUseUsageDescription` en español (hoy sólo inglés) | ⚠️ | No |
| I10 | Pipeline de build macOS (no tenés Mac → Codemagic) | ❌ | **Sí** |
| I11 | Un iPhone físico para QA/TestFlight | ❓ | **Sí** |
| I12 | App Store Connect: registro de la app, categoría, age rating 18+, capturas 6.7"/6.1"/iPad | ⬜ | **Sí** |
| I13 | Productos `tande_pro_monthly` / `tande_pro_yearly` en App Store Connect | ⬜ | Sólo si Pro se lanza |
| I14 | Guideline 4.2 (minimum functionality) | ✅ app con backend real y UGC | No |

**Sobre "no tenés Mac":** no es bloqueante. Codemagic da 500 minutos macOS gratis por mes
(Mac mini M2 a US$ 0,095/min si te pasás), compila, firma y sube a App Store Connect con una
API key. TestFlight instala en tu iPhone sin Mac. Lo único que no podés hacer sin Mac es
correr el simulador localmente — el QA se hace en device por TestFlight.

### 3.3 Legal (las dos tiendas)

- [x] Reemplazar `EMAIL_DE_CONTACTO` en `docs/privacy-policy.md` y `docs/terms-and-conditions.md`
      (email: a.morascastro@gmail.com).
- [ ] Publicar ambos en una URL propia (GitHub Pages sirve) y apuntar `AppConstants.privacyUrl` / `termsUrl`.
- [ ] Reescribir la política: hoy dice que la app "abre WhatsApp con el mensaje ya cargado
      [del cuadro]" y que "te avisa dentro de la app sobre cambios" — ninguna de las dos existe.
- [ ] Si Pro se lanza: los términos §1/§5 dicen que no se paga nada dentro de la app. Cambiar
      antes de crear los productos en las tiendas.
- [ ] Términos: agregar borrado de cuenta, retención de datos y jurisdicción.
- [ ] **Global = GDPR/LGPD/CCPA.** Si la app se puede descargar en la UE tenés obligaciones
      reales: base legal, DPA con Supabase/Resend/Apple/Google, exportación y borrado de datos
      (el borrado in-app que ya hay que hacer para Apple sirve para esto), y evaluación de
      transferencias internacionales según la región del proyecto Supabase. Para Brasil (LGPD)
      lo mismo. No es un abogado: es una lista de tres documentos. Si preferís arrancar sin la
      UE, Play y App Store permiten limitar territorios y ampliar después.

### 3.4 Global: qué cambia de verdad (y qué no)

**Lo que NO cambia:** el costo de publicar. Play y App Store cobran lo mismo por 1 país que por
175, y la app ya es es/en. Marcar "todos los territorios" es gratis y no agrega trabajo.

**Lo que SÍ cambia:**

| Tema | Estado | Qué hacer |
|---|---|---|
| Idiomas de tienda | ⬜ sólo es (y en en el repo) | Ficha localizada en **es** y **en** como mínimo; pt-BR es el siguiente por tamaño de mercado de fútbol/pádel |
| Voseo | ⚠️ `es` es la base con copy uruguayo ("Creá", "anotate") | En México/España suena extranjero. Agregar un `es` neutro es trabajo de traducción, no de código — fase 2 |
| Moneda | ✅ columna `currency` + selector por evento; formato con el separador del idioma | — |
| Escala de datos | 🟡 paginación con "ver más" y tope de 1000 filas | Falta ordenar por distancia en el servidor (RPC con haversine/PostGIS) para densidades altas |
| Precios por país | ⬜ | Activar tiers por poder de compra (Apple "alternate tiers", Google PPP): US$ 4,99 en Brasil es caro, en Suiza es barato |
| Impuestos | ✅ | Apple y Google son merchant of record y liquidan VAT/GST; vos facturás exportación de servicios en UY |
| ASO | ❌ "Tande" está tomado 5+ veces | Global empeora la colisión: el título solo no te encuentra nadie. Se gana con "torneos/cuadro/inscripción" en la descripción |
| Soporte | ⬜ | Global = husos horarios y otro idioma en las reviews. Responder en 24 h desde el día 1 |

**Decisión estratégica: publicar global ≠ lanzar global.** El producto es un marketplace por
ciudad: los organizadores son la oferta y son locales. Abrir 175 territorios el mismo día es la
forma más rápida de tener 175 listas vacías, que es peor que 1 lista vacía porque nadie vuelve a
mirar. La secuencia recomendada: **disponibilidad global, go-to-market en una ciudad por vez**
(§6.3), con un playbook repetible de 3 semanas por ciudad, y B2B (clubes/complejos) como el canal
que no depende de que la ciudad tenga densidad.

### 3.5 Resend: configuración exacta y lo que destapa

Resend es la elección correcta (el servidor de email integrado de Supabase **sólo entrega a
direcciones pre-autorizadas del equipo** — con eso no se puede registrar nadie).

| Paso | Valor |
|---|---|
| Dominio | Verificar un dominio propio en Resend con **SPF + DKIM** (y DMARC). No se puede enviar desde gmail/outlook |
| Supabase → Auth → SMTP | Host `smtp.resend.com` · Puerto `465` (SSL) · Usuario `resend` · Contraseña = API key de Resend |
| Sender | `no-reply@tudominio` con nombre "Tande" (no uses una dirección que reciba: sin buzón, las respuestas se pierden) |
| Rate limit | Al habilitar SMTP propio Supabase queda en **30 correos/hora** por defecto → subilo en Auth → Rate Limits (100-200/h) |
| Límite real | Resend Free = **3.000/mes y 100/día** → día de lanzamiento con 300 altas te quedás sin emails. Pro US$ 20/mes = 50.000 |
| Plantillas | Dashboard → Auth → Email Templates: confirmación y recuperación, con la marca (`#0F3B2A` / `#1B8A5A`). Supabase **no** tiene plantillas multi-idioma: o una bilingüe, o el "Send Email Hook" con la API de Resend para elegir idioma por `user_metadata.locale` (verificar disponibilidad en tu dashboard) |
| Redirect | Agregar `io.supabase.amateurtournaments://login-callback` a **Redirect URLs** y pasar `emailRedirectTo` en `signUp` (hoy no se pasa: §4.1) |

Con esto, la parte de Resend es **1-2 h de configuración + 2-3 h de plantillas**. Lo que no
resuelve Resend es el código que falta alrededor: recuperar contraseña (§4.4) y que el link de
confirmación vuelva a la app (§4.1).

---

## 4. Bugs y riesgos de código (verificados, no sospechas)

### 4.1 🔴 El registro en 3 pasos pierde los datos si hay confirmación por email

`lib/features/auth/signup_screen.dart:205-212`: si `session == null` (confirmación pendiente,
que es el **default** de Supabase) muestra "cuenta creada, confirmá tu email" y manda a
`/login`. Los campos de los pasos 2 y 3 (usuario, fecha de nacimiento, género, deportes)
**nunca se escriben**.

La fila de `profiles` la crea el trigger `handle_new_user()` (`supabase/migrations/0001_profiles.sql:41-55`)
y **solo copia `full_name`**. Además el default de `sports` es `'{football}'`, así que quien
eligió sólo pádel aparece con fútbol.

Efecto: el usuario confirma el mail, entra y cae en `/complete-profile` a cargar otra vez todo
lo que ya había cargado. Es el peor momento posible para pedirle algo dos veces.

**Fix recomendado (2-4 h):** mandar los campos como metadata en `signUp(..., data: {...})` y
extender el trigger para que los copie (`username`, `birth_date`, `gender`, `sports`). Cuidado
con el `username` único: si está tomado, el insert del trigger falla y el alta entera revienta
con un 500 — el trigger tiene que resolver el username con `null` + aviso, no con excepción.
Alternativa más barata (1 h): guardar el borrador en `SharedPreferences` y aplicarlo en el
primer `/complete-profile`.

**Y hay una segunda mitad del mismo bug:** `signUp` (`lib/data/auth/supabase_auth_repository.dart:52`)
**no pasa `emailRedirectTo`** (0 coincidencias en todo `lib/`), así que el link del correo apunta
al `SiteURL` del proyecto — una página web, no la app. El usuario confirma en el navegador y la
app nunca se entera (o cae en `/login` a adivinar). Con Resend esto se arregla al mismo tiempo:
pasar `emailRedirectTo: AppConstants.oauthRedirectUrl`, agregar esa URL a Redirect URLs y usar
`{{ .ConfirmationURL }}` en la plantilla.

Los dos arreglos juntos son el flujo completo de alta: **5-6 h** y es la primera cosa que hay que
hacer, porque sin eso el test cerrado de Google se llena de gente que "no puede entrar".

### 4.2 🟠 Fail-open del paywall: sin red, todos son Pro

`lib/data/billing/play_billing_service.dart:37`: `isPro => _products.isEmpty || _entitled.isNotEmpty`.
Es intencional (no bloquear testers) pero tiene dos consecuencias reales:

- Si `queryProductDetails` falla (sin red, Play caído), `_products` queda vacío y **todos**
  tienen Pro gratis. Fuga de ingresos silenciosa.
- No hay verificación server-side: el entitlement vive en el proceso. Un usuario con el APK
  modificado o un reembolso queda Pro hasta reinstalar.

**Fix (medio día + backend):** columna `pro_until timestamptz` en `profiles`, edge function que
valide el `purchaseToken` contra Play Developer API / App Store Server API, y `isPro` leyendo de
la base. El cliente sólo muestra el estado. Es el único punto del proyecto donde el cliente
"decide" algo que vale plata.

### 4.3 🟠 Sobreventa: la base no impide confirmar más equipos que el total

No hay constraint ni trigger que rechace confirmar el equipo 13 en un torneo de 12. El único
guard es la UI (`lib/features/organizer/event_requests_screen.dart:293` y `:758`). El trigger
`sync_inscription_status()` marca `full` cuando se pasa, pero no revierte ni avisa. Un
organizador que confirme desde dos dispositivos a la vez (o con la pantalla desactualizada)
puede sobrevender.

**Fix (1-2 h):** `raise exception` en el trigger cuando `confirmed + manual_confirmed >
total_teams` (con `errcode` propio y mensaje en español para mostrarlo tal cual).

### 4.4 🔴 No existe "olvidé mi contraseña"

`AuthRepository` (`lib/data/auth/auth_repository.dart:60-82`) expone `signIn`,
`signInWithOAuth`, `signUp`, `isEmailRegistered` y `signOut`. **No hay `resetPassword`**, y en
todo `lib/` hay 0 coincidencias de `reset`, `forgot`, `olvid`, `restablec` o `recovery`.

Consecuencia: quien se registra con email y contraseña y la olvida **pierde la cuenta para
siempre**. No es un detalle de UX: es la diferencia entre un usuario que vuelve y uno que
reinstala, crea otra cuenta y te deja datos huérfanos (inscripciones a torneos que ya no puede
cancelar). Con Resend ya configurado es barato:

1. `resetPasswordForEmail(email, redirectTo: AppConstants.oauthRedirectUrl)` en el repositorio.
2. Pantalla `/forgot-password` con el input y el aviso "te mandamos un correo".
3. Pantalla `/reset-password` que recibe la sesión de recuperación y pide la clave nueva.
4. Plantilla de "recovery" en Resend con la marca.

**Esfuerzo: 6-8 h.** Para una app global con registro por email, Apple lo va a notar (un revisor
que no puede recuperar la clave es un revisor que rechaza), y es la mitad que falta para que
Resend sirva de algo.

### 4.5 🟡 No hay nada de observabilidad

Cero crash reporting, cero analytics. El día 1 en producción no vas a saber si la app crashea,
en qué pantalla abandonan ni cuántas inscripciones se confirman. Play Vitals te da crashes
Android; para el embudo no tenés nada. **Fix:** Sentry Flutter (free 5k eventos) + Firebase
Analytics (free) — 3-4 h, sin tocar la lógica.

### 4.6 🟡 Sin notificaciones: el marketplace no tiene forma de volver a llamar

Un pedido de inscripción depende de que el organizador abra la app. Sin push, el jugador queda
en el aire y el organizador pierde el pedido. **Fix mínimo (6-8 h):** Supabase + FCM
(`firebase_messaging`) con un trigger/edge function en `inscriptions` insert y
`status` change. Para iOS necesita APNs key en Firebase.

### 4.7 🟢 Deuda menor

- `lib/core/utils/format.dart:3,39` — comentarios dicen "ARS" (resabio del rebase argentino).
- `README.md` decía "103 tests" cuando eran 107; hoy son 154.
- `LAUNCH.md:117` dice que la app "ya comparte el cuadro por WhatsApp": no comparte nada.
- Nombre: "Tande" está tomado por al menos 5 apps (`Tande App`, `My Tande`,
  `Tande Maker` ×3) en App Store y Play. El título funciona, pero perdés toda la búsqueda
  genérica; el ASO se gana en "torneos" + "cuadro", no en "bracket".

---

### 4.8 🔴 Global: la consulta de torneos no filtra por cercanía ni pagina

> ✅ **Implementado (parcial):** caja geográfica en el servidor, página de 200 con "ver más" y tope de 1000. Queda ordenar por distancia en el servidor para densidades altas.

`lib/data/repositories/supabase/supabase_tournament_repository.dart:41-42`:

```dart
final rows = await request.order('start_time');
```

Sin `.limit()`, sin `.range()`, sin filtro de fechas y sin caja geográfica. El radio de
"cerca tuyo" se aplica **después**, en el cliente (`:46-60`, comentario incluido: "a PostGIS RPC
is the upgrade path"). Con datos de una ciudad funciona perfecto; con datos globales:

- PostgREST corta en **1000 filas** por defecto (max rows): pasando eso, cada usuario ve un
  subconjunto arbitrario ordenado por `start_time`, **no los más cercanos**. La promesa del
  producto se rompe sin error, sin log y sin crash.
- Se traen también los torneos de 2023 al inicio de la lista, así que el tope se alcanza antes
  de lo que parece.
- Cada `fetchTournaments` dispara además una segunda consulta (`_confirmedCounts`) con los ids
  de esas filas.

**Fix (4-6 h + 1 migration):**
1. Filtro de fechas server-side: `.gte('end_time', nowIso)` (los torneos viejos no le importan a
   nadie y es lo que más crece).
2. Caja geográfica server-side con el centro del mapa/ubicación: `.gte('latitude', minLat)` etc.
   (±0.5° ≈ 55 km, más que suficiente para el radio máximo de la UI). Sin PostGIS.
3. `.limit(200)` + paginación incremental cuando el usuario mueve el mapa.
4. Índices: `(end_time)`, `(latitude, longitude)` y `(sport, start_time)`.
5. Test que falle con >1000 filas simuladas (el mock no lo va a detectar nunca).

### 4.9 🟠 Global: la moneda está hardcodeada a peso uruguayo

> ✅ **Implementado:** columna `currency` (0009), selector en el formulario y `formatCost` con el separador del idioma.

`lib/core/utils/format.dart:47-57`: `formatCost` formatea siempre con `locale: appLocale`
(`es_UY`), `symbol: '$'` y patrón `$ #,##0`. Un organizador de Madrid que escribe 25 ve
"$ 25"; uno de México que escribe 2500 ve "$ 2.500", que en México se lee como 2.500 pesos
pero en EE.UU. como 2,5 dólares. El número lo carga el organizador; la moneda la inventa la app.

**Fix mínimo (4-6 h):** columna `currency text not null default 'UYU'` en `tournaments`, con la
moneda del país del organizador como default (el mismo lookup de país que ya existe para el
código telefónico: `lib/core/utils/country_code.dart`), y `formatCost` usando
`NumberFormat.currency(locale: localeDelUsuario, name: currency)`. En la UI de creación, un
selector de moneda junto al monto. Ojo: las inscripciones se pagan **fuera de la app**, así que
esto es información, no un cobro — no hace falta conversión ni tipo de cambio.

### 4.10 🔴 En el alcance real (mapa + contacto), el contacto tiene tres agujeros

Si el producto es "encontrar el evento y escribirle al organizador", esta es la parte que no puede
fallar. Hoy falla en tres puntos:

**(a) Un torneo se puede publicar sin forma de contacto → CTA muerta.** `UserModel.canBeContacted`
(`lib/models/user_model.dart:28`) es `phone.isNotEmpty`, y el teléfono es **opcional** en el perfil
(`phoneOptional` en el ARB). El formulario de evento no pide ni valida teléfono
(`lib/features/organizer/event_form_screen.dart`, 0 coincidencias de `phone`). En el detalle, el
botón de contacto queda **deshabilitado** (`tournament_detail_screen.dart:451`) sin explicar por
qué. Resultado: el organizador ve su torneo publicado y nadie lo puede contactar; el jugador ve un
botón gris y no sabe si es un bug. Es el único camino de conversión del producto, bloqueado.

**Fix (2-3 h):** al tocar "crear evento", si `!canBeContacted`, abrir el perfil con el aviso
"para publicar tu torneo necesitás un teléfono de contacto" (y volver al formulario después). En el
detalle, si el organizador es el dueño, mostrar "agregá tu teléfono para que te puedan escribir" en
lugar del botón gris.

**(b) Sólo WhatsApp, y el fallback es texto muerto.** `lib/core/utils/contact.dart` define
`openWhatsApp` (wa.me), `openDialer` (:22) y `openEmail` (:29) — **los dos últimos no se usan en
ningún lado** (0 llamadas). El aviso de error dice "No se pudo abrir WhatsApp. Llamá al {phone}"
pero no hay acción: el usuario tiene que copiar el número a mano. Y `wa.me` en un teléfono sin
WhatsApp termina en el navegador o en nada.

**Fix (3-4 h):** un solo `contactOrganizer(context, organizer, message)` que intente
`whatsapp://send?phone=` (nativo), caiga a `https://wa.me/...` y, si los dos fallan, abra una hoja
con **Llamar / SMS / Email** — usando las dos funciones que ya existen. Con eso cumplís "WhatsApp u
otra app de mensajería" sin elegir un ganador por país, que es lo que un lanzamiento global
necesita (WhatsApp domina LatAm y España; en EE.UU. el SMS y el share sheet pesan más).

**(c) No se puede compartir el evento.** No hay `share_plus` ni hoja de compartir: lo único que
existe es el mensaje uno-a-uno al organizador. **Este es el loop de crecimiento del producto tal
como está definido:** un jugador que encuentra un torneo lo manda al grupo de su equipo, y de ahí
salen 8-16 personas que ya tienen el problema que la app resuelve. Sin esto, cada jugador llega
sólo por ads o por el póster del complejo.

**Fix (3-4 h):** `share_plus` con texto + link a la tienda:
`"Torneo {título} — {día} {hora} en {sede}. Cupo {n} equipos. Anotate en Tande: {link}"`.
En Android el link de Play; en iOS el de App Store (o un `onelink`/`app.link` si después querés
medir mejor). No hace falta página web: la tienda es la landing.

**Los tres juntos son 8-10 h y son, en este alcance, el corazón del producto.** Más las plantillas
de mensaje ya existentes (que están bien escritas y en español, y para un lanzamiento global
deberían pasar por el mismo criterio que la UI: `es`/`en`).

## 5. Plan de publicación (realista a 5-10 h/semana)

Cada fase tiene criterio de aceptación. No arranques la siguiente sin cerrar la anterior.

### Fase 0 — Decisiones y trámites (semana 1, 6-8 h)
- [ ] **Decisión de producto:** ¿el cuadro se construye antes de publicar o se reescribe la ficha?
- [ ] Crear Apple Developer Program (US$ 99) y Play Console (US$ 25). La verificación de
      identidad tarda días: hacelo el día 1.
- [ ] **Dominio propio** (Tande + Resend lo necesitan: no se puede verificar un dominio que no
      tenés, y sin dominio verificado Resend no entrega).
- [ ] **Resend**: cuenta, dominio verificado (SPF/DKIM/DMARC), SMTP en Supabase (§3.5), rate
      limit a 100-200/h, plantillas de confirmación y recuperación con la marca.
- [x] Pegar la anon key en `.release.env` (hecho; smoke test real: `GET /rest/v1/tournaments`
      → HTTP 200 y RPC `delete_account` responde 42501 = migración 0012 viva en producción).
- [ ] Decidir territorios: global desde el día 1 (§3.4) — es gratis y no agrega trabajo.
- **Criterio:** cuentas creadas, dominio verificado en Resend y un correo de prueba llegando a
  Gmail y a Outlook (no sólo a tu bandeja).

### Fase 1 — Cerrar los bloqueantes de código (semana 2, 12-16 h)
- [x] §4.1 registro: metadata + trigger + `emailRedirectTo` (las dos mitades del flujo de alta).
- [x] §4.4 recuperar contraseña: `resetPasswordForEmail`, `/forgot-password`, `/reset-password`.
- [x] Borrado de cuenta in-app: `deleteAccount` en `AuthRepository`, migración `0012` con
      cascade + RPC `delete_account`, pantalla en Perfil con doble confirmación.
      **Requisito Apple.**
- [x] §4.3 sobreventa (migración `0013`: guards con `raise` en confirmar, sumar manual y
      bajar cupo).
- [x] §4.10 el corazón del producto: exigir canal de contacto antes de publicar, contacto con
      fallback (WhatsApp → hoja de canales con Llamar/Instagram/Telegram/link) y **compartir
      el evento** con `share_plus` + link a la tienda.
- [x] §4.8 filtro por fecha + caja geográfica + `.limit()` + índices (esto es lo que hace que
      "cerca tuyo" sea verdad fuera de Montevideo).
- [x] §4.9 moneda del torneo (columna + selector + `formatCost`).
- [x] Privacidad y términos reales, con email y URL, publicados y linkeados. **(Publicados en
      GitHub Pages: moras98.github.io/amateur_tournaments. Falta la sección GDPR/LGPD si abrís
      Europa/Brasil.)**
- [x] Ficha honesta y localizada es/en (ver §6.5 y §6.6 para el texto corregido).
- **Criterio:** `flutter analyze` limpio ✓, tests ≥ 120 ✓ (195), alta con confirmación +
  recuperación de clave + borrado de cuenta probados en device contra el backend real
  **(pendiente: smoke test en device; el backend real ya responde y el AAB real está firmado).**

### Fase 2 — Build y test cerrado Android (semana 2-3, 4 h + 14 días de reloj)
- [ ] `./scripts/build-release.sh` con `.release.env` real → AAB firmado. **(AAB real de
      62.1MB generado y firmado con el upload key; falta el smoke test en device.)**
- [ ] Smoke test en tu teléfono con ese AAB exacto: alta → crear torneo → inscribirse →
      confirmar → ver el cambio en las dos cuentas.
- [ ] Subir a **test cerrado**, invitar 15 personas (no 12; si alguien se cae, el reloj
      reinicia). Grupo de WhatsApp con recordatorio diario.
- **Criterio:** 12+ testers opt-in durante 14 días corridos y app abierta a diario.

### Fase 3 — iOS (semanas 3-4, 8-10 h, en paralelo con el reloj)
- [ ] `com.tande.app` en App Store Connect; Apple Service ID + `.p8` para el provider
      Apple de Supabase; redirect URL ya declarada.
- [ ] `ios/Podfile` (se genera al primer build), `flutter_launcher_icons` ya tiene los assets.
- [ ] `PrivacyInfo.xcprivacy` + `ITSAppUsesNonExemptEncryption=false` + descripción de
      ubicación en español.
- [ ] `codemagic.yaml` en el repo: analyze → test → `build ipa` → subir a App Store Connect
      con API key. 500 min/mes cubren de sobra.
- [ ] TestFlight interno en tu iPhone: mismo smoke test que Android.
- **Criterio:** build en TestFlight, instalado y probado en device.

### Fase 4 — Producción y lanzamiento (semana 5-6, 4 h)
- [ ] Play: pedir acceso a producción (día 15) con números reales de testers y tests.
- [ ] Rollout escalonado 20% → 50% → 100%.
- [ ] iOS: enviar a revisión con cuenta demo y nota para el revisor explicando que el pago de
      la inscripción se coordina por WhatsApp fuera de la app (evita el malentendido de IAP).
- [ ] Responder cada review (las primeras 20 reviews mueven el ranking).
- **Criterio:** las dos apps públicas y sin crashes en Vitals la primera semana.

**Total: 46-60 h de trabajo propio + 14 días de espera inevitable de Google.** (Lo global suma
~10 h: filtro geográfico, moneda y ficha en inglés. El contacto y compartir suma ~8 h. Ninguno de
los dos suma dinero: sigue en US$ 679 el primer año.)

---

## 6. Plan de marketing

La regla del marketplace: **los organizadores son la oferta, los jugadores la demanda**. Una
lista vacía es una app muerta. Todo el marketing antes de tener 3 torneos activos es tirar plata.

Y con el alcance que definiste (mapa + contacto), el mecanismo de crecimiento es uno solo:
**compartir el evento**. El jugador que lo encuentra lo manda al grupo de su equipo — 8-16 personas
que ya tienen el problema — y ese link a la tienda es tu adquisición gratis. Por eso §4.10-c
(compartir) está en la fase 1 y no en "algún día": sin esa hoja de compartir, este plan de
marketing depende 100% de pósters y ads.

Y con publicación global hay una regla más: **el marketing es geográfico aunque la tienda no lo
sea**. La app está en 175 países; el esfuerzo va a **un metro por vez** hasta tener un playbook
que se pueda copiar (3 semanas por ciudad, §6.4). Sin densidad local, el mapa muestra vacío y el
usuario desinstala: es el mismo problema que tendrías en Montevideo, multiplicado por 175.

### 6.1 Antes de gastar un peso (fase 0 de marketing)
- [ ] **5 organizadores ancla del primer metro** (recomendado: Montevideo, por acceso directo)
      con "te armo el torneo, no pagás nada" (2-3 h cada uno, hacelo vos). Cada uno trae 8-16
      equipos = tu primera audiencia real.
- [ ] Un torneo **en curso** durante el lanzamiento: la app se muestra con datos vivos, no con
      una pantalla vacía.
- [ ] Capturas y feature graphic. Sin gráficos no hay publicación.

### 6.2 Canales, en orden de retorno esperado

| Canal | Qué hacer | Costo | Por qué |
|---|---|---|---|
| **WhatsApp** | Mensaje con el link del torneo en los grupos donde ya se coordinan los partidos. Pedirle a cada organizador ancla que lo mande a su grupo | $0 | Es donde el público objetivo vive. Acá se gana o se pierde |
| **Complejos y clubes** | Un póster A3 con QR por complejo. Hay **28 clubes de pádel registrados en Montevideo** (padelvs.com) y decenas de complejos de fútbol 5 | ~$U 1.500 impresión | Tráfico físico con intención altísima |
| **Instagram Reels** | 3 por semana, 15-20 s: "armás el torneo en 30 segundos", "así se anotan los equipos", "el cuadro se actualiza solo" (sólo cuando exista) | $0 | El fútbol 5 amateur se consume en Reels/TikTok |
| **Facebook grupos** | Grupos de "fútbol 5 Montevideo", "pádel UY", "busco equipo" | $0 | Sigue siendo el canal de coordinación de las ligas barriales |
| **Alianza con organizadores** | El organizador difunde porque le resuelve la organización; vos le das visibilidad en Explore (eso es una feature de Pro) | $0 | Crecimiento con incentivo alineado |
| **Paid ads** | **No antes** de tener retención medida y 3+ torneos activos. Después: US$ 3-5/día geo Montevideo | US$ 90-150/mes | Con producto vacío, el CPA se come cualquier ingreso |

### 6.3 Calendario de 90 días
- **Semanas 1-2:** reclutar 5 organizadores ancla del primer metro. Cero publicidad. Armar
  gráficos y fichas es/en.
- **Semanas 3-4:** test cerrado = primera comunidad (15 personas que ya son usuarios reales).
- **Semana 5:** lanzamiento Android **en todos los territorios** + Reels 1 ("así organicé mi
  torneo en 5 minutos") + pósters en el primer metro.
- **Semana 6:** lanzamiento iOS + Reels 2 + push a los grupos de WhatsApp de los anclas.
- **Semanas 7-8:** 10 organizadores activos. Primer pedido de feedback formal.
- **Semanas 9-12:** primer torneo con inscripción llena 100% desde la app. Ese es el caso de
  éxito que se convierte en el contenido del mes 4.

Ojo con la tentación de "ya que está global, pruebo en otro país": sin un metro que funcione,
el segundo es una distracción. El test de que el playbook está listo es concreto: 10
organizadores activos, 1 torneo lleno desde la app y alguien pidiéndote que abras su ciudad.

### 6.4 Playbook por ciudad (el activo real, y el que hace escalable lo global)

Lo que se repite en cada metro nuevo, en 3 semanas y sin código:

1. **Mapear la oferta:** complejos de fútbol 5 y clubes de pádel con liga propia. (En Montevideo:
   28 clubes de pádel registrados + decenas de complejos de f5.)
2. **Onboarding white-glove de 5 organizadores:** 2-3 h cada uno, vos, gratis.
3. **Un torneo en curso antes de cualquier publicidad.** El mapa con datos vivos convierte; el
   mapa vacío no.
4. **Póster con QR en cada complejo** (el complejo gana visibilidad en la app, no paga nada).
5. **3 Reels grabados en ese metro**, con nombres reales de canchas y barrios: la gente reconoce
   el lugar y baja.
6. **Medir 30 días:** organizadores activos, inscripciones por torneo, retención D7.

Si el paso 6 no da, no abras la ciudad siguiente: cambiá el playbook. Esto es lo que hace que
"global" sea una decisión de tienda y no una fantasía de crecimiento.

### 6.5 Métricas que importan (y hoy no podés medir)
Instalaciones · % que abre Explore con ubicación · **inscripciones por torneo** ·
ratio inscripción/confirmación · **organizadores activos por mes** (la métrica que decide si
esto vive) · retención D7/D30 · costo por organizador conseguido.
Sin analytics (§4.5) no vas a poder responder "¿funcionó el Reel?" — instalalo antes del lanzamiento.

### 6.6 Ficha corregida en español (para lo que la app hace hoy)

**Título:** `Tande - Torneos cerca tuyo` (29 caracteres, está bien).

**Descripción corta (79):**
`Inscribite a torneos amateur cerca tuyo. Organizá el tuyo y confirmá equipos.`

**Descripción larga (honesta):**
```
Tande es la app para encontrar y organizar torneos amateur cerca tuyo.

Para jugadores: mirá en el mapa los torneos de fútbol 5, fútbol 7, pádel, tenis y básquet
que se juegan cerca, filtrá por deporte y distancia, y anotate en segundos. Coordinás el pago
directo con el organizador por WhatsApp, sin comisiones ni pagos dentro de la app.

Para organizadores: creá el torneo con fecha, sede y cupo; recibí solicitudes de inscripción;
confirmá o rechazá equipos y avisales por WhatsApp con un toque. También podés sumar los
equipos que confirmaste en persona, para que el cupo siempre esté al día.

- Mapa y lista de torneos cerca tuyo
- Inscripción desde el celular, sin filas ni planillas
- Confirmación del organizador con aviso por WhatsApp
- Cupos actualizados en tiempo real
- Gratis para jugadores

Tu torneo empieza acá.
```
Cuando el cuadro exista, ahí sí: "el cuadro se arma solo y se actualiza con cada resultado"
pasa a ser el primer bullet.

**Sobre el español global:** Apple y Play dejan localizar `es-419` (LatAm neutro), `es-ES` y
`es-MX` por separado. El voseo de esta ficha es correcto para Uruguay/Argentina y suena
extranjero en México y España. Para la **ficha** conviene `es-419`; para la **app** el voseo es
una decisión aparte (cambiarlo toca ~60 claves del ARB y, si algún día se hace, se hace con
`es` neutro como locale base, no reescribiendo `es_UY`).

### 6.7 Ficha en inglés (locale `en` — obligatorio para publicar global)

**Title** (≤ 30): `Tande - Tournaments near you`

**Short description** (≤ 80):
`Find amateur tournaments near you, or organize yours and confirm teams.`

**Full description:**
```
Tande is the app to find and organize amateur tournaments near you.

For players: see football 5-a-side, football 7-a-side, padel, tennis and basketball
tournaments around you on the map, filter by sport and distance, and sign up in seconds.
You arrange payment directly with the organizer on WhatsApp — no fees, no payments inside
the app.

For organizers: create your tournament with date, venue and team limit; receive sign-up
requests; confirm or reject teams and notify them on WhatsApp in one tap. You can also add
the teams you confirmed in person so your open spots always match reality.

- Map and list of tournaments near you
- Sign-up from your phone — no spreadsheets, no group chat chaos
- Organizer confirmation with a WhatsApp notice
- Open spots always up to date
- Free for players

Your tournament starts here.
```

---

## 7. Costos de mantenimiento

### 7.1 Plata (valores en USD, fuentes en §10)

| Ítem | Año 1 | Año 2+ | Nota |
|---|---|---|---|
| Google Play Console | 25 (único) | 0 | pago único |
| Apple Developer Program | 99 | 99 | anual, obligatorio mientras la app esté publicada |
| Dominio propio | 15 | 15 | **obligatorio con Resend** (no se puede verificar un dominio que no tenés; además aloja la política/términos) |
| Supabase Pro | 300 (25/mes) | 300 | necesario: Free no tiene backups y limita los emails |
| **Resend** | **240 (20/mes)** | 240 | Free = 3.000/mes y **100/día**: el día de lanzamiento no alcanza. Pro = 50.000/mes |
| Crash + analytics (Sentry, Firebase) | 0 | 0 | free tiers suficientes |
| Builds iOS (Codemagic) | 0 | 0-120 | 500 min/mes gratis; a US$ 0,095/min si te pasás |
| Tiles de mapa (OpenFreeMap vectorial) | 0 | 0 | gratis, sin clave ni límite (donaciones); si crece, self-host o MapTiler |
| **Total caja** | **679** | **654-1.374** | |
| Marketing (opcional) | 0-1.200 | 0-1.200 | sólo después de validar |
| Contador (tratamiento de exportación de servicios) | 0-300 | 0-300 | única vez si es consulta puntual |

### 7.2 Tiempo (el costo real)

| Tarea | h/año |
|---|---|
| Soporte y bugs | 104 (2 h/sem) |
| Releases (2 tiendas × 4/año, con revisión) | 32 |
| Backend / infra / migraciones | 52 (1 h/sem) |
| Contenido y marketing | 78 (1,5 h/sem) |
| **Total** | **≈ 266 h/año ≈ 5 h/semana** |

Eso es exactamente tu presupuesto semanal para el emprendimiento. Es decir: **Tande consume
todo el tiempo disponible**. Si además querés construir el cuadro (2-3 semanas) y push
(1 semana), el mes 1 está copado antes de empezar.

### 7.3 Costos que aparecen recién cuando crece
- Supabase: >500 MB de base o >5 GB de egress → Pro/Team (25-599/mes).
- Tiles de mapa: hoy gratis (OpenFreeMap). Si el servicio se cae o cambia, self-hostear los
  estilos (Protomaps/tileserver) o pasar a MapTiler/Stadia (~25-50/mes).
- Alguien revisando reviews y soporte: hoy sos vos; es lo primero que se paga cuando hay ingresos.
- Impuestos: Apple/Google actúan como merchant of record y te pagan neto de su comisión. Lo que
  te pagan es exportación de servicios — **consultá a un contador** el tratamiento de IVA y
  pedí/entregá el W-8BEN. Los números de §8 son brutos menos comisión de tienda, sin impuestos.

---

## 8. Predicción de ganancias (con publicación global)

Precios propuestos: **US$ 4,99/mes** y **US$ 34,99/año** (empujar el anual: cobra un año y
elimina el churn por 12 meses). Comisión **15%** en las dos tiendas (Apple Small Business
Program y el tier de 15% de Play — hay que inscribirse, no es automático). Neto por suscriptor
con mix 60% mensual / 40% anual: **US$ 3,54/mes (US$ 42,44/año)**.

Precios por país: activá los tiers por poder de compra (Apple *alternate tiers*, Google PPP).
US$ 4,99 en Brasil es caro (≈ R$ 27) y en Suiza es barato; sin ajuste, la conversión cae donde
está el volumen.

### 8.1 Escenarios año 1 (sólo suscripción de organizador)

La unidad de medida global no es el país, es el **metro con organizadores activos**. Escenarios
con disponibilidad global desde el día 1 y GTM en un metro por vez (§6.4), **sin B2B** porque está
fuera de alcance:

| Escenario | Metros con tracción | Organizadores activos | Pagos (20%/15%) | Ingreso neto/mes | vs. infra (679/año) |
|---|---|---|---|---|---|
| A — 1 metro flojo | 1 | 25 | 5 | **US$ 18** | −535/año |
| B — 1-2 metros | 1-2 | 100 | 20 | **US$ 71** | +173/año |
| C — 5 metros | 5 | 250 | 38 | **US$ 135** | +941/año |
| D — no cobrar nada todavía | — | cualquiera | 0 | **US$ 0** | −679/año |

La columna de suscripciones crece **lento y lineal con el esfuerzo de venta**: cada organizador hay
que conseguirlo a mano y cada uno paga US$ 3,54 netos. Cinco metros y 250 organizadores es un año
de trabajo sostenido a 5-10 h/semana, no un resultado de lanzamiento.

**La fila D es la más probable y hay que mirarla de frente:** si decidís no cobrar hasta validar el
marketplace (lo que el propio `LAUNCH.md` §7 recomienda), el ingreso del año 1 es **cero** y el
costo es **US$ 679 + 266 horas**. Ese es el precio de averiguar si el marketplace funciona.

### 8.2 Puntos de equilibrio

| Qué tiene que cubrir | Suscriptores pagos necesarios |
|---|---|
| Infraestructura año 1 (US$ 679) | 16 |
| Infraestructura año 2 (US$ 654) | 15 |
| Infra + 266 h/año a US$ 15/h | 110 |
| Infra + 266 h/año a US$ 25/h | 173 |
| Infra + 266 h/año a US$ 40/h | 267 |

Con este alcance **no hay línea de ingresos que cubra el tiempo**: la suscripción sola no llega
ni a un cuarto de lo necesario ni en el escenario optimista. Decirlo claro: en el alcance actual,
Tande **no es un negocio, es una audiencia**. Está bien que sea eso en el año 1 — pero hay que
saberlo, porque cambia cómo se decide cada hora: se invierte en lo que consigue organizadores y
jugadores, no en lo que agrega features.

### 8.3 Qué haría que esto sí sea negocio (en orden, y todo con el alcance que ya definiste)

1. **El loop de compartir el evento (§4.10-c).** Es la pieza de código con mejor retorno de todo el
   plan: un jugador manda el torneo al grupo de su equipo y trae 8-16 personas que ya tienen el
   problema. Hace que el metro 2 cueste menos que el metro 1. Sin loop, el CAC lo pagás siempre vos
   y ningún número de esta sección mejora.
2. **Más metros, mismo producto.** Buenos Aires, Santiago, São Paulo, Madrid: el costo marginal es
   el playbook de 3 semanas (§6.4) y la ficha en pt-BR. Es la única forma de mover la aguja del
   ingreso sin agregar producto.
3. **Cuando el alcance crezca, la línea que paga es B2B** (clubes, complejos, ligas: US$ 50-100/mes
   por su espacio de torneos). Con 8 clubes se cubre el tiempo a US$ 25/h, contra 173 suscriptores
   individuales. Hoy está fuera de alcance por decisión tuya — no lo construyas, pero no lo olvides:
   es la respuesta a "¿y cómo se sostiene esto?".
4. **Publicidad local de complejos y marcas deportivas** (un complejo paga por aparecer destacado
   en el mapa). Es compatible con "gratis para todos", se factura fuera de la tienda y no toca el
   flujo de pagos. Necesita volumen para venderse: año 2 como mínimo.
5. **Suscripción de organizador**: como está, es más un filtro de calidad (organizadores que
   repiten) que una fuente de ingreso. Dejala si querés, no la defiendas como el modelo.

Lo que no cambiaría nada: subir el precio. Con 20 pagos, duplicarlo te deja en US$ 147/mes y
probablemente te baja la conversión. El problema es cuántos organizadores tenés, no cuánto cobrás.

---

## 9. Qué NO construir todavía

**Fuera de alcance por decisión de producto (26/10/2026), no por falta de tiempo.** Si alguna de
estas aparece como "es rapidito", la respuesta es que cambia a qué se dedica la app:

- **Cuadros, llaves, fixtures, resultados, posiciones y estadísticas.** Es otra app (la que la
  ficha prometía). Con el alcance actual, "Tande" es el nombre de un marketplace de eventos.
- **Clubes / B2B / white label.** Es la línea que paga el tiempo (§8.3-3), pero no es el producto
  de esta etapa. Si algún día entra, entra como oferta separada, no como feature de la app.
- **Notificaciones push.** Fuera de alcance, aunque sea la causa de que un pedido de inscripción
  dependa de que el organizador abra la app. Es la primera cosa a reconsiderar en la v2.
- **Chat interno.** Doble motivo: está fuera de alcance y agrega moderación, reportes y
  responsabilidad por contenido de terceros.

Y las que ya estaban fuera por costo/beneficio:

- **Pagos dentro de la app** (retiene equipos, cobra comisión). Suma obligaciones de Play
  Billing/StoreKit, disputas, reembolsos y responsabilidad por plata de terceros. En Uruguay,
  además, rails de pago propios.
- **Chat interno.** Moderación, reportes, bloqueo, y de golpe sos responsable de contenido
  (y de menores). WhatsApp ya resuelve esto y es donde están.
- **Ranking global / gamificación / puntos.** Necesita masa crítica; con 30 torneos un ranking
  es un cuadro vacío.
- **Web pública con SEO.** Es la jugada correcta para el año 2 (torneos indexados en Google),
  pero hoy no hay torneos que indexar.
- **iPad / tablet layout, watch, widgets.** Cero retorno en la etapa actual.
- **Cuadro complejo (ligas + playoffs + ida y vuelta + tercer puesto).** Si construís el cuadro,
  empezá por eliminación simple con llaves de 4/8/16 y listo. El 90% de los torneos amateur es eso.
- **Abrir 5 mercados a la vez "porque ya está global".** La disponibilidad es global; el esfuerzo
  no. Un metro validado vale más que 20 listings con el mapa vacío, y cada uno consume soporte
  en otro idioma y otro huso horario.
- **Traducir la app a 10 idiomas.** es + en cubren la mayor parte del mercado de fútbol/pádel
  amateur. pt-BR es el único siguiente con justificación de tamaño. Las traducciones se hacen con
  usuarios, no antes.
- **Venta de entradas/pagos dentro de la app.** Sigue siendo el error más caro posible: cuando
  hay plata de terceros de por medio cambian los términos, la responsabilidad y el soporte.

---

## 10. Anexo

### 10.1 Fuentes de los números externos
- Apple Developer Program US$ 99/año — https://developer.apple.com/programs/whats-included/
- Apple Small Business Program (15% bajo US$ 1M) — https://developer.apple.com/app-store/small-business-program/
- Google Play: US$ 25 pago único — https://support.google.com/googleplay/android-developer/answer/112622
- Test cerrado 12 testers × 14 días (cuentas personales post 13/11/2023) — https://support.google.com/googleplay/android-developer/answer/14151465
- Supabase planes y pausa de proyectos Free — https://supabase.com/pricing · https://supabase.com/docs/guides/platform/free-project-pausing
- Codemagic: 500 min/mes gratis, Mac mini M2 US$ 0,095/min — https://codemagic.io/pricing/
- Uruguay: 3,15 M de usuarios de internet, 91% de hogares con acceso, 99% se conecta desde el
  móvil (ICEX e-País 2025) — https://www.icex.es/content/dam/icex/centros/uruguay/documentos/2025/resumen-ejecutivo-informe-e-pais-comercio-electronico-uruguay-2025.pdf
- Resend: SMTP `smtp.resend.com`, puerto 465, usuario `resend` — https://resend.com/docs/send-with-supabase-smtp
- Resend precios: Free 3.000/mes, Pro US$ 20/mes (50.000) — https://resend.com/pricing
- Resend límites de cuenta (free: 100 emails/día) — https://resend.com/docs/knowledge-base/resend-sending-limits
- Supabase: SMTP propio y rate limit de emails (30/h por defecto al habilitarlo) —
  https://supabase.com/docs/guides/auth/auth-smtp · https://supabase.com/docs/guides/auth/rate-limits
- Pádel: 28 clubes registrados en Montevideo — https://padelvs.com/padel/montevideo
- Cuota iOS vs Android en Uruguay: **consultar el número del mes** en
  https://gs.statcounter.com/os-market-share/mobile/uruguay — no lo afirmo acá porque cambia.

**No verificado y por eso no lo uso:** porcentaje exacto de iOS en UY; tasa de conversión de
organizadores a pago (no hay dato público de este nicho — los 20-28% de §8 son supuestos, están
etiquetados como tales); precio promedio de inscripción a un torneo amateur en Montevideo.

### 10.2 Re-verificación (copiar y pegar)
```bash
cd ~/Development/apps/amateur_tournaments
flutter analyze
flutter test
grep -rn "cuadro\|llave\|partido\|resultado" lib || echo "0: no hay cuadros ni resultados"
grep -rn "deleteAccount" lib || echo "0: no hay borrado de cuenta"
grep -rn "firebase\|sentry\|analytics" lib pubspec.yaml || echo "0: sin push/analytics/crash"
ls ios/Podfile 2>/dev/null || echo "0: iOS nunca compilado"
grep -c DEVELOPMENT_TEAM ios/Runner.xcodeproj/project.pbxproj
find store -type f
grep -n "EMAIL_DE_CONTACTO" store/*.md
# global + emails (hoy los tres dan 0 y son bloqueantes)
grep -rn "resetPassword\|forgotPassword" lib || echo "0: no hay recuperar contraseña"
grep -rn "emailRedirectTo" lib || echo "0: el link de confirmacion no vuelve a la app"
grep -n "limit(\|range(" lib/data/repositories/supabase/supabase_tournament_repository.dart || echo "0: sin paginacion (tope 1000 filas de PostgREST)"
grep -n "currency" lib/models/tournament_model.dart || echo "0: el modelo no tiene moneda (format.dart la hardcodea a $)"
# el corazon del producto: contacto y compartir
grep -rn "openDialer\|openEmail" lib | grep -v "core/utils/contact.dart" || echo "0: Llamar/SMS/Email definidos y nunca usados"
grep -rn "share_plus\|Share\.share" lib pubspec.yaml || echo "0: no se puede compartir un evento"
grep -n "canBeContacted" lib/features/tournament/tournament_detail_screen.dart
```

### 10.3 Orden de ejecución si tenés 10 horas esta semana
1. Crear las dos cuentas de developer (hoy: la verificación tarda días).
2. Ficha honesta es/en + privacidad con email y URL (3 h). **Con el alcance confirmado esto ya no
   depende de ninguna decisión: la ficha se reescribe y listo.**
3. **Compartir el evento + exigir teléfono antes de publicar** (§4.10 a y c, 5 h): es lo que hace
   que el marketplace tenga loop y que ningún torneo quede sin forma de contacto.
4. Anon key en `.release.env` (5 min).

La semana siguiente, sin excepción: el fallback de contacto (§4.10-b), recuperar contraseña (§4.4),
el bug de registro con `emailRedirectTo` (§4.1) y borrado de cuenta (§3.2). Recién después el
filtro geográfico con paginación (§4.8), que sólo importa cuando hay más de 1000 torneos — o sea,
no antes de salir de un metro.

---

## 11. Nombres e identidad visual

### 11.0 Corrección de método (importante)

En la primera versión de esta sección verifiqué disponibilidad de dominios `.app` con el RDAP de
Google Registry. **Ese endpoint devuelve 404 hasta para dominios registrados** (probado con
`cash.app`), así que las conclusiones de `.app` de esa versión no valían. Lo que sí es confiable:

- `.com` → RDAP de Verisign (`https://rdap.verisign.com/com/v1/domain/<dominio>`): 200 = registrado,
  404 = libre. Control: `google.com` → 200.
- `.app` → no hay RDAP usable; la señal es DNS (`getent hosts <dominio>.app`): si resuelve, está
  tomado. Si no resuelve, **puede** estar libre o registrado sin configurar: confirmar en el
  registrador antes de decidir.

### 11.1 Criterios (los tuyos, en orden)

1. **Marca, no función**: el nombre no puede describir una pantalla, porque en 6 meses la app va a
   tener otras. Tiene que ser un contenedor.
2. **Llamativo y decible**: se tiene que poder dictar por audio de WhatsApp sin deletrear.
3. **Lugar para crecer**: equipos, chat, estadísticas, clubes, ranking, pagos — todo tiene que caber
   adentro del nombre sin que suene raro.
4. **ASO**: la palabra clave no va en el nombre, va pegada: `Marca — torneos` (≤30 caracteres).
   Ese es el patrón que resuelve "marca linda" + "que me encuentren".
5. Dominio y tiendas libres, verificado.

### 11.2 Lo verificado sobre dominios (método controlado)

Chequeé **~120 dominios**. Métodos: RDAP de Verisign para `.com` (control `google.com` → 200),
rdap.org para `.app` y `.club` (controles `cash.app` y `google.club` → 200; cadena al azar → 404).

**Resultado: ningún nombre de una palabra, pegadizo y pronunciable, tiene `.com` ni `.app` libre.**
Ni los del rubro, ni los inventados cortos (golvo, kanvo, balvo, piklo, ludra, juglo), ni los
patrones que suelen quedar libres (`get<algo>.com`, `<algo>hq.com`). Los `.com` de 4-6 letras son un
activo financiero y están registrados en bloque.

**Donde sí hay lugar es en `.club`** (y en nombres compuestos raros). Libres, verificados:

```
nivel.club     juego.club     junte.club     garra.club     grada.club     findehq.com
```

Y la regla que ya está en 11.3: **el nombre de la app no tiene que ser el dominio.**

### 11.3 Candidatos sin nada de fútbol (una palabra, multi-deporte)

| Nombre | Lectura | Por qué sirve para cualquier deporte | Dominio | Colisiones |
|---|---|---|---|---|
| **Nivel** | NI-vel, igual en es/en/fr/it (pt: *nível*) | Las categorías por nivel existen en pádel, tenis, básquet y fútbol. Además resuelve el problema real del amateur: anotarse en la categoría equivocada | `nivel.club` **libre** | una app de nivel de burbuja ("Nivel") en Play; el sufijo del título lo resuelve |
| **Juego** | JUE-go | La palabra más neutra que existe: sirve para tenis, pádel y ping-pong | `juego.club` **libre** | muy genérica (marca débil) y "juego" roza el azar |
| **Junte** | JUN-te | "Un junte para jugar" — la juntada deportiva, sin deporte fijo | `junte.club` **libre** | regional (UY/AR), cero fuera del Río de la Plata |
| **Garra** | GA-rra | Actitud deportiva, no un deporte | `garra.club` **libre** | en LatAm suena a fútbol ("garra charrúa") |
| Grada | GRA-da | Las gradas de cualquier cancha | `grada.club` **libre** | se asocia a estadio de fútbol |
| Pulso · Reto · Tribu · Zona · Plan · Finde | — | buenos fonéticamente | `.com`/`.app` tomados; `pulso.club`, `reto.club`, `tribu.club`, `zona.club` también | **Pulso**: 4 apps (fitness, salud, pulso de fuerza). **Reto**: 4 apps de retos fitness. **Tribu**: 2 apps (una de Bpifrance) |

**Recomendación: Nivel.** Es la única que cumple las cuatro cosas: una palabra, se lee igual en
cinco idiomas, no huele a fútbol y tiene dominio libre. Y tiene un argumento de producto: en el
amateur el problema número uno es el nivel — quien se anota en la categoría equivocada no vuelve.
Ojo: para que el nombre sea verdad hay que **agregar un campo de nivel al torneo** (columna
`level text`, selector en el formulario y filtro en Explore). Son 3-4 h y convierte el nombre en una
función que la gente usa.

Alternativa si preferís máxima neutralidad aunque sea más genérica: **Juego**. Si querés algo con
más pulso local y te importa menos lo global: **Junte**.

### 11.3b Nombres inventados (una palabra, sin significado, multi-deporte)

Probé ~40 invenciones de 5-7 letras con fonética paneuropea (sílabas abiertas, sólo `a e i o u`,
sin `j z x w y`, sin dígrafos) y a los finalistas los busqué además como empresa y como app.

**Lo primero, el dato duro:** el `.com` de cualquier invención corta y pronunciable también está
tomado. Veintidós candidatos probados (kalvo, karvo, talvo, nelvo, selvo, velmo, kavio, tovio,
sonva, pilvo, palvo, silvo, kande, tande, nande, pande, kalde, kanto, bilvo, kilvo, kova, velto)
y veintidós `.com` registrados. Igual los de tres sílabas (kavelo, tavilo, navelo, kavilo, tumivo,
kantivo, velmora, palvera, sonvira). **El dominio no se consigue; se elige el TLD.**

**Descartados por colisión real** (no por sonar mal, por estar en uso):

| Nombre | Quién lo usa |
|---|---|
| Talvo | `talvo.eu` (app de finanzas) y `gettalvo.co` (afirmaciones) |
| Kavio | `getkavio.app` (social scheduling) y `kavioapp.com` |
| Vanto | `usevanto.com` (CRM en Brasil) y `vanto.app` |
| Kelto | Kelto App en el App Store (`id1495098696`) |
| Velto | `velto.at` (estudio de apps) y VELTO APP |
| Tarvo | `tarvoai.com` y `tarvo.health` |
| Pilvo | `pilvo.com.au` (consultora de software, Australia) |

**El que queda limpio: TANDE.**

| | |
|---|---|
| Lectura | TAN-de, igual en es, en, pt, fr, it y de (`t a n d e` no tiene una sola letra ambigua) |
| Significado | ninguno en los idiomas grandes (apellido noruego, nada más) |
| Colisiones | **0 resultados** en Play, App Store y búsqueda web como empresa |
| Dominio | `tande.club` **libre** · `tande.app` tomado · confirmar `tande.uy` / `tande.com.uy` en el registrador |
| Espacio para crecer | es una marca, no una función: no hay nada que se le quede chico |

Segundo: **PILVO**, que tiene `pilvo.app` **y** `pilvo.club` libres (los dos), pero existe
`pilvo.com.au`. Si te importa más el dominio que la colisión lejana, Pilvo es la opción.

**Lo que cuesta un nombre inventado:** no dice qué hace la app, así que el significado lo carga el
subtítulo. `Tande — torneos y pádel cerca tuyo` en la ficha hace ese trabajo, y en la boca de la
gente queda "bajate Tande". Es el mismo trato que hicieron Strava, Vinted o Canva.

Lockups ya armados con la tipografía real del proyecto (Plus Jakarta Sans ExtraBold):

```
store/logo-concepts/tande-lockup.png     (icono pin+play + TANDE)
store/logo-concepts/pilvo-lockup.png     (icono pin+play + PILVO)
store/logo-concepts/comparacion-nombres.png
```

### 11.5 Icono: nada de pelota

Con un producto multi-deporte, el icono tiene que hablar de **eventos cerca tuyo**, no de fútbol.
Probé cuatro y los miré a 48 px reales:

| Concepto | Qué dice | A 48 px | Veredicto |
|---|---|---|---|
| **Pin con triángulo de play** | "eventos para jugar, acá cerca" | se lee perfecto | **recomendado** — `n2-pin-play.svg` |
| Calendario + pin | "evento + ubicación", lo más literal | se lee, pero el calendario es más ruidoso | alternativa: `n4-calendario-pin.svg` |
| Baliza con ondas | suena a WiFi/señal, no a deporte | se lee bien pero es frío | descartado: `n1-baliza.svg` |
| Dos chevrons enfrentados | se lee como "><" o como cerrar | confuso | descartado: `n3-versus.svg` |

El pin con play funciona para pádel, tenis, básquet o fútbol porque no dibuja ningún deporte: dice
"hay algo para jugar en este lugar". Y es el que mejor sobrevive a tamaño chico, que es la única
métrica que importa en un ícono de app.

Para aplicar: reemplazar `assets/icon.png` e `assets/icon_fg.png` y correr
`dart run flutter_launcher_icons` + `dart run flutter_native_splash:create`.

### 11.6 Antes de decidir

1. Comprar `tande.club` (o el dominio elegido) el mismo día que decidas, y confirmar en el
   registrador `tande.uy` y `tande.com.uy`.
2. Búsqueda de marca en INPI (UY), USPTO (EE.UU.) y EUIPO (UE), clases 9 y 41: gratis, 20 minutos.
3. Decí el nombre en voz alta a tres personas de países distintos y pediles que lo escriban.
4. Si elegís Nivel, agregá el campo de nivel al torneo antes de publicar (el nombre tiene que ser
   verdad desde el día uno).
5. Recién ahí: renombrar label, display name, ficha y bundle id (todavía es gratis: no hay upload).

### 11.7 Decisión: Tande (26/10/2026) — qué se cambió en el repo

Cerrado el nombre: **Tande**, una palabra inventada, sin significado en ningún idioma, sin
colisiones en Play/App Store y con `tande.club` libre. El logo es el pin con el play recortado:
sirve para pádel, tenis o básquet porque no dibuja ningún deporte.

Qué quedó hecho en el código y la configuración:

| Pieza | Antes | Ahora |
|---|---|---|
| Paquete Dart e imports | `package:bracket/` (301 imports en 61 archivos) | `package:tande/` |
| Nombre visible / `AppConstants.appName` | Bracket | **Tande** (y el login usa la constante en vez del literal) |
| applicationId / bundle id | `com.bracket.torneos` | **`com.tande.app`** (Android namespace + `MainActivity` movida a `com/tande/app/`, iOS en las 4 configuraciones + RunnerTests) |
| Product ids de Play Billing | `bracket_pro_*` | **`tande_pro_*`** (todavía no existen en Console: cambio gratis) |
| Copy de la app | "Unite a Bracket", "Bracket Pro" | "Unite a Tande", "Tande Pro" (ARB es/en + `gen-l10n`) |
| Iconos | llave/cuadro heredado | pin + play, adaptive foreground al 66%, monocromo Android 13+, splash con el mismo campo `#0F3B2A` |
| Ficha de tienda | prometía cuadros, resultados y notificaciones | reescrita: sólo mapa, inscripción y contacto por WhatsApp, en es y en |
| Docs | `Bracket` en README/LAUNCH/design/política y términos | `Tande`, bundle id actualizado |

**Lo que no se tocó, a propósito:** el esquema de deep link del OAuth sigue siendo
`io.supabase.amateurtournaments://login-callback`. No tiene relación con el nombre y ya está
declarado en el manifest, el Info.plist y (eventualmente) el dashboard de Supabase; cambiarlo
obliga a tocar los tres lados a la vez. Se puede renombrar a `io.supabase.tande` en el mismo
momento en que se configuren los providers de Google y Apple.

**Verificación de esta tanda:** `flutter analyze` limpio · **154/154 tests** · iconos y splash
regenerados para Android (incluye monocromo) e iOS · `grep -ri bracket` sin coincidencias fuera
de las menciones históricas de esta documentación.

### 11.8 Búsqueda de marca de "Tande" (26/10/2026)

Hecha por mí, no pendiente. Fuente: **TMview** (`tmdn.org`), el buscador de EUIPO que indexa
USPTO, EUIPO, DNPI Uruguay y ~70 oficinas. Consulta por API con criterio de **palabra** y de
**contiene**, filtrando por oficina. Control de cobertura: la misma consulta con "conaprole" y
"antel" devuelve marcas de **UY**, así que la ausencia de Tande en Uruguay es un dato, no un
hueco de la herramienta.

| Oficina | Marcas "TANDE" | Detalle | Riesgo para la app |
|---|---|---|---|
| **UY** (DNPI) | **0** | — | **ninguno** |
| **AR / CL / PY / ES** | **0** | — | ninguno |
| **WO** (OMPI) | **0** | sin registro internacional | ninguno |
| **EM** (EUIPO) | 1 | "TandE", clase 12, **expirada** | ninguno |
| **US** (USPTO) | 3 | clase 43 registrada (restaurante), clase 12 terminada, clase 45 (Tande Law Group) | **ninguno en clases 9/41/42** |
| **MX** | 2 | clases 35 y 37 | ninguno |
| **BR** | 6 | **una viva en clase 41** (Alexandre Ramos Samuel) + "Projeto Léa Tande" clase 41 | **medio si algún día entra a Brasil** |

**El hallazgo que un buscador exacto se pierde: TANDEM.** En EE.UU. hay muchas marcas TANDEM
vivas justo en las clases que importan: clase 9/41/42 (Tandem Diabetes Care), clase 42 (Passport
Online, CoNetrix, Tandem LLC), clase 41 en trámite (MTH Solutions), clase 38/41/44 (Tandem CAT).
Como "Tande" es un truncamiento de "Tandem", un examinador podría citarlas por riesgo de
confusión **si se intenta registrar la marca**, aunque para usar el nombre en una app el riesgo
práctico es bajo: las tiendas no hacen clearance y los titulares están en mercados distintos
(diabetes, software educativo, diarios, catálogos).

**Veredicto: Tande se puede usar.** Sin obstáculos en Uruguay, Argentina, Chile, Paraguay, España
ni en el registro internacional, y sin marcas exactas en las clases de la app en EE.UU. ni en la
UE (la de EUIPO está expirada).

Acciones que se desprenden:

- **Usar** el nombre: sin riesgo relevante en el mercado inicial ni en los que siguen.
- **No gastar** todavía en registrar la marca en EE.UU.: si algún día se hace, esperar una cita
  de TANDEM y presupuesto para responderla.
- **Brasil**: si entra en el plan, o se resuelve la convivencia con el titular de la clase 41 o se
  elige otro nombre para ese mercado.
- **Certeza legal en Uruguay**: la búsqueda que hice es de registros; para un dictamen está la
  "Búsqueda de antecedentes fonéticos de marcas" del MIEM
  (https://www.gub.uy/tramites/busqueda-antecedentes-foneticos-marcas). Recién vale la pena
  cuando haya ingresos, no antes de publicar.

Reproducible: `POST https://www.tmdn.org/tmview/api/search/results` con
`{"page":"1","pageSize":"50","criteria":"W","basicSearch":"tande","offices":["UY"]}`
y cabeceras `Origin`/`Referer` de tmdn.org. Sin ellas la API responde vacío.

---

## 12. Tande Pro: las tres features y el recorte del paywall (26/10/2026)

Implementado en este repo, con tests y verificado contra Postgres real.

### 12.1 Lo que existe ahora

| Feature | Dónde | Cómo se usa | Gate |
|---|---|---|---|
| **Duplicar torneo** | `EventFormScreen(duplicateOfId:)`, ruta `/organize/duplicate/:id`, ítem en el menú ⋮ del evento | Abre el alta pre-cargada con el mismo torneo, fechas +7 días y sin banner; el organizador ajusta y publica | Pro |
| **Exportar inscripciones a CSV** | `lib/core/utils/csv_export.dart`, botón en el AppBar del evento | Genera el CSV (UTF-8 con BOM, CRLF, RFC 4180) y abre la hoja de compartir: WhatsApp, Drive, mail, Excel | Pro |
| **Lista de espera automática** | `InscriptionStatus.waitlisted`, `create(waitlist: true)`, `supabase/migrations/0017_waitlist.sql` | Con el torneo lleno el jugador se anota en la espera; cuando un cupo confirmado se libera, el más antiguo se promueve solo | **Libre** |

Por qué la lista de espera no es Pro: el entitlement vive en el cliente (`isPro` desde Play), así
que no se puede gatear por el plan **del organizador** desde el teléfono del jugador. Gatearla en
el teléfono del jugador sería cobrarle a quien no compra. Queda libre hasta que exista
`profiles.pro_until` con verificación server-side; ahí es una línea.

### 12.2 El paywall, recortado a la verdad

Antes: 5 bullets, 1 verdadero (torneos ilimitados) y cuatro inventados (PDF/CSV, listas de espera,
estadísticas, destacado en Explorar). Ahora:

1. Torneos activos ilimitados
2. Exportar inscripciones a CSV (planilla lista para Excel)

Los bullets 3-5 se borraron del ARB (`proBenefit3/4/5`), no se ocultaron. Regla que queda escrita
en el código: **un bullet entra al paywall en el mismo commit que la feature**.

### 12.3 Verificación

- `flutter analyze` limpio · **tests: 154/154** (14 nuevos en `test/pro_features_test.dart`:
  CSV, nombre de archivo, lista de espera en el mock y dos flujos de UI).
- **Migración 0007 ejecutada contra Postgres 17 real** (contenedor descartable), no sólo escrita:
  1. cancelar el confirmado promueve al primero de la espera y `confirmed_at` queda seteado; el
     torneo sigue `full`;
  2. con el torneo `closed`, no promueve (decisión explícita del organizador);
  3. promueve al más antiguo y deja al otro en la fila.
- Las migraciones `0001` a `0007` corren en orden sin errores en un Postgres limpio: era el
  ítem "❓ unconfirmed" del checklist de LAUNCH.

### 12.4 Lo que todavía falta para que Pro sea un producto

- `profiles.pro_until` + verificación server-side del `purchaseToken` (§4.2): sin eso, el
  entitlement no viaja entre dispositivos y el fail-open deja pasar a todos si Play falla.
- Decidir el precio y crear los productos en Console (`tande_pro_monthly` / `tande_pro_yearly`):
  crearlos **enciende** el gate para todos los usuarios sin entitlement.
- El límite libre quedó en **2** (`freeActiveTournaments = 2`): una liga de sábado y una copa de
  domingo en paralelo es el caso normal, y bloquear el segundo torneo se lee como extorsión.
  Pro vende "sin límite + CSV", no "el segundo".
