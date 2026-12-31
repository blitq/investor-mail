const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const source = fs.readFileSync(path.join(__dirname, "../web/gmail.js"), "utf8");

function load(extra = {}) {
  const box = vm.createContext({ TextEncoder, btoa, URLSearchParams, AbortSignal, ...extra });
  vm.runInContext(source + "\nthis.api = {makeGmailRaw, saveGmailDraft, enableGmail};", box);
  return box.api;
}

function decodeDraft(raw) {
  const mime = Buffer.from(raw, "base64url").toString("utf8");
  const [header, encodedBody] = mime.split("\r\n\r\n");
  const subject = [...header.matchAll(/=\?UTF-8\?B\?([^?]+)\?=/g)]
    .map(match => Buffer.from(match[1], "base64").toString("utf8")).join("");
  return {header, subject, body: Buffer.from(encodedBody, "base64").toString("utf8")};
}

test("Gmail draft encoding preserves Unicode, subjects and CRLF, and rejects injected headers", () => {
  const api = load();
  const draft = {ticker:"AAPL", to:"ir@example.test", subject:"Żółć 東京 😀 ".repeat(18), body:"A\nŁódź\r\nB\rC"};
  const encoded = api.makeGmailRaw(draft);
  assert.match(encoded, /^[A-Za-z0-9_-]+$/);
  const decoded = decodeDraft(encoded);
  assert.match(decoded.header, /^To: ir@example\.test\r\n/);
  assert.equal(decoded.subject, draft.subject);
  assert.equal(decoded.body, "A\r\nŁódź\r\nB\r\nC");
  assert.throws(() => api.makeGmailRaw({...draft, to:"ir@example.test,second@example.test"}));
  assert.throws(() => api.makeGmailRaw({...draft, subject:"Bad\r\nCc: another@example.test"}));
});

function uiHarness(outcomes, granted = true) {
  const elements = new Map();
  const byId = id => {
    if (!elements.has(id)) elements.set(id, {
      handlers: {}, textContent:"", dataset:{},
      addEventListener(event, callback) { this.handlers[event] = callback; }
    });
    return elements.get(id);
  };
  byId("gmail-configuration").textContent = JSON.stringify("123-demo.apps.googleusercontent.com");
  const calls = [];
  const opened = [];
  let libraryRequests = 0;
  let requestedScope;
  const google = {accounts:{oauth2:{
    initTokenClient(options) {
      requestedScope = options.scope;
      return {requestAccessToken() {
        options.callback({access_token:"test-only", scope: granted ? options.scope : "other", expires_in:3600});
      }};
    }
  }}};
  const api = load({
    location:{protocol:"https:", hostname:"example.test"},
    document:{
      createElement:()=>({}),
      head:{append(script) { libraryRequests++; script.onload(); }}
    },
    google,
    window:{open(...args){opened.push(args);}},
    fetch:async (url, options) => {
      calls.push({url, options});
      const next = outcomes.shift();
      if (next === "offline") throw new Error("offline");
      if (next === undefined) throw new Error("unexpected request");
      return {ok:next >= 200 && next < 300, status:next};
    }
  });
  const queue = new Map([
    ["AAPL", {ticker:"AAPL", to:"apple@example.test", subject:"Apple · rapports", body:"A\nŁódź"}],
    ["T", {ticker:"T", to:"att@example.test", subject:"AT&T", body:"B\nKraków"}]
  ]);
  api.enableGmail({queue, getActive: () => queue.get("T"), makeDraft: row => row, addressReady: () => true, byId});
  assert.equal(libraryRequests, 0);
  byId("gmail-panel").open = true;
  byId("gmail-panel").handlers.toggle();
  assert.equal(libraryRequests, 1);
  byId("gmail-connect").handlers.click();
  assert.equal(requestedScope, "https://www.googleapis.com/auth/gmail.compose");
  return {calls, opened, queue, byId, save: () => byId("gmail-save").handlers.click()};
}

test("a batch creates one draft per company and resumes after a confirmed failure", async () => {
  const h = uiHarness([200, 429, 200]);
  await h.save();
  assert.match(h.byId("gmail-status").textContent, /1 \/ 2.*429/);
  h.queue.clear(); // The retry must use the original batch.
  await h.save();
  assert.match(h.byId("gmail-status").textContent, /Zapisano szkice w Gmailu: 2/);
  await h.save();

  assert.deepEqual(h.calls.map(call =>
    decodeDraft(JSON.parse(call.options.body).message.raw).header.split("\r\n")[0]
  ), ["To: apple@example.test", "To: att@example.test", "To: att@example.test"]);
  for (const {url, options} of h.calls) {
    assert.equal(url, "https://gmail.googleapis.com/gmail/v1/users/me/drafts");
    assert.equal(options.method, "POST");
    assert.equal(options.headers.Authorization, "Bearer test-only");
  }
});

test("an ambiguous write stops the batch without automatic retries", async () => {
  const h = uiHarness([200, "offline"]);
  await h.save();
  assert.match(h.byId("gmail-status").textContent, /1 \/ 2.*Brak potwierdzenia/);
  assert.equal(h.byId("gmail-save").disabled, true);
  await h.save();
  assert.equal(h.calls.length, 2);
});

test("declined consent makes no API call and single compose opens only the active recipient", async () => {
  const h = uiHarness([], false);
  assert.equal(h.byId("gmail-save").disabled, true);
  await h.save();
  assert.equal(h.calls.length, 0);
  h.byId("gmail-compose").handlers.click();
  const url = new URL(h.opened[0][0]);
  assert.equal(url.host, "mail.google.com");
  assert.equal(url.searchParams.get("to"), "att@example.test");
  assert.equal(url.searchParams.get("body"), "B\nKraków");
});
