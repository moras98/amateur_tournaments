# Smoke test de release — Tande

Prueba corta (30–45 min) contra **Supabase real**, con el AAB que se va a subir.
No reemplaza los tests automáticos: verifica lo que los mocks no pueden ver
(auth, RLS, storage, mapas, WhatsApp real).

## Antes de empezar

- [ ] Instalar el AAB exacto que se va a publicar (`build/app/outputs/bundle/release/app-release.aab`).
- [ ] Confirmar que `.release.env` tenía `SUPABASE_URL` y `SUPABASE_ANON_KEY` reales al compilar.
- [ ] Tener **dos cuentas**: una de organizador y una de jugador (emails distintos).
- [ ] Ubicación del teléfono activada y con buena señal.
- [ ] Anotar hora y versión (`1.0.0+1`) al empezar.

## 1. Arranque y cuenta

- [ ] La app abre sin pantalla en blanco ni crash; el mapa carga tiles reales.
- [ ] Registro con email nuevo: rechaza menores de 18 y acepta una fecha válida.
- [ ] El perfil queda completo (nombre, fecha, género, teléfono, deportes).
- [ ] Cerrar sesión y volver a entrar con la misma cuenta.
- [ ] “Olvidé mi contraseña” envía el mail (solo si SMTP está configurado).
- [ ] En builds de tienda **no** aparecen botones de Google/Apple si `ENABLE_OAUTH=false`.

## 2. Explorar (jugador)

- [ ] El mapa muestra los torneos sembrados y el punto azul de ubicación.
- [ ] Cambiar a lista y verificar distancia, precio, cupos y estado.
- [ ] Filtros por deporte, distancia y “solo abiertos” cambian los resultados.
- [ ] Búsqueda por título, sede y ciudad devuelve lo esperado.
- [ ] Abrir un detalle: fecha, sede, costo, premios, organizador y mapa.
- [ ] Compartir el torneo por WhatsApp abre el mensaje correcto.
- [ ] Contactar al organizador abre WhatsApp/Instagram/Telegram/link según corresponda.

## 3. Inscripción (jugador)

- [ ] Inscribirse a un torneo abierto: queda **Pendiente** en “Mis inscripciones”.
- [ ] Si el torneo está lleno, la app ofrece **lista de espera** y queda `waitlisted`.
- [ ] Cancelar una inscripción propia libera el cupo.
- [ ] Volver a entrar: la inscripción sigue visible con el estado correcto.

## 4. Organizador

- [ ] Crear un torneo con banner, fecha, sede, cupo y moneda; se publica.
- [ ] El torneo nuevo aparece en Explorar para la otra cuenta.
- [ ] Editar el torneo y verificar que el cambio se ve al recargar.
- [ ] Duplicar un torneo genera una copia editable.
- [ ] Confirmar una solicitud: el jugador ve el estado **Confirmada**.
- [ ] Rechazar una solicitud: el jugador ve el estado **Rechazada**.
- [ ] “Fuera de la app” suma equipos y el cupo mostrado baja.
- [ ] Cerrar y reabrir inscripciones cambia el estado visible.
- [ ] Eliminar un torneo de prueba lo saca de Explorar y de “Mis inscripciones”.

## 5. Moderación / UGC

- [ ] Reportar un torneo con motivo y detalle muestra confirmación.
- [ ] En Supabase aparece una fila en `public.reports` con `reporter_id`, `tournament_id`, `reported_user_id` y `reason`.
- [ ] Bloquear al organizador oculta sus torneos de Explorar.
- [ ] Reiniciar la app: el bloqueo persiste.
- [ ] Desbloquear desde Perfil → Organizadores bloqueados restaura sus torneos.

## 6. Perfil y ajustes

- [ ] Editar perfil, cambiar deportes y guardar; se refleja al volver.
- [ ] Los links de Privacidad, Términos y Eliminar cuenta abren las páginas públicas.
- [ ] “Escribinos” abre el mail de soporte.
- [ ] En Android, la entrada de Tande Pro existe; en iOS no aparece si no hay productos.
- [ ] Eliminar cuenta **solo con la cuenta de prueba**: borra perfil, torneos e inscripciones.

## 7. Notificaciones y estabilidad

- [ ] Con la app abierta, una nueva solicitud actualiza el badge de Organizar.
- [ ] Sin `google-services.json`, la app no crashea al abrir ni al pedir permisos.
- [ ] Rotar el teléfono, cambiar a modo oscuro y volver: no hay overflow ni crash.
- [ ] Probar con texto del sistema al 200%: las pantallas principales siguen usables.

## Verificación en Supabase

Ejecutar en el SQL Editor (service role) después de la prueba:

```sql
-- Torneos creados por el organizador de prueba
select id, title, status, total_teams, manual_confirmed, start_time
from public.tournaments
order by created_at desc
limit 10;

-- Inscripciones y estados
select i.id, t.title, i.status, i.team_name, i.created_at
from public.inscriptions i
join public.tournaments t on t.id = i.tournament_id
order by i.created_at desc
limit 20;

-- Reportes enviados desde la app
select id, tournament_id, reported_user_id, reason, status, created_at
from public.reports
order by created_at desc
limit 10;
```

- [ ] Los reportes tienen `status = 'open'` y datos completos.
- [ ] No quedan torneos/inscripciones de prueba que no quieras mostrar a los testers.

## Resultado

| Campo | Valor |
|---|---|
| Fecha / hora | |
| Versión | 1.0.0+1 |
| Dispositivo / Android | |
| Falló algo | sí / no |
| Detalle | |
