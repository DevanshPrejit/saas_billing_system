/**
 * BillingOps Admin — wired to the Node.js API gateway (js/api.js).
 *
 * Data sources:
 *   GET  /dashboard              → vw_dashboard_summary
 *   GET  /users                  → USERS
 *   GET  /subscriptions/active   → vw_active_subscriptions (ACTIVE + TRIALING)
 *   GET  /invoices/pending       → vw_pending_invoices (OPEN)
 * Actions:
 *   POST /users                  · PUT /users/:id/status
 *   POST /subscriptions          · POST /subscriptions/:id/cancel
 *   POST /invoices/generate      · POST /payments/process
 *   POST /payment-methods
 */

(() => {
  'use strict';

  // Seeded plans (SUBSCRIPTION_PLANS has no GET endpoint yet — static seed data)
  const PLANS = [
    { id: 1, name: 'Free', monthly: 0, yearly: 0, features: ['1,000 API calls', '1 GB storage', '1 team member'] },
    { id: 2, name: 'Starter', monthly: 29, yearly: 290, features: ['50,000 API calls', '20 GB storage', '5 team members'] },
    { id: 3, name: 'Professional', monthly: 99, yearly: 950, features: ['500,000 API calls', '100 GB storage', '20 team members'] },
    { id: 4, name: 'Enterprise', monthly: 499, yearly: 4990, features: ['Unlimited API calls', 'Unlimited storage', 'Unlimited team'] }
  ];

  const state = {
    tab: 'overview',
    users: [],
    subs: [],
    invoices: [],
    dashboard: null,
    log: []
  };

  const $ = (id) => document.getElementById(id);
  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const money = (n) => '$' + Number(n || 0).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  const fmtD = (d) => {
    if (!d) return '—';
    const dt = new Date(d);
    return isNaN(dt) ? '—' : dt.toLocaleDateString(undefined, { month: 'short', day: 'numeric' });
  };

  // ── session API log ────────────────────────────────────────
  function addLog(label, detail, isErr) {
    state.log.unshift({ time: new Date().toTimeString().slice(0, 8), label, detail, isErr });
    state.log = state.log.slice(0, 8);
    renderLog();
  }
  function renderLog() {
    const el = $('log-body');
    if (!state.log.length) { el.innerHTML = '<div style="color:var(--faint2)">No API calls yet.</div>'; return; }
    el.innerHTML = state.log.map((l) =>
      `<div><span class="log-time">${l.time}</span>  <span class="${l.isErr ? 'log-err' : 'log-ok'}">${esc(l.label)}</span> <span>${esc(l.detail)}</span></div>`
    ).join('');
  }

  async function call(label, fn) {
    try {
      const res = await fn();
      document.body.classList.remove('api-down');
      addLog(label, '→ ' + (res && res.message ? res.message : 'OK'));
      return res;
    } catch (err) {
      if (err instanceof TypeError) document.body.classList.add('api-down');
      addLog(label, '→ ' + err.message, true);
      throw err;
    }
  }

  // ── toast ──────────────────────────────────────────────────
  let toastTimer;
  function toast(title, body, isErr) {
    clearTimeout(toastTimer);
    const t = $('toast');
    t.classList.toggle('err', !!isErr);
    $('toast-title').textContent = title;
    $('toast-body').textContent = body;
    t.classList.add('show');
    toastTimer = setTimeout(() => t.classList.remove('show'), 4500);
  }

  // ── loaders ────────────────────────────────────────────────
  async function loadDashboard() {
    try {
      const res = await call('GET /dashboard', () => API.getDashboardMetrics());
      state.dashboard = res.data || {};
      renderDashboard();
    } catch (e) { renderDashboard(); }
  }

  async function loadUsers() {
    try {
      const res = await call('GET /users', () => API.getAllUsers());
      state.users = res.data || [];
      renderUsers();
    } catch (e) {
      $('users-body').innerHTML = `<div class="tstate error">Failed to load users: ${esc(e.message)}</div>`;
    }
  }

  async function loadSubs() {
    try {
      const res = await call('GET /subscriptions/active', () => API.getActiveSubscriptions());
      state.subs = res.data || [];
      renderSubs();
    } catch (e) {
      $('subs-body').innerHTML = `<div class="tstate error">Failed to load subscriptions: ${esc(e.message)}</div>`;
    }
  }

  async function loadInvoices() {
    try {
      const res = await call('GET /invoices/pending', () => API.getPendingInvoices());
      state.invoices = res.data || [];
      renderInvoices();
      renderPendingList();
    } catch (e) {
      $('invoices-body').innerHTML = `<div class="tstate error">Failed to load invoices: ${esc(e.message)}</div>`;
    }
  }

  function refreshAll() { loadDashboard(); loadUsers(); loadSubs(); loadInvoices(); }

  // ── renderers ──────────────────────────────────────────────
  function renderDashboard() {
    const d = state.dashboard || {};
    $('kpi-revenue').textContent = money(d.total_revenue);
    $('kpi-revenue-sub').textContent = money(d.revenue_this_month) + ' this month';
    $('kpi-active').textContent = d.active_subscriptions ?? '—';
    $('kpi-trialing').textContent = (d.trialing_subscriptions ?? 0) + ' trialing';
    $('kpi-pending').textContent = money(d.pending_amount);
    $('kpi-pending-sub').textContent = (d.pending_invoices ?? 0) + ' awaiting payment';
    $('kpi-pastdue').textContent = d.past_due_subscriptions ?? '—';
    $('kpi-pastdue-sub').textContent = (d.failed_payments ?? 0) + ' failed payments · dunning active';

    const rows = [
      ['Total users', d.total_users], ['Active users', d.total_active_users],
      ['Cancelled subscriptions', d.cancelled_subscriptions],
      ['Successful payments', d.successful_payments], ['Failed payments', d.failed_payments]
    ];
    $('totals-body').innerHTML = rows.map(([k, v]) =>
      `<div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid var(--line-soft);font-size:12.5px">
         <span style="color:var(--muted)">${k}</span><span style="font-weight:600">${v ?? '—'}</span>
       </div>`).join('');
  }

  function renderPendingList() {
    const el = $('pending-list');
    const list = state.invoices.slice(0, 4);
    if (!list.length) { el.innerHTML = '<div style="padding:20px 0;font-size:12px;color:var(--muted)">No open invoices — everything is paid.</div>'; return; }
    el.innerHTML = list.map((v) => {
      const overdue = v.payment_status === 'OVERDUE';
      return `<div class="pend-row">
        <div>
          <div class="pend-num">${esc(v.invoice_number)}</div>
          <div class="pend-meta ${overdue ? 'overdue' : ''}">${esc(v.full_name)} · ${overdue ? 'overdue ' + v.days_overdue + 'd' : 'due ' + fmtD(v.due_date)}</div>
        </div>
        <span class="pend-amt">${money(v.total_amount)}</span>
      </div>`;
    }).join('');
  }

  function renderUsers() {
    const el = $('users-body');
    if (!state.users.length) { el.innerHTML = '<div class="tstate">No users found in database.</div>'; return; }
    el.innerHTML = state.users.map((u) => `
      <div class="trow cols-users">
        <span class="mono-cell">${u.user_id}</span>
        <span class="name-cell">${esc(u.full_name)}</span>
        <span class="dim-cell">${esc(u.email)}</span>
        <span class="dim-cell">${esc(u.country || '—')}</span>
        <span><span class="badge ${esc(u.status)}">${esc(u.status)}</span></span>
        <span class="row-actions">
          <button class="btn-ghost" data-act="toggle-user" data-id="${u.user_id}" data-status="${esc(u.status)}">${u.status === 'ACTIVE' ? 'Suspend' : 'Activate'}</button>
          <button class="btn-accent-ghost" data-act="subscribe-user" data-id="${u.user_id}">Subscribe</button>
        </span>
      </div>`).join('');
  }

  function renderSubs() {
    const el = $('subs-body');
    if (!state.subs.length) { el.innerHTML = '<div class="tstate">No active subscriptions.</div>'; return; }
    el.innerHTML = state.subs.map((s) => `
      <div class="trow cols-subs">
        <span class="mono-cell">${s.subscription_id}</span>
        <span class="name-cell">${esc(s.full_name)}</span>
        <span class="dim-cell">${esc(s.plan_name)}</span>
        <span class="dim-cell" style="font-size:12px">${esc(s.billing_cycle || '—')}</span>
        <span><span class="badge ${esc(s.subscription_status)}">${esc(s.subscription_status)}</span></span>
        <span class="dim-cell" style="font-size:12.5px">${fmtD(s.next_billing_date)}</span>
        <span><button class="btn-danger-ghost" data-act="cancel-sub" data-id="${s.subscription_id}">Cancel</button></span>
      </div>`).join('');
  }

  function renderInvoices() {
    const el = $('invoices-body');
    if (!state.invoices.length) { el.innerHTML = '<div class="tstate">No pending invoices. Use “Generate invoice” to create one.</div>'; return; }
    el.innerHTML = state.invoices.map((v) => {
      const overdue = v.payment_status === 'OVERDUE';
      return `<div class="trow cols-invs">
        <span class="mono-cell" style="color:var(--text)">${esc(v.invoice_number)}</span>
        <span class="name-cell">${esc(v.full_name)}</span>
        <span class="dim-cell">${esc(v.plan_name)}</span>
        <span style="font-weight:600">${money(v.total_amount)}</span>
        <span><span class="badge ${overdue ? 'OVERDUE' : 'OPEN'}">${overdue ? 'OVERDUE' : 'OPEN'}</span></span>
        <span class="dim-cell" style="font-size:12.5px;${overdue ? 'color:var(--red-bright)' : ''}">${overdue ? 'overdue ' + v.days_overdue + 'd' : fmtD(v.due_date)}</span>
        <span><button class="btn-pay" data-act="pay-inv" data-id="${v.invoice_id}">Pay</button></span>
      </div>`;
    }).join('');
  }

  function renderPlans() {
    const counts = {};
    state.subs.forEach((s) => { counts[s.plan_name] = (counts[s.plan_name] || 0) + 1; });
    $('plans-grid').innerHTML = PLANS.map((p) => `
      <div class="plan-card ${p.id === 3 ? 'featured' : ''}">
        <div class="plan-head"><span class="plan-name">${p.name}</span><span class="plan-id">plan_id=${p.id}</span></div>
        <div><span class="plan-price">$${p.monthly}</span><span class="plan-cycle"> /mo · $${p.yearly.toLocaleString()} /yr</span></div>
        <div class="plan-features">${p.features.map((f) => `<div class="plan-feature"><span class="tick">✓</span>${f}</div>`).join('')}</div>
        <div class="plan-foot">${counts[p.name] || 0} active subscribers</div>
      </div>`).join('');
  }

  // ── modals ─────────────────────────────────────────────────
  let modalSubmitFn = null;

  function openModal({ title, sql, formHtml, submitLabel, onSubmit }) {
    $('modal-title').textContent = title;
    $('modal-sql').textContent = sql;
    $('modal-form').innerHTML = formHtml;
    $('modal-submit').textContent = submitLabel;
    $('modal-err').classList.remove('show');
    modalSubmitFn = onSubmit;
    $('modal-backdrop').classList.add('open');
  }
  function closeModal() { $('modal-backdrop').classList.remove('open'); modalSubmitFn = null; }
  function modalError(msg) { const e = $('modal-err'); e.textContent = msg; e.classList.add('show'); }

  const fieldSel = (id, label, opts) => `
    <div class="field"><span class="field-label">${label}</span>
      <select id="${id}">${opts.map((o) => `<option value="${esc(o.v)}">${esc(o.l)}</option>`).join('')}</select>
    </div>`;

  function openCreateUser() {
    openModal({
      title: 'Create user',
      sql: 'CALL proc_create_user(p_name, p_email, p_country, :user_id)',
      submitLabel: 'Create user',
      formHtml: `
        <div class="field"><span class="field-label">Full name</span><input id="f-name" placeholder="Jane Doe"></div>
        <div class="field"><span class="field-label">Email</span><input id="f-email" placeholder="jane@example.com"></div>
        <div class="field"><span class="field-label">Country (drives fn_calculate_tax)</span>
          <select id="f-country">
            ${['United States', 'United Kingdom', 'Germany', 'Canada', 'India', 'Australia'].map((c) => `<option>${c}</option>`).join('')}
          </select>
        </div>`,
      onSubmit: async () => {
        const name = $('f-name').value.trim(), email = $('f-email').value.trim(), country = $('f-country').value;
        if (!name || !email) return modalError('Name and email are required.');
        if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return modalError('Invalid email format.');
        const res = await call('POST /users', () => API.createUser(name, email, null, country));
        closeModal();
        toast('User created', `proc_create_user → ${JSON.stringify(res.data)}`);
        loadUsers(); loadDashboard();
      }
    });
  }

  function openSubscribe(userId) {
    const userOpts = state.users.filter((u) => u.status === 'ACTIVE')
      .map((u) => ({ v: u.user_id, l: `${u.full_name} (#${u.user_id})` }));
    if (!userOpts.length) return toast('No active users', 'Create or activate a user first.', true);
    openModal({
      title: 'New subscription',
      sql: 'CALL proc_create_subscription(p_user_id, p_plan_id, :sub_id)',
      submitLabel: 'Create subscription',
      formHtml:
        fieldSel('f-user', 'User (must be ACTIVE)', userOpts) +
        fieldSel('f-plan', 'Plan', PLANS.map((p) => ({ v: p.id, l: `${p.name} — $${p.monthly}/mo` }))),
      onSubmit: async () => {
        const uid = Number($('f-user').value), pid = Number($('f-plan').value);
        try {
          const res = await call('POST /subscriptions', () => API.createSubscription(uid, pid));
          closeModal();
          toast('Subscription created', `proc_create_subscription → ${JSON.stringify(res.data)}`);
          loadSubs(); loadDashboard();
        } catch (e) { modalError(e.message); }
      }
    });
    if (userId) $('f-user').value = String(userId);
  }

  function openGenInvoice() {
    const opts = state.subs.map((s) => ({
      v: s.subscription_id,
      l: `#${s.subscription_id} · ${s.full_name} · ${s.plan_name} ${s.billing_cycle || ''}`
    }));
    if (!opts.length) return toast('No billable subscriptions', 'Create a subscription first.', true);
    openModal({
      title: 'Generate invoice',
      sql: 'CALL proc_generate_invoice(p_subscription_id, :invoice_id)',
      submitLabel: 'Generate',
      formHtml: fieldSel('f-sub', 'Subscription (ACTIVE or TRIALING)', opts) +
        `<div style="font-size:11.5px;color:var(--muted);line-height:1.6">Subtotal, tax (fn_calculate_tax by country) and 15-day due date are computed server-side in proc_generate_invoice.</div>`,
      onSubmit: async () => {
        try {
          const res = await call('POST /invoices/generate', () => API.generateInvoice(Number($('f-sub').value)));
          closeModal();
          toast('Invoice generated', `proc_generate_invoice → ${JSON.stringify(res.data)}`);
          loadInvoices(); loadDashboard();
        } catch (e) { modalError(e.message); }
      }
    });
  }

  function openPay(invoiceId) {
    const inv = state.invoices.find((v) => v.invoice_id === Number(invoiceId)) || state.invoices[0];
    if (!inv) return toast('Nothing to pay', 'No OPEN invoices. Generate one first.', true);
    const opts = state.invoices.map((v) => ({
      v: v.invoice_id, l: `${v.invoice_number} · ${v.full_name} · ${money(v.total_amount)}`
    }));
    openModal({
      title: 'Process payment',
      sql: 'CALL proc_process_payment(p_invoice_id, p_method_id, :payment_id)',
      submitLabel: 'Charge card',
      formHtml:
        fieldSel('f-inv', 'Open invoice', opts) +
        `<div class="field"><span class="field-label">Payment method ID</span>
           <input id="f-method" type="number" placeholder="e.g. 1">
         </div>
         <button type="button" class="add-card-btn" id="f-addcard">+ Add Visa •••• 4242 for this user — proc_add_payment_method</button>
<button type="button" class="add-card-btn" id="f-rzp">Pay with Razorpay (test mode) — real gateway flow</button>`,
      onSubmit: async () => {
        const invId = Number($('f-inv').value);
        const methodId = Number($('f-method').value);
        if (!methodId) return modalError('Enter a payment method ID, or add a card first.');
        const v = state.invoices.find((x) => x.invoice_id === invId);
        try {
          const res = await call('POST /payments/process', () => API.processPayment(invId, methodId, v ? v.total_amount : undefined));
          closeModal();
          toast('Payment processed', `proc_process_payment → ${JSON.stringify(res.data)}`);
          refreshAll();
        } catch (e) { modalError(e.message); }
      }
    });
    $('f-inv').value = String(inv.invoice_id);
    $('f-rzp').addEventListener('click', () => {
      const invId = Number($('f-inv').value);
      const methodId = Number($('f-method').value);
      if (!methodId) return modalError('Enter a payment method ID, or add a card first.');
      closeModal();
      payWithRazorpay(invId, methodId, {
        onDone: (result) => { toast('Razorpay', `Result: ${result}`); refreshAll(); },
        onError: (msg) => toast('Razorpay error', msg, true),
      });
    });
    $('f-addcard').addEventListener('click', async () => {
      const chosen = state.invoices.find((x) => x.invoice_id === Number($('f-inv').value));
      if (!chosen) return;
      try {
        const res = await call('POST /payment-methods', () => API.addPaymentMethod(chosen.user_id, 'Visa', 'stripe', '4242'));
        const newId = res.data && (res.data.paymentMethodId ?? res.data.payment_method_id ?? res.data.id);
        if (newId) $('f-method').value = newId;
        toast('Payment method added', `proc_add_payment_method → ${JSON.stringify(res.data)}`);
      } catch (e) { modalError(e.message); }
    });
  }

  // ── row + table actions (event delegation) ─────────────────
  document.addEventListener('click', async (e) => {
    const btn = e.target.closest('[data-act]');
    if (!btn) return;
    const id = btn.dataset.id;
    if (btn.dataset.act === 'toggle-user') {
      const next = btn.dataset.status === 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE';
      btn.disabled = true; btn.textContent = '…';
      try {
        await call('PUT /users/' + id + '/status', () => API.updateUserStatus(id, next));
        toast('Status updated', `proc_update_user_status(${id}, '${next}')`);
        loadUsers(); loadDashboard();
      } catch (err) { toast('Update failed', err.message, true); loadUsers(); }
    }
    if (btn.dataset.act === 'subscribe-user') openSubscribe(Number(id));
    if (btn.dataset.act === 'cancel-sub') {
      if (!confirm('Cancel subscription #' + id + '? The record is kept — status changes to CANCELLED.')) return;
      btn.disabled = true;
      try {
        await call('POST /subscriptions/' + id + '/cancel', () => API.cancelSubscription(id));
        toast('Subscription cancelled', `proc_cancel_subscription(${id}) — record kept, status changed`);
        loadSubs(); loadDashboard();
      } catch (err) { toast('Cancel failed', err.message, true); btn.disabled = false; }
    }
    if (btn.dataset.act === 'pay-inv') openPay(id);
  });

  // ── tabs + header action ───────────────────────────────────
  const TAB_META = {
    overview: { title: 'Overview', action: '+ New user', onAction: openCreateUser },
    users: { title: 'Users', action: '+ New user', onAction: openCreateUser },
    subs: { title: 'Subscriptions', action: '+ New subscription', onAction: () => openSubscribe(null) },
    invoices: { title: 'Invoices', action: 'Generate invoice', onAction: openGenInvoice },
    plans: { title: 'Plans', action: null }
  };

  function setTab(tab) {
    state.tab = tab;
    document.querySelectorAll('.nav-item').forEach((b) => b.classList.toggle('active', b.dataset.tab === tab));
    document.querySelectorAll('.screen').forEach((s) => s.classList.toggle('active', s.id === 'screen-' + tab));
    const meta = TAB_META[tab];
    $('tab-title').textContent = meta.title;
    $('header-action').style.display = meta.action ? '' : 'none';
    if (meta.action) $('header-action').textContent = meta.action;
    if (tab === 'plans') renderPlans();
  }

  document.querySelectorAll('.nav-item').forEach((b) => b.addEventListener('click', () => setTab(b.dataset.tab)));
  $('header-action').addEventListener('click', () => TAB_META[state.tab].onAction && TAB_META[state.tab].onAction());
  $('go-invoices').addEventListener('click', () => setTab('invoices'));

  $('modal-close').addEventListener('click', closeModal);
  $('modal-cancel').addEventListener('click', closeModal);
  $('modal-backdrop').addEventListener('click', (e) => { if (e.target === $('modal-backdrop')) closeModal(); });
  $('modal-submit').addEventListener('click', async () => {
    if (!modalSubmitFn) return;
    const b = $('modal-submit'); b.disabled = true;
    try { await modalSubmitFn(); }
    catch (err) { modalError(err.message); }
    finally { b.disabled = false; }
  });

  // ── go ─────────────────────────────────────────────────────
  refreshAll();
})();
