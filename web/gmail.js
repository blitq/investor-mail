"use strict";

const gmailScope = "https://www.googleapis.com/auth/gmail.compose";
const gmailDraftsEndpoint = "https://gmail.googleapis.com/gmail/v1/users/me/drafts";
const gmailClientIdPattern = /^[A-Za-z0-9-]+\.apps\.googleusercontent\.com$/;

function encodeMimeBase64(value) {
  const bytes = new TextEncoder().encode(value);
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary);
}

function encodeSubject(subject) {
  const encoder = new TextEncoder();
  const words = [];
  let chunk = "";
  for (const character of subject) {
    if (encoder.encode(chunk + character).length > 42) {
      words.push("=?UTF-8?B?" + encodeMimeBase64(chunk) + "?=");
      chunk = "";
    }
    chunk += character;
  }
  if (chunk) words.push("=?UTF-8?B?" + encodeMimeBase64(chunk) + "?=");
  return words.join("\r\n ");
}

function makeGmailRaw(draft) {
  if (!/^[A-Za-z0-9._%+!'-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(draft.to) ||
      !draft.subject || /[\r\n\0]/.test(draft.subject)) {
    throw new Error("Nieprawidłowy nagłówek wiadomości dla " + draft.ticker + ".");
  }
  const normalizedBody = draft.body.replace(/\r\n|\r|\n/g, "\r\n");
  const encodedBody = encodeMimeBase64(normalizedBody).match(/.{1,76}/g)?.join("\r\n") || "";
  const mime = [
    "To: " + draft.to,
    "Subject: " + encodeSubject(draft.subject),
    "MIME-Version: 1.0",
    'Content-Type: text/plain; charset="UTF-8"',
    "Content-Transfer-Encoding: base64",
    "",
    encodedBody,
    ""
  ].join("\r\n");
  return encodeMimeBase64(mime).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "");
}

async function saveGmailDraft(request, token, raw) {
  let response;
  try {
    response = await request(gmailDraftsEndpoint, {
      method: "POST",
      headers: {Authorization: "Bearer " + token, "Content-Type": "application/json"},
      credentials: "omit",
      body: JSON.stringify({message: {raw}}),
      signal: AbortSignal.timeout(20000)
    });
  } catch {
    return {ok: false, uncertain: true};
  }
  if (!response.ok) {
    return {ok: false, status: response.status, uncertain: response.status >= 500 || response.status === 408};
  }
  // HTTP 2xx confirms creation; never repeat a successful write even if the body is unavailable.
  return {ok: true};
}

function enableGmail({queue, getActive, makeDraft, addressReady, byId}) {
  const gmailPanel = byId("gmail-panel");
  const clientInput = byId("gmail-client");
  const connect = byId("gmail-connect");
  const save = byId("gmail-save");
  const gmailStatus = byId("gmail-status");
  const reset = byId("gmail-reset");
  const compose = byId("gmail-compose");
  const configuredId = JSON.parse(byId("gmail-configuration").textContent);
  const localOrigin = location.hostname === "localhost" || location.hostname === "127.0.0.1";
  const validOrigin = location.protocol === "https:" || (location.protocol === "http:" && localOrigin);
  clientInput.value = configuredId;

  let googleReady = false;
  let googleLoadStarted = false;
  let token = "";
  let expiresAt = 0;
  let authorizing = false;
  let saving = false;
  let batch = null;

  function status(text) {
    gmailStatus.textContent = text;
  }

  function render() {
    connect.disabled = !googleReady || authorizing || saving;
    save.disabled = authorizing || saving || !token || (!queue.size && !batch) || !!batch?.uncertain || !!batch?.finished;
    reset.hidden = !batch;
    reset.disabled = saving || authorizing;
    clientInput.disabled = saving || authorizing || !!batch;
    compose.disabled = !getActive();
  }

  function loadGoogle() {
    if (!gmailPanel.open || googleLoadStarted || !gmailClientIdPattern.test(clientInput.value.trim())) return;
    if (!validOrigin) {
      status("Połączenie z API Gmail wymaga strony na HTTPS lub localhost. Możesz otwierać pojedyncze wiadomości w Gmailu.");
      return;
    }
    googleLoadStarted = true;
    const script = document.createElement("script");
    script.src = "https://accounts.google.com/gsi/client";
    script.async = true;
    script.onload = () => {
      googleReady = !!globalThis.google?.accounts?.oauth2;
      if (!googleReady) status("Nie udało się uruchomić logowania Google.");
      render();
    };
    script.onerror = () => {
      googleLoadStarted = false;
      status("Nie udało się wczytać logowania Google. Sprawdź połączenie lub rozszerzenia przeglądarki i otwórz sekcję ponownie.");
    };
    document.head.append(script);
  }

  gmailPanel.addEventListener("toggle", loadGoogle);
  clientInput.addEventListener("input", () => {
    token = "";
    expiresAt = 0;
    loadGoogle();
    render();
  });

  connect.addEventListener("click", () => {
    const clientId = clientInput.value.trim();
    if (!gmailClientIdPattern.test(clientId)) {
      status("Podaj identyfikator klienta OAuth typu Aplikacja internetowa z Google Cloud.");
      return;
    }
    authorizing = true;
    token = "";
    expiresAt = 0;
    status("Dokończ autoryzację w oknie Google.");
    render();

    function authFailed() {
      authorizing = false;
      status("Google nie udzielił dostępu. Sprawdź ustawienia OAuth, domenę i konto testowe.");
      render();
    }

    try {
      globalThis.google.accounts.oauth2.initTokenClient({
        client_id: clientId,
        scope: gmailScope,
        include_granted_scopes: false,
        callback: (response) => {
          if (response.error || !response.access_token || !response.scope?.split(" ").includes(gmailScope)) {
            authFailed();
            return;
          }
          token = response.access_token;
          expiresAt = Date.now() + Number(response.expires_in) * 1000;
          authorizing = false;
          status(batch ? "Gmail połączony. Wznów tylko na tym samym koncie." : "Gmail połączony. Możesz utworzyć osobny szkic dla każdej spółki.");
          render();
        },
        error_callback: authFailed
      }).requestAccessToken({prompt: batch ? "" : "select_account"});
    } catch {
      authFailed();
    }
  });

  save.addEventListener("click", async () => {
    if (saving || batch?.uncertain || batch?.finished) return;
    if (!token || !(expiresAt > Date.now())) {
      token = "";
      status("Dostęp do Gmaila wygasł. Połącz konto ponownie.");
      render();
      return;
    }
    if (!batch) {
      if (!queue.size || !addressReady()) return;
      try {
        batch = {
          items: Array.from(queue.values(), (row) => {
            const draft = makeDraft(row);
            return {ticker: draft.ticker, raw: makeGmailRaw(draft)};
          }),
          next: 0,
          uncertain: false,
          finished: false
        };
      } catch (error) {
        status(error.message);
        return;
      }
    }
    saving = true;
    render();
    try {
      while (batch.next < batch.items.length) {
        const {ticker, raw} = batch.items[batch.next];
        status("Zapisane szkice: " + batch.next + " / " + batch.items.length + ". Teraz " + ticker + ".");
        const outcome = await saveGmailDraft(fetch, token, raw);
        if (!outcome.ok) {
          if (outcome.status === 401) token = "";
          batch.uncertain = !!outcome.uncertain;
          const progress = "Potwierdzone szkice: " + batch.next + " / " + batch.items.length + ". ";
          status(progress + (batch.uncertain
            ? "Brak potwierdzenia zapisu dla " + ticker + ". Sprawdź Szkice w Gmailu przed tworzeniem nowej partii."
            : "Gmail zatrzymał zapis przy " + ticker + " (HTTP " + outcome.status +
              "). Po rozwiązaniu problemu przycisk wznowi od tej pozycji."));
          return;
        }
        batch.next++;
      }
      batch.finished = true;
      status("Zapisano szkice w Gmailu: " + batch.next + ". Przejrzyj je w folderze Szkice.");
    } finally {
      saving = false;
      render();
    }
  });

  reset.addEventListener("click", () => {
    if (saving || authorizing) return;
    if (batch?.uncertain && !window.confirm("Sprawdź, które szkice są już w Gmailu. Po rozpoczęciu nowej partii usuń te spółki z wyboru, aby uniknąć duplikatów. Rozpocząć nową partię?")) return;
    batch = null;
    status("Możesz przygotować kolejną partię.");
    render();
  });

  compose.addEventListener("click", () => {
    const row = getActive();
    if (!row || !addressReady()) return;
    const draft = makeDraft(row);
    const params = new URLSearchParams({view: "cm", fs: "1", to: draft.to, su: draft.subject, body: draft.body});
    window.open("https://mail.google.com/mail/?" + params, "_blank", "noopener,noreferrer");
  });

  render();
  return render;
}
