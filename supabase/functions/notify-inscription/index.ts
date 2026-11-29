// Supabase Edge Function: notify-inscription
//
// Recibe el webhook de `public.inscriptions` (migración 0016) y manda un push
// al destinatario:
//
//   status pending / waitlisted  → al organizador del torneo
//   status confirmed / rejected  → al jugador de la inscripción
//
// iOS va directo a APNs (sin Firebase); Android va a FCM HTTP v1. Las claves
// salen de secrets de Supabase (ver docs/NOTIFICATIONS.md). Si una plataforma
// no está configurada se saltea: la función nunca falla por eso.
//
// Deploy:
//   supabase functions deploy notify-inscription --no-verify-jwt
//
// Secrets:
//   PUSH_WEBHOOK_SECRET, APNS_KEY_ID, APNS_TEAM_ID, APNS_PRIVATE_KEY,
//   APNS_BUNDLE_ID (default com.tande.app), APNS_ENVIRONMENT (production|sandbox),
//   FCM_SERVICE_ACCOUNT (JSON del service account).

const encoder = new TextEncoder();

type InscriptionRow = {
  id: string;
  tournament_id: string;
  player_id: string;
  status: string;
};

type WebhookPayload = {
  type?: "INSERT" | "UPDATE" | "DELETE";
  record?: InscriptionRow;
  old_record?: InscriptionRow | null;
};

type DeviceToken = {
  id: string;
  token: string;
  platform: "ios" | "android";
  locale: "es" | "en";
};

type Message = { title: string; body: string; route: string };

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const WEBHOOK_SECRET = Deno.env.get("PUSH_WEBHOOK_SECRET") ?? "";

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

function restPath(path: string): string {
  return `${SUPABASE_URL}/rest/v1/${path}`;
}

async function rest<T>(path: string): Promise<T> {
  const response = await fetch(restPath(path), {
    headers: {
      apikey: SERVICE_KEY,
      Authorization: `Bearer ${SERVICE_KEY}`,
    },
  });
  if (!response.ok) {
    throw new Error(`REST ${path} → ${response.status}`);
  }
  return (await response.json()) as T;
}

async function deleteToken(id: string): Promise<void> {
  await fetch(restPath(`device_tokens?id=eq.${id}`), {
    method: "DELETE",
    headers: {
      apikey: SERVICE_KEY,
      Authorization: `Bearer ${SERVICE_KEY}`,
    },
  });
}

// --- Textos ---------------------------------------------------------------

function copy(
  locale: "es" | "en",
  status: string,
  title: string,
  route: string,
): Message {
  const event = title || (locale === "en" ? "your event" : "tu torneo");
  if (locale === "en") {
    switch (status) {
      case "pending":
        return {
          title: "New sign-up request",
          body: `Someone wants to join ${event}.`,
          route,
        };
      case "waitlisted":
        return {
          title: "New sign-up request",
          body: `Someone joined the waitlist for ${event}.`,
          route,
        };
      case "confirmed":
        return {
          title: "Sign-up confirmed",
          body: `Your spot in ${event} is confirmed.`,
          route,
        };
      default:
        return {
          title: "Request declined",
          body: `The organizer of ${event} didn't accept your request.`,
          route,
        };
    }
  }
  switch (status) {
    case "pending":
      return {
        title: "Nueva solicitud",
        body: `Alguien quiere anotarse en ${event}.`,
        route,
      };
    case "waitlisted":
      return {
        title: "Nueva solicitud",
        body: `Alguien se anotó en la lista de espera de ${event}.`,
        route,
      };
    case "confirmed":
      return {
        title: "Inscripción confirmada",
        body: `Tu lugar en ${event} está confirmado.`,
        route,
      };
    default:
      return {
        title: "Solicitud rechazada",
        body: `El organizador de ${event} no aceptó tu solicitud.`,
        route,
      };
  }
}

// --- APNs (iOS) -----------------------------------------------------------

const APNS_HOST =
  Deno.env.get("APNS_ENVIRONMENT") === "sandbox"
    ? "https://api.sandbox.push.apple.com"
    : "https://api.push.apple.com";

let apnsCache: { token: string; expiresAt: number } | null = null;

function pemToDer(pem: string): Uint8Array {
  const body = pem
    .replace(/-----BEGIN [^-]+-----/g, "")
    .replace(/-----END [^-]+-----/g, "")
    .replace(/\s+/g, "");
  const binary = atob(body);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

function base64UrlBytes(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function base64Url(value: string): string {
  return base64UrlBytes(encoder.encode(value));
}

async function apnsToken(): Promise<string | null> {
  const keyId = Deno.env.get("APNS_KEY_ID");
  const teamId = Deno.env.get("APNS_TEAM_ID");
  const privateKey = Deno.env.get("APNS_PRIVATE_KEY");
  if (!keyId || !teamId || !privateKey) return null;

  const now = Math.floor(Date.now() / 1000);
  if (apnsCache && apnsCache.expiresAt > now + 60) return apnsCache.token;

  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(privateKey),
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["sign"],
  );
  const header = base64Url(JSON.stringify({ alg: "ES256", kid: keyId }));
  const claims = base64Url(JSON.stringify({ iss: teamId, iat: now }));
  const signature = await crypto.subtle.sign(
    { name: "ECDSA", hash: "SHA-256" },
    key,
    encoder.encode(`${header}.${claims}`),
  );
  // WebCrypto devuelve r||s (P1363), que es justo el formato de JWS ES256.
  const token = `${header}.${claims}.${base64UrlBytes(new Uint8Array(signature))}`;
  apnsCache = { token, expiresAt: now + 3000 };
  return token;
}

async function sendApns(
  deviceToken: string,
  message: Message,
): Promise<{ ok: boolean; remove: boolean; detail?: string }> {
  const token = await apnsToken();
  if (!token) return { ok: false, remove: false, detail: "APNs not configured" };

  const response = await fetch(`${APNS_HOST}/3/device/${deviceToken}`, {
    method: "POST",
    headers: {
      authorization: `bearer ${token}`,
      "apns-topic": Deno.env.get("APNS_BUNDLE_ID") ?? "com.tande.app",
      "apns-push-type": "alert",
      "apns-priority": "10",
    },
    body: JSON.stringify({
      aps: {
        alert: { title: message.title, body: message.body },
        sound: "default",
      },
      route: message.route,
    }),
  });

  if (response.ok) return { ok: true, remove: false };

  const detail = await response.text();
  // 410 = token dado de baja; cualquier otro error (clave mal, entorno
  // sandbox/producción) no debe borrar un token que puede ser válido.
  return { ok: false, remove: response.status === 410, detail };
}

// --- FCM (Android) --------------------------------------------------------

let googleCache: { token: string; expiresAt: number } | null = null;

async function googleAccessToken(): Promise<
  { token: string; projectId: string } | null
> {
  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!raw) return null;

  const now = Math.floor(Date.now() / 1000);
  if (googleCache && googleCache.expiresAt > now + 60) {
    const projectId = JSON.parse(raw).project_id as string;
    return { token: googleCache.token, projectId };
  }

  const serviceAccount = JSON.parse(raw) as {
    client_email: string;
    private_key: string;
    project_id: string;
  };
  const header = base64Url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = base64Url(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      iat: now,
      exp: now + 3600,
    }),
  );
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(serviceAccount.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    encoder.encode(`${header}.${claims}`),
  );
  const assertion = `${header}.${claims}.${base64UrlBytes(
    new Uint8Array(signature),
  )}`;

  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  if (!response.ok) return null;

  const data = (await response.json()) as {
    access_token: string;
    expires_in: number;
  };
  googleCache = {
    token: data.access_token,
    expiresAt: now + data.expires_in,
  };
  return { token: data.access_token, projectId: serviceAccount.project_id };
}

async function sendFcm(
  deviceToken: string,
  message: Message,
): Promise<{ ok: boolean; remove: boolean; detail?: string }> {
  const auth = await googleAccessToken();
  if (!auth) return { ok: false, remove: false, detail: "FCM not configured" };

  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${auth.projectId}/messages:send`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${auth.token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        message: {
          token: deviceToken,
          notification: { title: message.title, body: message.body },
          data: { route: message.route },
          android: {
            priority: "high",
            notification: {
              channel_id: "inscriptions",
              icon: "ic_notification",
            },
          },
        },
      }),
    },
  );

  if (response.ok) return { ok: true, remove: false };

  const detail = await response.text();
  // Sólo se borra con el código UNREGISTERED (app desinstalada). Un 404 por
  // project id mal configurado no debe vaciar la tabla de tokens.
  return { ok: false, remove: detail.includes("UNREGISTERED"), detail };
}

// --- Handler --------------------------------------------------------------

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return json({ error: "method not allowed" }, 405);
  }
  if (!WEBHOOK_SECRET || request.headers.get("x-webhook-secret") !== WEBHOOK_SECRET) {
    return json({ error: "unauthorized" }, 401);
  }
  if (!SUPABASE_URL || !SERVICE_KEY) {
    return json({ error: "missing supabase env" }, 500);
  }

  let payload: WebhookPayload;
  try {
    payload = (await request.json()) as WebhookPayload;
  } catch {
    return json({ error: "invalid json" }, 400);
  }

  const record = payload.record;
  if (!record?.tournament_id || !record.player_id || !record.status) {
    return json({ skipped: "no record" });
  }

  const status = record.status;
  const tournaments = await rest<{ owner_id: string; title: string }[]>(
    `tournaments?id=eq.${record.tournament_id}&select=owner_id,title`,
  );
  const tournament = tournaments[0];
  if (!tournament) return json({ skipped: "tournament not found" });

  let recipient: string;
  let route: string;
  if (status === "pending" || status === "waitlisted") {
    recipient = tournament.owner_id;
    route = `/organize/event/${record.tournament_id}`;
  } else if (status === "confirmed" || status === "rejected") {
    recipient = record.player_id;
    route = "/inscriptions";
  } else {
    return json({ skipped: `status ${status}` });
  }

  const tokens = await rest<DeviceToken[]>(
    `device_tokens?user_id=eq.${recipient}&select=id,token,platform,locale`,
  );
  if (tokens.length === 0) return json({ sent: 0, removed: 0 });

  let sent = 0;
  let removed = 0;
  const results = await Promise.allSettled(
    tokens.map(async (device) => {
      const message = copy(device.locale ?? "es", status, tournament.title, route);
      const result =
        device.platform === "ios"
          ? await sendApns(device.token, message)
          : await sendFcm(device.token, message);
      if (result.remove) {
        await deleteToken(device.id);
        removed++;
      }
      if (result.ok) sent++;
      return result;
    }),
  );

  return json({
    sent,
    removed,
    failed: results.filter((r) => r.status === "rejected").length,
  });
});
