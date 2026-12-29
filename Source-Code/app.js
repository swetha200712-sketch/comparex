// CompareX — Application State, Eligibility Engine, Side-by-Side Comparison & Local Persistence

(function () {
  const STORAGE_KEY = "comparex_state_v1";
  const schemes = window.COMPAREX_SCHEMES || [];
  const categories = window.COMPAREX_CATEGORIES || ["All"];

  const defaultProfile = {
    name: "",
    age: 28,
    income: 240000,
    gender: "Female",
    occupation: "Any",
    state: "Tamil Nadu",
    district: "",
    location: "Urban",
    familySize: 4,
    monthlySavings: 2000,
    loanNeed: 200000,
    horizonYears: 5
  };

  function loadState() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        return {
          view: "explore",
          category: "All",
          search: "",
          theme: parsed.theme || "light",
          compareIds: Array.isArray(parsed.compareIds) ? parsed.compareIds.slice(0, 3) : ["pm-jay", "pmay"],
          savedIds: Array.isArray(parsed.savedIds) ? parsed.savedIds : ["pm-jay"],
          comparisonHistory: Array.isArray(parsed.comparisonHistory) ? parsed.comparisonHistory.slice(0, 10) : [],
          checkedDocs: parsed.checkedDocs && typeof parsed.checkedDocs === "object" ? parsed.checkedDocs : {},
          highlightDiff: Boolean(parsed.highlightDiff),
          profile: { ...defaultProfile, ...(parsed.profile || {}) }
        };
      }
    } catch (_) {
      // Ignore storage read errors
    }
    return {
      view: "explore",
      category: "All",
      search: "",
      theme: "light",
      compareIds: ["pm-jay", "pmay"],
      savedIds: ["pm-jay"],
      comparisonHistory: [],
      checkedDocs: {},
      highlightDiff: false,
      profile: { ...defaultProfile }
    };
  }

  const state = loadState();

  function saveState() {
    try {
      localStorage.setItem(
        STORAGE_KEY,
        JSON.stringify({
          theme: state.theme,
          compareIds: state.compareIds,
          savedIds: state.savedIds,
          comparisonHistory: state.comparisonHistory,
          checkedDocs: state.checkedDocs,
          highlightDiff: state.highlightDiff,
          profile: state.profile
        })
      );
    } catch (_) {
      // Ignore storage quota errors
    }
  }

  let toastTimer = null;
  function showToast(msg) {
    const el = document.getElementById("toast");
    el.textContent = msg;
    el.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => el.classList.remove("show"), 2200);
  }

  // Evaluate eligibility against current citizen profile
  function evaluateEligibility(scheme, profile) {
    const checks = [];
    const e = scheme.eligibility;
    const age = Number(profile.age) || 0;
    const income = Number(profile.income) || 0;

    // Age check (note SSY applies to girl child under 10, handled gracefully)
    let ageOk = age >= e.minAge && age <= e.maxAge;
    if (scheme.id === "ssy" && age > 10) {
      checks.push({
        label: `Girl child age ≤ 10 yrs (your age: ${age} — applies if you are parent/guardian of a daughter <10)`,
        ok: "partial"
      });
    } else {
      checks.push({
        label: `Age ${e.minAge}–${e.maxAge} yrs (you: ${age})`,
        ok: ageOk ? "pass" : "fail"
      });
    }

    // Income check
    if (e.maxIncome !== null) {
      const ok = income <= e.maxIncome;
      checks.push({
        label: `Income ≤ ₹${e.maxIncome.toLocaleString("en-IN")} (yours: ₹${income.toLocaleString("en-IN")})`,
        ok: ok ? "pass" : "fail"
      });
    } else {
      checks.push({ label: "No strict income cap (check exclusions)", ok: "pass" });
    }

    // Gender check
    if (e.gender !== "Any") {
      const ok = profile.gender === e.gender || (scheme.id === "ssy" && profile.gender === "Female");
      checks.push({
        label: `Gender requirement: ${e.gender}`,
        ok: ok ? "pass" : scheme.id === "ssy" ? "partial" : "fail"
      });
    }

    // Occupation check
    if (!e.occupations.includes("Any")) {
      const ok = e.occupations.includes(profile.occupation);
      checks.push({
        label: `Target role: ${e.occupations.join(" / ")}`,
        ok: ok ? "pass" : "fail"
      });
    }

    const fails = checks.filter((c) => c.ok === "fail").length;
    const partials = checks.filter((c) => c.ok === "partial").length;

    let status = "eligible";
    let label = "Eligible";
    let score = 95;
    if (fails > 0) {
      status = fails === 1 && checks.length >= 3 ? "partial" : "ineligible";
      label = status === "partial" ? "Needs Verification" : "Not Eligible";
      score = status === "partial" ? 55 : 25;
    } else if (partials > 0) {
      status = "partial";
      label = "Needs Verification";
      score = 72;
    }

    return { status, label, score, checks };
  }

  function statusBadgeClass(status) {
    if (status === "eligible") return "badge-eligible";
    if (status === "partial") return "badge-partial";
    return "badge-ineligible";
  }

  function getSchemeById(id) {
    return schemes.find((s) => s.id === id);
  }

  function applyTheme() {
    document.documentElement.setAttribute("data-theme", state.theme);
    const btn = document.getElementById("themeToggle");
    btn.textContent = state.theme === "dark" ? "☀️" : "🌙";
  }

  function recordComparisonHistory() {
    if (state.compareIds.length < 2) return;
    const selected = state.compareIds.map(getSchemeById).filter(Boolean);
    if (selected.length < 2) return;
    const sig = selected.map((s) => s.id).join(",");
    if (state.comparisonHistory.length && state.comparisonHistory[0].ids.join(",") === sig) {
      return;
    }
    state.comparisonHistory = [
      {
        ids: selected.map((s) => s.id),
        names: selected.map((s) => s.shortName),
        at: new Date().toLocaleString()
      },
      ...state.comparisonHistory
    ].slice(0, 10);
    saveState();
  }

  function renderComparisonHistory() {
    const card = document.getElementById("compareHistoryCard");
    const list = document.getElementById("compareHistoryList");
    if (!card || !list) return;
    if (!state.comparisonHistory.length) {
      card.style.display = "none";
      return;
    }
    card.style.display = "block";
    list.innerHTML = state.comparisonHistory
      .map(
        (h, idx) => `
        <button type="button" class="btn btn-outline btn-sm" style="justify-content:space-between; border-radius:12px;" data-history-idx="${idx}">
          <span>${h.names.join(" vs ")}</span>
          <span style="font-size:0.74rem; color:var(--text-muted);">${h.at}</span>
        </button>
      `
      )
      .join("");
    list.querySelectorAll("[data-history-idx]").forEach((btn) =>
      btn.addEventListener("click", () => {
        const entry = state.comparisonHistory[Number(btn.getAttribute("data-history-idx"))];
        if (!entry) return;
        state.compareIds = entry.ids.slice(0, 3);
        saveState();
        renderAll();
      })
    );
  }

  function setView(viewName) {
    state.view = viewName;
    if (viewName === "compare") {
      recordComparisonHistory();
    }
    document.querySelectorAll(".view-panel").forEach((panel) => {
      panel.classList.toggle("active", panel.id === `view-${viewName}`);
    });
    document.querySelectorAll("[data-view]").forEach((btn) => {
      btn.classList.toggle("active", btn.getAttribute("data-view") === viewName);
    });
    window.scrollTo({ top: 0, behavior: "smooth" });
    renderAll();
  }

  function updateCounts() {
    document.getElementById("desktopCompareCount").textContent = state.compareIds.length;
    document.getElementById("mobileCompareCount").textContent = state.compareIds.length;
    const dSaved = document.getElementById("desktopSavedCount");
    const mSaved = document.getElementById("mobileSavedCount");
    if (dSaved) dSaved.textContent = state.savedIds.length;
    if (mSaved) mSaved.textContent = state.savedIds.length;
    const selText = document.getElementById("selectedSchemeCountText");
    const selHint = document.getElementById("selectedSchemeHint");
    const cmpNowBtn = document.getElementById("compareNowBtn");
    if (selText && selHint && cmpNowBtn) {
      const n = state.compareIds.length;
      selText.textContent = `${n} selected`;
      selHint.textContent =
        n >= 2
          ? "Ready to compare side-by-side (max 3 schemes)."
          : "Select at least 2 schemes (max 3) to compare side-by-side.";
      cmpNowBtn.disabled = n < 2;
    }
    document.getElementById("statTotalSchemes").textContent = schemes.length;
    document.getElementById("statSavedCount").textContent = state.savedIds.length;
    const eligibleCount = schemes.filter(
      (s) => evaluateEligibility(s, state.profile).status === "eligible"
    ).length;
    document.getElementById("statEligibleCount").textContent = eligibleCount;
  }

  function toggleCompare(id) {
    const idx = state.compareIds.indexOf(id);
    if (idx >= 0) {
      state.compareIds.splice(idx, 1);
      showToast("Removed from comparison");
    } else {
      if (state.compareIds.length >= 3) {
        showToast("You can compare up to 3 schemes at a time");
        return;
      }
      state.compareIds.push(id);
      showToast("Added to side-by-side compare");
    }
    saveState();
    renderAll();
  }

  function toggleSave(id) {
    const idx = state.savedIds.indexOf(id);
    if (idx >= 0) {
      state.savedIds.splice(idx, 1);
      showToast("Removed from shortlist");
    } else {
      state.savedIds.push(id);
      showToast("Shortlisted for checklist & next steps");
    }
    saveState();
    renderAll();
  }

  function renderCategoryChips() {
    const container = document.getElementById("categoryChips");
    container.innerHTML = categories
      .map(
        (cat) =>
          `<button class="chip ${state.category === cat ? "active" : ""}" data-cat="${cat}">${cat}</button>`
      )
      .join("");
    container.querySelectorAll(".chip").forEach((chip) => {
      chip.addEventListener("click", () => {
        state.category = chip.getAttribute("data-cat");
        renderExplore();
      });
    });
  }

  function renderExplore() {
    renderCategoryChips();
    const grid = document.getElementById("schemeGrid");
    const q = state.search.trim().toLowerCase();

    const filtered = schemes.filter((s) => {
      const catMatch = state.category === "All" || s.category === state.category;
      if (!catMatch) return false;
      if (!q) return true;
      const haystack = [
        s.name,
        s.shortName,
        s.category,
        s.ministry,
        s.tagline,
        s.description,
        s.benefitType,
        ...s.highlights
      ]
        .join(" ")
        .toLowerCase();
      return haystack.includes(q);
    });

    if (!filtered.length) {
      grid.innerHTML = `
        <div class="empty-state" style="grid-column:1/-1;">
          <h3>No matching schemes found</h3>
          <p>Try clearing your search term or selecting a different category.</p>
        </div>
      `;
      return;
    }

    grid.innerHTML = filtered
      .map((s) => {
        const elig = evaluateEligibility(s, state.profile);
        const calc = s.calculateBenefit(state.profile);
        const inCompare = state.compareIds.includes(s.id);
        const isSaved = state.savedIds.includes(s.id);

        return `
          <article class="scheme-card">
            <div class="card-top">
              <div class="tag-row">
                <span class="badge badge-cat">${s.category}</span>
                <span class="badge ${statusBadgeClass(elig.status)}">${elig.label}</span>
              </div>
              <button class="bookmark-btn ${isSaved ? "saved" : ""}" data-save="${s.id}" title="${isSaved ? "Remove from shortlist" : "Shortlist scheme"}" aria-label="Shortlist ${s.shortName}">
                ${isSaved ? "★" : "☆"}
              </button>
            </div>
            <div>
              <h3>${s.name}</h3>
              <p class="scheme-tagline">${s.tagline}</p>
            </div>
            <div class="benefit-strip">
              <div>
                <div class="label">Estimated Value</div>
                <div class="value">${calc.primaryValue}</div>
              </div>
              <div style="text-align:right;">
                <div class="label">Processing</div>
                <strong style="font-size:0.84rem;">${s.processingTime}</strong>
              </div>
            </div>
            <div class="meta-line">
              <span>🏛️ ${s.level}</span>
              <span>📄 ${s.documents.length} docs</span>
            </div>
            <div class="card-actions">
              <button class="btn btn-primary btn-sm" data-detail="${s.id}">View Details</button>
              <button class="btn btn-outline btn-sm ${inCompare ? "active" : ""}" data-compare="${s.id}">
                ${inCompare ? "✓ Comparing" : "+ Compare"}
              </button>
            </div>
          </article>
        `;
      })
      .join("");

    grid.querySelectorAll("[data-compare]").forEach((btn) =>
      btn.addEventListener("click", () => toggleCompare(btn.getAttribute("data-compare")))
    );
    grid.querySelectorAll("[data-save]").forEach((btn) =>
      btn.addEventListener("click", () => toggleSave(btn.getAttribute("data-save")))
    );
    grid.querySelectorAll("[data-detail]").forEach((btn) =>
      btn.addEventListener("click", () => openDetailModal(btn.getAttribute("data-detail")))
    );
  }

  function renderCompare() {
    const slots = document.getElementById("compareSlots");
    const winnerEl = document.getElementById("compareWinnerBanner");
    const tableWrap = document.getElementById("compareTableContainer");
    const selected = state.compareIds.map(getSchemeById).filter(Boolean);

    document.getElementById("toggleDiffBtn").classList.toggle("active", state.highlightDiff);

    slots.innerHTML = selected
      .map(
        (s) => `
        <span class="slot-chip">
          ${s.shortName}
          <button data-remove-compare="${s.id}" aria-label="Remove ${s.shortName}">✕</button>
        </span>
      `
      )
      .join("");

    slots.querySelectorAll("[data-remove-compare]").forEach((btn) =>
      btn.addEventListener("click", () => toggleCompare(btn.getAttribute("data-remove-compare")))
    );

    if (selected.length === 0) {
      winnerEl.innerHTML = "";
      tableWrap.innerHTML = `
        <div class="empty-state">
          <h3>No schemes selected for comparison</h3>
          <p>Select 2 or 3 schemes from the Explore tab, or pick one of the quick comparison presets above.</p>
          <button class="btn btn-primary btn-sm" style="margin-top:8px;" data-go-explore>Browse Schemes</button>
        </div>
      `;
      const goBtn = tableWrap.querySelector("[data-go-explore]");
      if (goBtn) goBtn.addEventListener("click", () => setView("explore"));
      return;
    }

    // Factual comparison results summary (no unsupported recommendations)
    const evaluated = selected.map((s) => ({
      scheme: s,
      elig: evaluateEligibility(s, state.profile),
      calc: s.calculateBenefit(state.profile)
    }));
    const matched = evaluated.filter((e) => e.elig.status === "eligible");
    const verify = evaluated.filter((e) => e.elig.status === "partial");
    const notMatched = evaluated.filter((e) => e.elig.status === "ineligible");

    const diffBullets = [];
    if (new Set(evaluated.map((e) => e.calc.primaryValue)).size > 1) {
      diffBullets.push(
        `<strong>Financial Assistance:</strong> ${evaluated.map((e) => `${e.scheme.shortName} (${e.calc.primaryValue})`).join(" vs ")}`
      );
    }
    if (new Set(evaluated.map((e) => e.elig.label)).size > 1) {
      diffBullets.push(
        `<strong>Eligibility Status:</strong> ${evaluated.map((e) => `${e.scheme.shortName} (${e.elig.label})`).join(" vs ")}`
      );
    }
    if (new Set(evaluated.map((e) => e.scheme.documents.length)).size > 1) {
      diffBullets.push(
        `<strong>Required Documents:</strong> ${evaluated.map((e) => `${e.scheme.shortName} (${e.scheme.documents.length} docs)`).join(" vs ")}`
      );
    }

    winnerEl.innerHTML = `
      <div class="panel-card">
        <h3 style="margin:0 0 10px;">Comparison Results</h3>
        <div style="font-size:0.86rem; display:grid; gap:5px; margin-bottom:10px;">
          <div>✅ <strong>Eligible (matches your details):</strong> ${matched.length ? matched.map((e) => e.scheme.shortName).join(", ") : "None"}</div>
          <div>⚠️ <strong>Needs Verification:</strong> ${verify.length ? verify.map((e) => e.scheme.shortName).join(", ") : "None"}</div>
          <div>❌ <strong>Not Eligible:</strong> ${notMatched.length ? notMatched.map((e) => e.scheme.shortName).join(", ") : "None"}</div>
        </div>
        ${
          diffBullets.length
            ? `<div style="border-top:1px solid var(--border); padding-top:10px; font-size:0.84rem;">
                 <strong>Key Differences:</strong>
                 <ul class="compare-list" style="margin-top:6px;">
                   ${diffBullets.map((b) => `<li>${b}</li>`).join("")}
                 </ul>
               </div>`
            : ""
        }
        <p style="margin:10px 0 0; font-size:0.78rem; color:var(--text-muted);">
          Note: Summary reflects factual differences against your entered details and sample data only.
          It does not recommend one scheme over another — verify rules on official .gov.in portals.
        </p>
      </div>
    `;

    const rows = [
      {
        label: "Category",
        values: selected.map((s) => s.category)
      },
      {
        label: "Your Eligibility",
        values: selected.map((s) => {
          const el = evaluateEligibility(s, state.profile);
          return `<span class="badge ${statusBadgeClass(el.status)}">${el.label}</span>`;
        }),
        plainValues: selected.map((s) => evaluateEligibility(s, state.profile).label)
      },
      {
        label: "Financial Assistance",
        values: selected.map((s) => {
          const c = s.calculateBenefit(state.profile);
          return `<strong>${c.primaryValue}</strong><div style="font-size:0.78rem; color:var(--text-muted);">${c.secondaryValue}</div>`;
        }),
        plainValues: selected.map((s) => s.calculateBenefit(state.profile).primaryValue)
      },
      {
        label: "Benefits",
        values: selected.map(
          (s) => `<ul class="compare-list">${s.highlights.map((h) => `<li>${h}</li>`).join("")}</ul>`
        ),
        plainValues: selected.map((s) => s.highlights.join("|"))
      },
      {
        label: "Benefit Type",
        values: selected.map((s) => s.benefitType)
      },
      {
        label: "Max Limit / Rate",
        values: selected.map((s) => s.maxBenefitLabel)
      },
      {
        label: "Processing Time",
        values: selected.map((s) => s.processingTime)
      },
      {
        label: "Application Mode",
        values: selected.map((s) => s.applicationMode)
      },
      {
        label: "Fee",
        values: selected.map((s) => s.fee)
      },
      {
        label: "Required Documents",
        values: selected.map(
          (s) =>
            `<strong>${s.documents.length} documents</strong><ul class="compare-list">${s.documents
              .map((d) => `<li>${d}</li>`)
              .join("")}</ul>`
        ),
        plainValues: selected.map((s) => String(s.documents.length))
      },
      {
        label: "Key Highlights",
        values: selected.map(
          (s) => `<ul class="compare-list">${s.highlights.map((h) => `<li>${h}</li>`).join("")}</ul>`
        ),
        plainValues: selected.map((s) => s.highlights.join("|"))
      },
      {
        label: "Limitations / Watchouts",
        values: selected.map(
          (s) => `<ul class="compare-list">${s.limitations.map((l) => `<li>${l}</li>`).join("")}</ul>`
        ),
        plainValues: selected.map((s) => s.limitations.join("|"))
      },
      {
        label: "Application Procedure",
        values: selected.map(
          (s) => `<ol class="compare-list">${s.nextSteps.map((st) => `<li>${st}</li>`).join("")}</ol>`
        ),
        plainValues: selected.map((s) => s.nextSteps.join("|"))
      },
      {
        label: "Official Portal",
        values: selected.map(
          (s) =>
            `<a href="${s.officialUrl}" target="_blank" rel="noopener noreferrer">Open official site ↗</a><div style="font-size:0.78rem; color:var(--text-muted);">Helpline: ${s.helpline}</div>`
        ),
        plainValues: selected.map((s) => s.officialUrl)
      }
    ];

    tableWrap.innerHTML = `
      <div class="table-wrap">
        <table class="compare-table">
          <thead>
            <tr>
              <th class="row-label">Criterion</th>
              ${selected
                .map(
                  (s) => `
                  <th>
                    <div>${s.name}</div>
                    <div style="font-size:0.75rem; font-weight:500; color:var(--text-muted);">${s.ministry}</div>
                  </th>`
                )
                .join("")}
            </tr>
          </thead>
          <tbody>
            ${rows
              .map((row) => {
                const compareSet = new Set(row.plainValues || row.values);
                const isDiff = state.highlightDiff && selected.length > 1 && compareSet.size > 1;
                return `
                  <tr class="${isDiff ? "diff-highlight" : ""}">
                    <td class="row-label">${row.label}</td>
                    ${row.values.map((v) => `<td>${v}</td>`).join("")}
                  </tr>
                `;
              })
              .join("")}
          </tbody>
        </table>
      </div>
    `;
  }

  function syncProfileInputs() {
    const nameEl = document.getElementById("inputName");
    if (nameEl) nameEl.value = state.profile.name || "";
    document.getElementById("inputAge").value = state.profile.age;
    document.getElementById("inputIncome").value = state.profile.income;
    document.getElementById("inputGender").value = state.profile.gender;
    document.getElementById("inputOccupation").value = state.profile.occupation;
    const stateEl = document.getElementById("inputState");
    if (stateEl) stateEl.value = state.profile.state || "Tamil Nadu";
    const districtEl = document.getElementById("inputDistrict");
    if (districtEl) districtEl.value = state.profile.district || "";
    document.getElementById("inputLocation").value = state.profile.location;
    document.getElementById("inputFamilySize").value = state.profile.familySize;
    document.getElementById("inputSavings").value = state.profile.monthlySavings;
    document.getElementById("inputLoanNeed").value = state.profile.loanNeed;
    document.getElementById("inputHorizon").value = state.profile.horizonYears;
  }

  function renderCalculator() {
    const list = document.getElementById("calcResultsList");
    const ranked = schemes
      .map((s) => ({
        scheme: s,
        elig: evaluateEligibility(s, state.profile),
        calc: s.calculateBenefit(state.profile)
      }))
      .sort((a, b) => b.elig.score - a.elig.score || b.calc.numericAnnual - a.calc.numericAnnual);

    const eligibleCount = ranked.filter((r) => r.elig.status === "eligible").length;
    document.getElementById("calcSummaryBadge").textContent = `${eligibleCount} direct matches of ${schemes.length}`;

    list.innerHTML = ranked
      .map(({ scheme, elig, calc }) => {
        const inCompare = state.compareIds.includes(scheme.id);
        return `
          <div class="result-row">
            <div class="result-info">
              <div class="tag-row" style="margin-bottom:4px;">
                <span class="badge ${statusBadgeClass(elig.status)}">${elig.label}</span>
                <span class="badge badge-cat">${scheme.category}</span>
              </div>
              <h4>${scheme.name}</h4>
              <p>${calc.formula}</p>
              <div style="display:flex; gap:8px; margin-top:8px; flex-wrap:wrap;">
                <button class="btn btn-outline btn-sm ${inCompare ? "active" : ""}" data-calc-compare="${scheme.id}">
                  ${inCompare ? "✓ In Compare" : "+ Add to Compare"}
                </button>
                <button class="btn btn-primary btn-sm" data-calc-detail="${scheme.id}">Next Steps</button>
              </div>
            </div>
            <div class="result-calc">
              <strong>${calc.primaryValue}</strong>
              <span>${calc.secondaryValue}</span>
            </div>
          </div>
        `;
      })
      .join("");

    list.querySelectorAll("[data-calc-compare]").forEach((btn) =>
      btn.addEventListener("click", () => toggleCompare(btn.getAttribute("data-calc-compare")))
    );
    list.querySelectorAll("[data-calc-detail]").forEach((btn) =>
      btn.addEventListener("click", () => openDetailModal(btn.getAttribute("data-calc-detail")))
    );
  }

  function renderGuide() {
    const activeIds = Array.from(new Set([...state.savedIds, ...state.compareIds]));
    const activeSchemes = activeIds.map(getSchemeById).filter(Boolean);
    const checklistEl = document.getElementById("checklistContainer");
    const stepsEl = document.getElementById("nextStepsContainer");

    if (!activeSchemes.length) {
      document.getElementById("readinessLabel").textContent = "0%";
      document.getElementById("readinessBar").style.width = "0%";
      document.getElementById("readinessSubtext").textContent = "Shortlist or compare schemes to generate your document checklist.";
      checklistEl.innerHTML = `<div class="empty-state"><h3>No schemes shortlisted yet</h3><p>Star or compare schemes from Explore to track your readiness here.</p></div>`;
      stepsEl.innerHTML = "";
      return;
    }

    // Deduplicate documents across shortlisted/compared schemes
    const uniqueDocs = [];
    const seen = new Set();
    activeSchemes.forEach((s) => {
      s.documents.forEach((doc) => {
        if (!seen.has(doc)) {
          seen.add(doc);
          uniqueDocs.push(doc);
        }
      });
    });

    const checkedCount = uniqueDocs.filter((d) => state.checkedDocs[d]).length;
    const pct = uniqueDocs.length ? Math.round((checkedCount / uniqueDocs.length) * 100) : 0;

    document.getElementById("readinessLabel").textContent = `${pct}%`;
    document.getElementById("readinessBar").style.width = `${pct}%`;
    document.getElementById("readinessSubtext").textContent =
      `${checkedCount} of ${uniqueDocs.length} documents ready for: ${activeSchemes.map((s) => s.shortName).join(", ")}`;

    checklistEl.innerHTML = uniqueDocs
      .map((doc) => {
        const checked = Boolean(state.checkedDocs[doc]);
        return `
          <label class="checklist-item ${checked ? "checked" : ""}">
            <input type="checkbox" data-doc="${doc.replace(/"/g, "&quot;")}" ${checked ? "checked" : ""} />
            <span>${doc}</span>
          </label>
        `;
      })
      .join("");

    checklistEl.querySelectorAll("[data-doc]").forEach((cb) => {
      cb.addEventListener("change", () => {
        const docName = cb.getAttribute("data-doc");
        state.checkedDocs[docName] = cb.checked;
        saveState();
        renderGuide();
      });
    });

    stepsEl.innerHTML = activeSchemes
      .map((s) => {
        const isGov = s.officialUrl.includes(".gov.in");
        return `
        <div style="padding:14px; border:1px solid var(--border); border-radius:var(--radius-sm); margin-bottom:12px;">
          <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
            <h4 style="margin:0;">${s.name}</h4>
            <span class="badge ${isGov ? "badge-eligible" : "badge-partial"}">
              ${isGov ? "✓ Verified Source (.gov.in)" : "Official Agency Portal"}
            </span>
          </div>
          <p style="margin:6px 0 8px; font-size:0.81rem; color:var(--text-muted);">
            <strong>Where to apply:</strong> ${s.applicationMode} • <strong>Processing:</strong> ${s.processingTime} • <strong>Helpline:</strong> ${s.helpline}
          </p>
          <strong style="font-size:0.84rem;">How to apply:</strong>
          <ol class="step-list" style="margin-top:4px;">
            ${s.nextSteps.map((step) => `<li>${step}</li>`).join("")}
          </ol>
          <div style="display:flex; flex-wrap:wrap; justify-content:space-between; gap:8px; margin-top:8px; font-size:0.8rem;">
            <a href="${s.officialUrl}" target="_blank" rel="noopener noreferrer" style="font-weight:700;">Official Application Link ↗</a>
            <span style="color:var(--text-muted);">Keep acknowledgement ID safe; avoid unofficial agents.</span>
          </div>
        </div>
      `;
      })
      .join("");
  }

  function openDetailModal(id) {
    const s = getSchemeById(id);
    if (!s) return;
    const elig = evaluateEligibility(s, state.profile);
    const calc = s.calculateBenefit(state.profile);
    const inCompare = state.compareIds.includes(s.id);

    document.getElementById("modalTags").innerHTML = `
      <span class="badge badge-cat">${s.category}</span>
      <span class="badge ${statusBadgeClass(elig.status)}">${elig.label}</span>
    `;
    document.getElementById("modalTitle").textContent = s.name;
    document.getElementById("modalMinistry").textContent = `${s.ministry} • ${s.level}`;

    document.getElementById("modalBody").innerHTML = `
      <div class="modal-section">
        <h4>Purpose</h4>
        <p style="margin:0; font-size:0.94rem;">${s.description}</p>
      </div>
      <div class="modal-section detail-grid">
        <div class="detail-box"><span>Calculated Benefit</span><strong>${calc.primaryValue}</strong></div>
        <div class="detail-box"><span>Processing Time</span><strong>${s.processingTime}</strong></div>
        <div class="detail-box"><span>Application Mode</span><strong>${s.applicationMode}</strong></div>
        <div class="detail-box"><span>Fee</span><strong>${s.fee}</strong></div>
      </div>
      <div class="modal-section">
        <h4>Benefits</h4>
        <ul class="compare-list">
          ${s.highlights.map((h) => `<li>${h}</li>`).join("")}
        </ul>
      </div>
      <div class="modal-section">
        <h4>Eligibility</h4>
        <p style="margin:0 0 8px; font-size:0.88rem;">${s.eligibility.summary}</p>
        <ul class="compare-list">
          ${elig.checks
            .map(
              (c) =>
                `<li>${c.ok === "pass" ? "✅" : c.ok === "partial" ? "⚠️" : "❌"} ${c.label}</li>`
            )
            .join("")}
        </ul>
      </div>
      <div class="modal-section">
        <h4>Required Documents</h4>
        <ul class="compare-list">
          ${s.documents.map((d) => `<li>${d}</li>`).join("")}
        </ul>
      </div>
      <div class="modal-section">
        <h4>Application Procedure</h4>
        <ol class="step-list">
          ${s.nextSteps.map((st) => `<li>${st}</li>`).join("")}
        </ol>
      </div>
      <div style="display:flex; flex-wrap:wrap; gap:10px; justify-content:space-between; align-items:center; padding-top:10px; border-top:1px solid var(--border);">
        <div style="display:flex; gap:8px;">
          <button class="btn btn-outline btn-sm" id="modalBackBtn">← Back</button>
          <a href="${s.officialUrl}" target="_blank" rel="noopener noreferrer" class="btn btn-outline btn-sm">Official Portal ↗</a>
        </div>
        <div style="display:flex; gap:8px; align-items:center;">
          <button class="btn btn-primary btn-sm ${inCompare ? "active" : ""}" id="modalCompareBtn">
            ${inCompare ? "✓ In Compare" : "+ Compare"}
          </button>
        </div>
      </div>
    `;

    document.getElementById("modalBackBtn").addEventListener("click", closeModal);
    document.getElementById("modalCompareBtn").addEventListener("click", () => {
      toggleCompare(s.id);
      openDetailModal(s.id);
    });

    document.getElementById("detailModal").classList.add("open");
  }

  function closeModal() {
    document.getElementById("detailModal").classList.remove("open");
  }

  function buildSchemeCardHtml(s) {
    const elig = evaluateEligibility(s, state.profile);
    const calc = s.calculateBenefit(state.profile);
    const inCompare = state.compareIds.includes(s.id);
    const isSaved = state.savedIds.includes(s.id);

    return `
      <article class="scheme-card">
        <div class="card-top">
          <div class="tag-row">
            <span class="badge badge-cat">${s.category}</span>
            <span class="badge ${statusBadgeClass(elig.status)}">${elig.label}</span>
          </div>
          <button class="bookmark-btn ${isSaved ? "saved" : ""}" data-save="${s.id}" title="${isSaved ? "Remove from Saved" : "Save scheme"}" aria-label="Save ${s.shortName}">
            ${isSaved ? "★" : "☆"}
          </button>
        </div>
        <div>
          <h3>${s.name}</h3>
          <p class="scheme-tagline">${s.tagline}</p>
        </div>
        <div class="benefit-strip">
          <div>
            <div class="label">Estimated Value</div>
            <div class="value">${calc.primaryValue}</div>
          </div>
          <div style="text-align:right;">
            <div class="label">Processing</div>
            <strong style="font-size:0.84rem;">${s.processingTime}</strong>
          </div>
        </div>
        <div class="meta-line">
          <span>🏛️ ${s.level}</span>
          <span>📄 ${s.documents.length} docs</span>
        </div>
        <div class="card-actions">
          <button class="btn btn-primary btn-sm" data-detail="${s.id}">View Details</button>
          <button class="btn btn-outline btn-sm ${inCompare ? "active" : ""}" data-compare="${s.id}">
            ${inCompare ? "✓ Comparing" : "+ Compare"}
          </button>
        </div>
      </article>
    `;
  }

  function wireSchemeCardActions(container) {
    container.querySelectorAll("[data-compare]").forEach((btn) =>
      btn.addEventListener("click", () => toggleCompare(btn.getAttribute("data-compare")))
    );
    container.querySelectorAll("[data-save]").forEach((btn) =>
      btn.addEventListener("click", () => toggleSave(btn.getAttribute("data-save")))
    );
    container.querySelectorAll("[data-detail]").forEach((btn) =>
      btn.addEventListener("click", () => openDetailModal(btn.getAttribute("data-detail")))
    );
  }

  function schemeMatchesQuery(s, q) {
    if (!q) return true;
    const haystack = [
      s.name,
      s.shortName,
      s.category,
      s.ministry,
      s.tagline,
      s.description,
      s.benefitType,
      s.eligibility?.summary || "",
      ...(s.highlights || []),
      ...(s.documents || [])
    ]
      .join(" ")
      .toLowerCase();
    return haystack.includes(q);
  }

  function renderSchemesList() {
    const chipsEl = document.getElementById("schemesTabCategoryChips");
    if (chipsEl) {
      chipsEl.innerHTML = categories
        .map(
          (cat) =>
            `<button class="chip ${state.category === cat ? "active" : ""}" data-stab-cat="${cat}">${cat}</button>`
        )
        .join("");
      chipsEl.querySelectorAll("[data-stab-cat]").forEach((chip) => {
        chip.addEventListener("click", () => {
          state.category = chip.getAttribute("data-stab-cat");
          renderExplore();
          renderSchemesList();
        });
      });
    }

    const el = document.getElementById("allSchemesGrid");
    if (!el) return;
    const q = state.search.trim().toLowerCase();
    const filtered = schemes.filter((s) => {
      const catMatch = state.category === "All" || s.category === state.category;
      return catMatch && schemeMatchesQuery(s, q);
    });
    if (!filtered.length) {
      el.innerHTML = `
        <div class="empty-state" style="grid-column:1/-1;">
          <h3>No schemes found</h3>
          <p>${q ? `No schemes match "${state.search.trim()}". Try a different keyword.` : `No sample schemes found in ${state.category}.`}</p>
        </div>
      `;
      return;
    }
    el.innerHTML = filtered.map(buildSchemeCardHtml).join("");
    wireSchemeCardActions(el);
  }

  function renderSavedList() {
    const el = document.getElementById("savedSchemesGrid");
    if (!el) return;
    const saved = state.savedIds.map(getSchemeById).filter(Boolean);
    if (!saved.length) {
      el.innerHTML = `
        <div class="empty-state" style="grid-column:1/-1;">
          <h3>No saved schemes yet</h3>
          <p>Tap the star icon on any scheme card to save it here for quick access.</p>
        </div>
      `;
      return;
    }
    el.innerHTML = saved.map(buildSchemeCardHtml).join("");
    wireSchemeCardActions(el);
  }

  function renderRecommended() {
    const grid = document.getElementById("recommendedGrid");
    const sub = document.getElementById("recommendedSubtitle");
    if (!grid || !sub) return;
    sub.textContent = `Based on your details: Age ${state.profile.age}, ₹${Number(state.profile.income).toLocaleString("en-IN")}/yr, ${state.profile.location}`;
    const evaluated = schemes.map((s) => ({
      scheme: s,
      elig: evaluateEligibility(s, state.profile)
    }));
    const matches = evaluated.filter((e) => e.elig.status === "eligible");
    const list = (matches.length ? matches : evaluated.filter((e) => e.elig.status === "partial")).slice(0, 3);
    if (!list.length) {
      grid.innerHTML = `<p style="font-size:0.85rem; color:var(--text-muted); margin:0;">No direct matches found yet. Update your profile details to check again.</p>`;
      return;
    }
    grid.innerHTML = list
      .map(({ scheme, elig }) => {
        const passed = elig.checks.filter((c) => c.ok === "pass").map((c) => c.label);
        const reason = passed.length ? passed[0] : "Matches general citizen eligibility criteria.";
        return `
          <div style="border:1px solid var(--border); border-radius:var(--radius-sm); padding:14px; background:var(--bg);">
            <div class="tag-row" style="margin-bottom:6px;">
              <span class="badge ${statusBadgeClass(elig.status)}">${elig.label}</span>
              <span class="badge badge-cat">${scheme.category}</span>
            </div>
            <strong style="display:block; margin-bottom:4px;">${scheme.name}</strong>
            <p style="margin:0 0 10px; font-size:0.8rem; color:var(--text-muted);">💡 Reason: ${reason}</p>
            <button class="btn btn-primary btn-sm" data-rec-detail="${scheme.id}">View Details</button>
          </div>
        `;
      })
      .join("");
    grid.querySelectorAll("[data-rec-detail]").forEach((btn) =>
      btn.addEventListener("click", () => openDetailModal(btn.getAttribute("data-rec-detail")))
    );
  }

  function renderAll() {
    updateCounts();
    renderRecommended();
    renderExplore();
    renderSchemesList();
    renderSavedList();
    renderCompare();
    renderComparisonHistory();
    renderCalculator();
    renderGuide();
  }

  // Event Wiring
  document.getElementById("themeToggle").addEventListener("click", () => {
    state.theme = state.theme === "dark" ? "light" : "dark";
    applyTheme();
    saveState();
  });

  document.querySelectorAll("[data-view]").forEach((btn) =>
    btn.addEventListener("click", () => setView(btn.getAttribute("data-view")))
  );

  document.querySelectorAll("[data-go-view]").forEach((btn) =>
    btn.addEventListener("click", () => setView(btn.getAttribute("data-go-view")))
  );

  document.getElementById("searchInput").addEventListener("input", (e) => {
    state.search = e.target.value;
    const tabInput = document.getElementById("schemesTabSearchInput");
    if (tabInput && tabInput.value !== state.search) tabInput.value = state.search;
    renderExplore();
    renderSchemesList();
  });

  const schemesTabSearch = document.getElementById("schemesTabSearchInput");
  if (schemesTabSearch) {
    schemesTabSearch.addEventListener("input", (e) => {
      state.search = e.target.value;
      const homeInput = document.getElementById("searchInput");
      if (homeInput && homeInput.value !== state.search) homeInput.value = state.search;
      renderExplore();
      renderSchemesList();
    });
  }

  document.getElementById("toggleDiffBtn").addEventListener("click", () => {
    state.highlightDiff = !state.highlightDiff;
    saveState();
    renderCompare();
  });

  document.getElementById("printCompareBtn").addEventListener("click", () => window.print());

  const compareNowBtn = document.getElementById("compareNowBtn");
  if (compareNowBtn) {
    compareNowBtn.addEventListener("click", () => {
      if (state.compareIds.length < 2) {
        showToast("Please select at least 2 schemes to compare.");
        return;
      }
      setView("compare");
    });
  }

  document.getElementById("clearCompareBtn").addEventListener("click", () => {
    state.compareIds = [];
    saveState();
    renderAll();
  });

  document.querySelectorAll("[data-preset]").forEach((btn) =>
    btn.addEventListener("click", () => {
      state.compareIds = btn.getAttribute("data-preset").split(",").slice(0, 3);
      saveState();
      renderAll();
      showToast("Loaded comparison preset");
    })
  );

  const profileForm = document.getElementById("profileForm");
  function readProfileForm() {
    state.profile = {
      name: (document.getElementById("inputName")?.value || "").trim(),
      age: Number(document.getElementById("inputAge").value) || 0,
      income: Number(document.getElementById("inputIncome").value) || 0,
      gender: document.getElementById("inputGender").value,
      occupation: document.getElementById("inputOccupation").value,
      state: document.getElementById("inputState")?.value || "Tamil Nadu",
      district: (document.getElementById("inputDistrict")?.value || "").trim(),
      location: document.getElementById("inputLocation").value,
      familySize: Number(document.getElementById("inputFamilySize").value) || 1,
      monthlySavings: Number(document.getElementById("inputSavings").value) || 250,
      loanNeed: Number(document.getElementById("inputLoanNeed").value) || 50000,
      horizonYears: Number(document.getElementById("inputHorizon").value) || 5
    };
    saveState();
    renderAll();
  }
  function setFieldError(inputId, message) {
    const input = document.getElementById(inputId);
    if (!input) return;
    input.classList.toggle("input-error", Boolean(message));
    let errEl = input.parentElement.querySelector(".field-error");
    if (message) {
      if (!errEl) {
        errEl = document.createElement("span");
        errEl.className = "field-error";
        input.parentElement.appendChild(errEl);
      }
      errEl.textContent = message;
    } else if (errEl) {
      errEl.remove();
    }
  }

  function validateProfileForm() {
    let valid = true;
    const name = (document.getElementById("inputName")?.value || "").trim();
    const ageRaw = (document.getElementById("inputAge").value || "").trim();
    const age = Number(ageRaw);
    const incomeRaw = (document.getElementById("inputIncome").value || "").trim();
    const income = Number(incomeRaw);
    const district = (document.getElementById("inputDistrict")?.value || "").trim();
    const familyRaw = (document.getElementById("inputFamilySize").value || "").trim();
    const familySize = Number(familyRaw);

    if (!name || name.length < 2) {
      setFieldError("inputName", "Full name is required (min 2 characters).");
      valid = false;
    } else {
      setFieldError("inputName", "");
    }

    if (!ageRaw || Number.isNaN(age) || age < 1 || age > 120) {
      setFieldError("inputAge", "Enter a valid age between 1 and 120.");
      valid = false;
    } else {
      setFieldError("inputAge", "");
    }

    if (!incomeRaw || Number.isNaN(income) || income < 0) {
      setFieldError("inputIncome", "Enter a valid non-negative annual income.");
      valid = false;
    } else {
      setFieldError("inputIncome", "");
    }

    if (!district) {
      setFieldError("inputDistrict", "District is required.");
      valid = false;
    } else {
      setFieldError("inputDistrict", "");
    }

    if (!familyRaw || Number.isNaN(familySize) || familySize < 1 || familySize > 20) {
      setFieldError("inputFamilySize", "Enter family size between 1 and 20.");
      valid = false;
    } else {
      setFieldError("inputFamilySize", "");
    }

    return valid;
  }

  const cancelProfileBtn = document.getElementById("cancelProfileBtn");
  if (cancelProfileBtn) {
    cancelProfileBtn.addEventListener("click", () => {
      syncProfileInputs();
      ["inputName", "inputAge", "inputIncome", "inputDistrict", "inputFamilySize"].forEach((id) =>
        setFieldError(id, "")
      );
      showToast("Changes cancelled. Existing profile preserved.");
    });
  }

  // Only overwrite existing saved profile when Save Changes passes validation.
  profileForm.addEventListener("submit", (e) => {
    e.preventDefault();
    if (!validateProfileForm()) {
      showToast("Please fix the highlighted mandatory fields.");
      return;
    }
    readProfileForm();
    showToast("Profile changes saved successfully");
  });

  document.getElementById("resetProfileBtn").addEventListener("click", () => {
    state.profile = { ...defaultProfile };
    syncProfileInputs();
    saveState();
    renderAll();
    showToast("Profile reset to defaults");
  });

  document.getElementById("resetChecklistBtn").addEventListener("click", () => {
    state.checkedDocs = {};
    saveState();
    renderGuide();
    showToast("Document checklist cleared");
  });

  document.getElementById("closeModalBtn").addEventListener("click", closeModal);
  document.getElementById("detailModal").addEventListener("click", (e) => {
    if (e.target.id === "detailModal") closeModal();
  });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") closeModal();
  });

  // Welcome Screen handling
  const welcomeScreen = document.getElementById("welcomeScreen");
  const getStartedBtn = document.getElementById("getStartedBtn");
  if (welcomeScreen && getStartedBtn) {
    getStartedBtn.addEventListener("click", () => {
      welcomeScreen.classList.add("hidden");
    });
  }

  // Notifications & Reminders (Sample initial reminders)
  let notifications = [
    {
      id: "n1",
      title: "PM-JAY e-KYC Reminder",
      message: "Complete Aadhaar e-KYC and keep your Ration Card ready for your saved PM-JAY scheme.",
      type: "Reminder",
      time: "Today",
      read: false
    },
    {
      id: "n2",
      title: "NSP Scholarship Window",
      message: "Sample update: One-Time Registration (OTR) is required before submitting scholarship forms.",
      type: "Update",
      time: "2 days ago",
      read: false
    },
    {
      id: "n3",
      title: "Document Checklist Check",
      message: "Confirm your Income Certificate and Address Proof are up to date.",
      type: "Reminder",
      time: "This week",
      read: true
    }
  ];

  function renderNotifications() {
    const badge = document.getElementById("notifBadge");
    const listEl = document.getElementById("notifList");
    const unread = notifications.filter((n) => !n.read).length;
    if (badge) {
      badge.textContent = unread;
      badge.style.display = unread > 0 ? "inline-grid" : "none";
    }
    if (!listEl) return;
    if (!notifications.length) {
      listEl.innerHTML = `<div class="empty-state"><h3>All Caught Up</h3><p>No active reminders or notifications.</p></div>`;
      return;
    }
    listEl.innerHTML = notifications
      .map(
        (n) => `
        <div style="padding:12px; border:1px solid var(--border); border-radius:var(--radius-sm); margin-bottom:8px; background:${n.read ? "var(--surface)" : "var(--primary-soft)"}; display:flex; justify-content:space-between; gap:10px;">
          <div style="cursor:pointer;" data-read-notif="${n.id}">
            <strong>${n.read ? "" : "• "}${n.title}</strong>
            <p style="margin:3px 0; font-size:0.83rem; color:var(--text-muted);">${n.message}</p>
            <span style="font-size:0.74rem; font-weight:700; color:var(--primary);">${n.type} • ${n.time}</span>
          </div>
          <button class="icon-btn" style="width:30px; height:30px; font-size:0.8rem; flex-shrink:0;" data-del-notif="${n.id}" aria-label="Dismiss">✕</button>
        </div>
      `
      )
      .join("");
    listEl.querySelectorAll("[data-read-notif]").forEach((el) =>
      el.addEventListener("click", () => {
        const item = notifications.find((n) => n.id === el.getAttribute("data-read-notif"));
        if (item) item.read = true;
        renderNotifications();
      })
    );
    listEl.querySelectorAll("[data-del-notif]").forEach((btn) =>
      btn.addEventListener("click", () => {
        notifications = notifications.filter((n) => n.id !== btn.getAttribute("data-del-notif"));
        renderNotifications();
      })
    );
  }

  const notifBtn = document.getElementById("notifBtn");
  const notifModal = document.getElementById("notifModal");
  if (notifBtn && notifModal) {
    notifBtn.addEventListener("click", () => {
      renderNotifications();
      notifModal.classList.add("open");
    });
    document.getElementById("closeNotifModalBtn")?.addEventListener("click", () => notifModal.classList.remove("open"));
    notifModal.addEventListener("click", (e) => {
      if (e.target.id === "notifModal") notifModal.classList.remove("open");
    });
    document.getElementById("markAllNotifBtn")?.addEventListener("click", () => {
      notifications.forEach((n) => (n.read = true));
      renderNotifications();
    });
    document.getElementById("clearAllNotifBtn")?.addEventListener("click", () => {
      notifications = [];
      renderNotifications();
      showToast("All reminders cleared");
    });
    renderNotifications();
  }

  document.getElementById("clearHistoryBtn")?.addEventListener("click", () => {
    state.comparisonHistory = [];
    saveState();
    renderComparisonHistory();
    showToast("Comparison history cleared");
  });

  // Boot
  applyTheme();
  syncProfileInputs();
  renderAll();
})();
