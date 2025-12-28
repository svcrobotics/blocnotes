// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

function copyText(text) {
  // 1) clipboard API (si dispo)
  if (navigator.clipboard && window.isSecureContext) {
    return navigator.clipboard.writeText(text);
  }

  // 2) fallback old-school (marche quasi partout)
  return new Promise((resolve, reject) => {
    try {
      const ta = document.createElement("textarea");
      ta.value = text;
      ta.setAttribute("readonly", "");
      ta.style.position = "fixed";
      ta.style.top = "-9999px";
      ta.style.left = "-9999px";
      document.body.appendChild(ta);
      ta.select();
      const ok = document.execCommand("copy");
      document.body.removeChild(ta);
      ok ? resolve() : reject(new Error("execCommand copy failed"));
    } catch (e) {
      reject(e);
    }
  });
}

function bindCopyButtons() {
  document.addEventListener("click", (e) => {
    const btn = e.target.closest("[data-copy]");
    if (!btn) return;

    const text = btn.getAttribute("data-copy") || "";

    copyText(text).then(() => {
      const original = btn.textContent;
      btn.textContent = "Copié ✓";
      btn.classList.add("bg-emerald-500/20", "text-emerald-200");

      window.setTimeout(() => {
        btn.textContent = original;
        btn.classList.remove("bg-emerald-500/20", "text-emerald-200");
      }, 1200);
    }).catch(() => {
      const original = btn.textContent;
      btn.textContent = "Impossible";
      btn.classList.add("bg-rose-500/20", "text-rose-200");

      window.setTimeout(() => {
        btn.textContent = original;
        btn.classList.remove("bg-rose-500/20", "text-rose-200");
      }, 1200);
    });
  }, { passive: true });
}

// Turbo : s’assurer que le listener est en place
document.addEventListener("turbo:load", () => {
  // on bind une fois (si tu reload, ça ne gêne pas car le listener est unique si tu ne relances pas bindCopyButtons 10x)
});

// Bind immédiat (1 fois)
bindCopyButtons();

function insertAtCursor(textarea, text) {
  const start = textarea.selectionStart ?? textarea.value.length;
  const end   = textarea.selectionEnd ?? textarea.value.length;

  const before = textarea.value.slice(0, start);
  const after  = textarea.value.slice(end);

  // ajoute des sauts de ligne “propres”
  const needsNLBefore = before.length > 0 && !before.endsWith("\n");
  const needsNLAfter  = after.length > 0 && !after.startsWith("\n");

  const chunk = (needsNLBefore ? "\n" : "") + text + (needsNLAfter ? "\n" : "");
  textarea.value = before + chunk + after;

  const newPos = (before + chunk).length;
  textarea.focus();
  textarea.setSelectionRange(newPos, newPos);

  // Turbo / Rails: déclenche le change pour validations éventuelles
  textarea.dispatchEvent(new Event("input", { bubbles: true }));
}

function toggleInsertButtons() {
  const ta = document.getElementById("note_body_md");
  document.querySelectorAll(".insert-btn").forEach((btn) => {
    btn.classList.toggle("hidden", !ta);
  });
}

document.addEventListener("turbo:load", () => {
  toggleInsertButtons();
});

document.addEventListener("click", (e) => {
  const btn = e.target.closest("[data-insert]");
  if (!btn) return;

  const ta = document.getElementById("note_body_md");
  if (!ta) return;

  const text = btn.getAttribute("data-insert") || "";
  insertAtCursor(ta, text);

  const original = btn.textContent;
  btn.textContent = "Inséré ✓";
  btn.classList.add("bg-violet-500/20", "text-violet-200");
  setTimeout(() => {
    btn.textContent = original;
    btn.classList.remove("bg-violet-500/20", "text-violet-200");
  }, 900);
}, { passive: true });

import mermaid from "mermaid";

function ensureMermaidInit() {
  if (window.__mermaidInited) return;
  window.__mermaidInited = true;

  mermaid.initialize({
    startOnLoad: false,
    theme: "dark",
    securityLevel: "strict",
  });
}

function extractMermaidSource(mdBlock) {
  const s = (mdBlock || "").trim();

  // Cas 1: fenced block ```mermaid ... ```
  if (s.startsWith("```")) {
    const lines = s.replace(/\r\n/g, "\n").split("\n");

    // Première ligne: ```mermaid (ou ``` mermaid)
    // On la jette
    if (lines.length >= 1 && lines[0].startsWith("```")) {
      lines.shift();
    }

    // Dernière ligne: ``` (on la jette si présente)
    if (lines.length >= 1 && lines[lines.length - 1].trim() === "```") {
      lines.pop();
    }

    return lines.join("\n").trim();
  }

  // Cas 2: pas de fences (déjà du mermaid pur)
  return s;
}


document.addEventListener("click", async (e) => {
  const btn = e.target.closest("[data-preview-mermaid]");
  if (!btn) return;

  ensureMermaidInit();

  const details = btn.closest("details");
  const codeEl  = details?.querySelector("pre code");
  const wrap    = details?.querySelector("[data-mermaid-preview-wrap]");
  const merDiv  = details?.querySelector(".mermaid[data-mermaid-target]");

  if (!codeEl || !wrap || !merDiv) return;

  const src = extractMermaidSource(codeEl.textContent || "");
  wrap.classList.remove("hidden");

  // évite re-render inutile si identique
  if (merDiv.dataset.rendered === src) return;
  merDiv.dataset.rendered = src;

  // IMPORTANT: mermaid doit lire le texte dans le node .mermaid
  merDiv.removeAttribute("data-processed"); // mermaid marque les nodes déjà traités
  merDiv.innerHTML = "";                   // reset SVG précédent
  merDiv.textContent = src;                // remet la source

  try {
    await mermaid.run({ nodes: [merDiv] });
    const original = btn.textContent;
    btn.textContent = "Preview ✓";
    setTimeout(() => (btn.textContent = original), 900);
  } catch (err) {
    console.error(err);
    merDiv.innerHTML = `<div class="text-rose-200 text-xs">
      Erreur Mermaid: ${String(err?.message || err)}
    </div>`;
    btn.textContent = "Erreur";
    setTimeout(() => (btn.textContent = "Preview"), 1200);
  }
}, { passive: true });


function renderMermaid() {
  mermaid.initialize({
    startOnLoad: false,
    theme: "dark",
    securityLevel: "strict",
  });

  // ✅ CommonMarker chez toi met <pre lang="xxx"> (pas language-xxx)
  const mermaidPres = document.querySelectorAll('pre[lang="mermaid"]');

  mermaidPres.forEach((pre) => {
    if (pre.dataset.mermaidRendered) return;
    pre.dataset.mermaidRendered = "true";

    const code = pre.querySelector("code");
    const src = (code ? code.textContent : pre.textContent).trim();
    if (!src) return;

    const container = document.createElement("div");
    container.className = "mermaid";
    container.textContent = src;

    pre.replaceWith(container);
  });

  // Lance le rendu uniquement si on a des blocs mermaid
  if (document.querySelector(".mermaid")) {
    mermaid.run();
  }
}

document.addEventListener("turbo:load", renderMermaid);
document.addEventListener("turbo:render", renderMermaid); // bonus: navigation turbo

