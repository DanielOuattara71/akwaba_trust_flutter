const API_BASE = "http://localhost:8000/api/v1";

const state = {
  token: localStorage.getItem("ministry_token") || "",
  oeuvres: [],
  autoRefreshHandle: null,
};

function normalizeToken(rawToken) {
  if (!rawToken || typeof rawToken !== "string") return "";
  return rawToken.replace(/^Bearer\s+/i, "").trim();
}

function resetSession(message = "") {
  stopAutoRefresh();
  state.token = "";
  localStorage.removeItem("ministry_token");
  setLoggedIn(false);
  if (message) {
    el.loginError.textContent = message;
  }
}

function extractAccessToken(payload) {
  if (!payload) return "";
  if (typeof payload === "string") return normalizeToken(payload);
  if (payload.access_token) return normalizeToken(payload.access_token);
  if (payload.data?.access_token) return normalizeToken(payload.data.access_token);
  if (payload.token) return normalizeToken(payload.token);
  return "";
}

const el = {
  loginView: document.getElementById("login-view"),
  dashboardView: document.getElementById("dashboard-view"),
  loginForm: document.getElementById("login-form"),
  loginError: document.getElementById("login-error"),
  refreshBtn: document.getElementById("refresh-btn"),
  chartBtn: document.getElementById("chart-btn"),
  chartCloseBtn: document.getElementById("chart-close-btn"),
  chartPanel: document.getElementById("chart-panel"),
  chartRoot: document.getElementById("kpi-chart"),
  logoutBtn: document.getElementById("logout-btn"),
  createForm: document.getElementById("create-form"),
  createStatus: document.getElementById("create-status"),
  refForm: document.getElementById("ref-form"),
  refStatus: document.getElementById("ref-status"),
  oeuvresBody: document.getElementById("oeuvres-body"),
  rOeuvre: document.getElementById("r-oeuvre"),
  topOeuvres: document.getElementById("top-oeuvres"),
  recentEvents: document.getElementById("recent-events"),
};

function renderKpiChart(kpis) {
  const items = [
    { label: "Oeuvres", value: Number(kpis.oeuvres || 0), color: "#b14a14" },
    { label: "Certifiees", value: Number(kpis.certified_oeuvres || 0), color: "#4a6f2a" },
    { label: "References", value: Number(kpis.reference_images || 0), color: "#145b6d" },
    { label: "Scans 30j", value: Number(kpis.scans_in_period || 0), color: "#7b4f11" },
    { label: "Verifies", value: Number(kpis.verified_scans || 0), color: "#20653b" },
    { label: "Rejetes", value: Number(kpis.rejected_scans || 0), color: "#7a1f1f" },
  ];

  const max = Math.max(1, ...items.map((i) => i.value));
  const bars = items
    .map((item) => {
      const height = Math.max(8, Math.round((item.value / max) * 180));
      return `
        <div class="bar-wrap">
          <div class="bar-value">${item.value}</div>
          <div class="bar" style="height:${height}px;background:${item.color}"></div>
          <div class="bar-label">${item.label}</div>
        </div>
      `;
    })
    .join("");

  el.chartRoot.innerHTML = `<div class="bars">${bars}</div>`;
}

function setLoggedIn(isLoggedIn) {
  el.loginView.classList.toggle("hidden", isLoggedIn);
  el.dashboardView.classList.toggle("hidden", !isLoggedIn);
}

async function request(path, options = {}) {
  const headers = {
    ...(options.headers || {}),
  };
  if (state.token) {
    headers.Authorization = `Bearer ${state.token}`;
  }
  const res = await fetch(`${API_BASE}${path}`, {
    ...options,
    headers,
  });
  const contentType = res.headers.get("content-type") || "";
  const body = contentType.includes("application/json") ? await res.json() : await res.text();
  if (res.status === 401) {
    resetSession("Session expirée ou invalide. Veuillez vous reconnecter.");
  }
  if (!res.ok) {
    const detail = body?.detail || body?.error?.detail || JSON.stringify(body);
    throw new Error(detail || `HTTP ${res.status}`);
  }
  return body;
}

async function login(email, password) {
  const payload = await request("/auth/login", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email, password }),
  });
  const token = extractAccessToken(payload);
  if (!token) {
    throw new Error("Réponse login invalide: token manquant.");
  }
  const role = payload?.user?.role || payload?.data?.user?.role || "";
  if (String(role).toLowerCase() !== "admin") {
    throw new Error("Ce compte n'a pas les droits ministère (admin).");
  }
  state.token = token;
  localStorage.setItem("ministry_token", token);
}

async function loadOverview() {
  const data = await request("/admin/overview?days=30");
  document.getElementById("kpi-oeuvres").textContent = data.totals.oeuvres;
  document.getElementById("kpi-certified").textContent = data.totals.certified_oeuvres;
  document.getElementById("kpi-refs").textContent = data.totals.reference_images;
  document.getElementById("kpi-scans").textContent = data.totals.scans_in_period;
  document.getElementById("kpi-verified").textContent = data.totals.verified_scans;
  document.getElementById("kpi-rejected").textContent = data.totals.rejected_scans;
  renderKpiChart(data.totals);

  el.topOeuvres.innerHTML = "";
  for (const item of data.top_oeuvres || []) {
    const li = document.createElement("li");
    li.innerHTML = `<strong>#${item.id}</strong> ${item.title}<span class="pill">${item.scan_count} scans</span>`;
    el.topOeuvres.appendChild(li);
  }

  el.recentEvents.innerHTML = "";
  for (const event of data.recent_events || []) {
    const li = document.createElement("li");
    li.textContent = `${event.event_type} • ${event.entity_type}#${event.entity_id} • score ${Number(
      event.score || 0
    ).toFixed(2)}`;
    el.recentEvents.appendChild(li);
  }
}

function refreshReferenceSelect() {
  el.rOeuvre.innerHTML = "";
  for (const oeuvre of state.oeuvres) {
    const option = document.createElement("option");
    option.value = oeuvre.id;
    option.textContent = `#${oeuvre.id} • ${oeuvre.title}`;
    el.rOeuvre.appendChild(option);
  }
}

async function loadOeuvres() {
  const data = await request("/admin/oeuvres?skip=0&limit=100");
  state.oeuvres = data.items || [];
  refreshReferenceSelect();
  el.oeuvresBody.innerHTML = "";

  for (const oeuvre of state.oeuvres) {
    const tr = document.createElement("tr");
    tr.innerHTML = `
      <td>${oeuvre.id}</td>
      <td><strong>${oeuvre.title}</strong><br/><small>${oeuvre.description.slice(0, 80)}...</small></td>
      <td>${oeuvre.category}</td>
      <td>${oeuvre.reference_count}</td>
    `;
    el.oeuvresBody.appendChild(tr);
  }
}

async function bootstrapData() {
  await Promise.all([loadOverview(), loadOeuvres()]);
  const now = new Date();
  document.getElementById("session-info").textContent = `Dernière synchronisation: ${now.toLocaleTimeString()}`;
}

function startAutoRefresh() {
  stopAutoRefresh();
  state.autoRefreshHandle = setInterval(async () => {
    if (!state.token) return;
    try {
      await bootstrapData();
    } catch (_) {}
  }, 15000);
}

function stopAutoRefresh() {
  if (state.autoRefreshHandle) {
    clearInterval(state.autoRefreshHandle);
    state.autoRefreshHandle = null;
  }
}

el.loginForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  el.loginError.textContent = "";
  try {
    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value.trim();
    await login(email, password);
    setLoggedIn(true);
    await bootstrapData();
    startAutoRefresh();
  } catch (err) {
    resetSession();
    el.loginError.textContent = err.message;
  }
});

el.createForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  el.createStatus.textContent = "Enregistrement...";
  const formData = new FormData();
  formData.append("title", document.getElementById("c-title").value.trim());
  formData.append("description", document.getElementById("c-description").value.trim());
  formData.append("category", document.getElementById("c-category").value);
  formData.append("materials", document.getElementById("c-materials").value.trim());
  formData.append("dimensions", document.getElementById("c-dimensions").value.trim());
  if (document.getElementById("c-weight").value) formData.append("weight", document.getElementById("c-weight").value);
  if (document.getElementById("c-price").value) formData.append("price", document.getElementById("c-price").value);
  const imageFile = document.getElementById("c-image").files[0];
  if (imageFile) formData.append("image", imageFile);

  try {
    await request("/admin/oeuvres", {
      method: "POST",
      body: formData,
    });
    el.createStatus.textContent = "Œuvre enregistrée avec succès.";
    e.target.reset();
    await bootstrapData();
  } catch (err) {
    el.createStatus.textContent = `Erreur: ${err.message}`;
  }
});

el.refForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  el.refStatus.textContent = "Upload en cours...";
  const oeuvreId = el.rOeuvre.value;
  const angle = document.getElementById("r-angle").value.trim();
  const file = document.getElementById("r-file").files[0];
  if (!oeuvreId || !file) {
    el.refStatus.textContent = "Choisissez une œuvre et une image.";
    return;
  }

  const formData = new FormData();
  if (angle) formData.append("angle_label", angle);
  formData.append("file", file);

  try {
    await request(`/admin/oeuvres/${oeuvreId}/references`, {
      method: "POST",
      body: formData,
    });
    el.refStatus.textContent = "Référence ajoutée.";
    e.target.reset();
    await bootstrapData();
  } catch (err) {
    el.refStatus.textContent = `Erreur: ${err.message}`;
  }
});

document.getElementById("reload-oeuvres").addEventListener("click", bootstrapData);
el.refreshBtn.addEventListener("click", bootstrapData);
el.chartBtn.addEventListener("click", () => {
  el.chartPanel.classList.remove("hidden");
});
el.chartCloseBtn.addEventListener("click", () => {
  el.chartPanel.classList.add("hidden");
});
el.logoutBtn.addEventListener("click", () => {
  resetSession();
});

async function init() {
  state.token = normalizeToken(state.token);
  if (!state.token) {
    setLoggedIn(false);
    return;
  }
  try {
    setLoggedIn(true);
    await bootstrapData();
    startAutoRefresh();
  } catch (err) {
    resetSession();
  }
}

init();
