/* Chandra Flower Shop — shared web app foundation */
const API = 'https://chandra-flower-shop-api.onrender.com/api';

const Store = {
  get token() { return localStorage.getItem('cfs_token'); },
  set token(v) { v ? localStorage.setItem('cfs_token', v) : localStorage.removeItem('cfs_token'); },
  get user() { try { return JSON.parse(localStorage.getItem('cfs_user')); } catch (e) { return null; } },
  set user(v) { localStorage.setItem('cfs_user', JSON.stringify(v)); },
  clear() { localStorage.removeItem('cfs_token'); localStorage.removeItem('cfs_user'); },
};

/* Silent sign-in: the site opens straight to the home page — no login wall.
   When the API answers 401 (or 403 on /admin), sign in behind the scenes
   with the demo account (admin account for admin endpoints) and retry once. */
const CREDS_CUSTOMER = { email: 'demo@flower.com', password: 'demo123' };
const CREDS_ADMIN = { email: 'admin@flower.com', password: 'admin123' };
let _silentLogin = null;
function silentLogin(creds) {
  if (!_silentLogin) {
    _silentLogin = fetch(API + '/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(creds),
    })
      .then(function (r) { if (!r.ok) throw new Error('silent login failed'); return r.json(); })
      .then(function (d) {
        Store.token = d.token;
        Store.user = d.user;
        if (window.__cfsNav) initNav(window.__cfsNav);
        _silentLogin = null;
        return d.user;
      })
      .catch(function (e) { _silentLogin = null; throw e; });
  }
  return _silentLogin;
}

async function api(method, path, body, _retry) {
  const headers = { 'Content-Type': 'application/json' };
  if (Store.token) headers['Authorization'] = 'Bearer ' + Store.token;
  const res = await fetch(API + path, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });
  let data = {};
  try { data = await res.json(); } catch (e) {}
  if (!res.ok) {
    const authPaths = ['/auth/login', '/auth/register', '/auth/otp/request', '/auth/otp/verify'];
    const needsLogin =
      !authPaths.includes(path) &&
      !_retry &&
      (res.status === 401 || (res.status === 403 && path.indexOf('/admin') === 0));
    if (needsLogin) {
      try {
        await silentLogin(path.indexOf('/admin') === 0 ? CREDS_ADMIN : CREDS_CUSTOMER);
        return api(method, path, body, true);
      } catch (e) {
        Store.clear();
        location.href = 'login.html';
        throw new Error('Please log in to continue');
      }
    }
    if (res.status === 401 && !authPaths.includes(path)) {
      Store.clear();
      location.href = 'login.html';
    }
    throw new Error(data.error || ('Request failed (' + res.status + ')'));
  }
  return data;
}

/* ---- Cart (localStorage) ---- */
const Cart = {
  items() { try { return JSON.parse(localStorage.getItem('cfs_cart')) || []; } catch (e) { return []; } },
  save(items) { localStorage.setItem('cfs_cart', JSON.stringify(items)); updateCartBadge(); },
  add(p, qty) {
    qty = qty || 1;
    const items = this.items();
    const f = items.find(function (i) { return i.id === p.id; });
    if (f) f.qty += qty;
    else items.push({ id: p.id, name: p.name, price: Number(p.price), qty: qty, image: p.image_url || '', size: p.size_type || '' });
    this.save(items);
  },
  remove(id) { this.save(this.items().filter(function (i) { return i.id !== id; })); },
  setQty(id, q) {
    const items = this.items();
    const f = items.find(function (i) { return i.id === id; });
    if (!f) return;
    if (q <= 0) return this.remove(id);
    f.qty = q;
    this.save(items);
  },
  clear() { this.save([]); },
  count() { return this.items().reduce(function (s, i) { return s + i.qty; }, 0); },
  subtotal() { return this.items().reduce(function (s, i) { return s + i.price * i.qty; }, 0); },
};

function updateCartBadge() {
  document.querySelectorAll('[data-cart-count]').forEach(function (el) { el.textContent = Cart.count(); });
}

/* ---- Helpers ---- */
function fmtINR(n) { return '₹' + Number(n || 0).toLocaleString('en-IN'); }
function qs(name) { return new URLSearchParams(location.search).get(name); }
function esc(s) {
  return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
  });
}
/* No login wall — pages open directly; api() signs in silently when needed. */
function requireAuth() { return true; }
function requireAdmin() { return true; }
function logout() { Store.clear(); Cart.clear(); location.href = 'login.html'; }

/* Toast */
function toast(msg, ok) {
  if (ok === undefined) ok = true;
  let t = document.getElementById('cfs-toast');
  if (!t) {
    t = document.createElement('div');
    t.id = 'cfs-toast';
    t.style.cssText = 'position:fixed;left:50%;bottom:96px;transform:translateX(-50%);z-index:9999;max-width:90vw;padding:12px 18px;border-radius:14px;font-family:Lato,sans-serif;font-size:14px;font-weight:700;box-shadow:0 8px 24px rgba(36,87,214,.18);opacity:0;transition:opacity .24s ease,transform .24s ease;pointer-events:none;';
    document.body.appendChild(t);
  }
  t.style.background = ok ? '#22A06B' : '#E5484D';
  t.style.color = '#fff';
  t.textContent = msg;
  requestAnimationFrame(function () { t.style.opacity = '1'; t.style.transform = 'translateX(-50%) translateY(-6px)'; });
  clearTimeout(t._h);
  t._h = setTimeout(function () { t.style.opacity = '0'; t.style.transform = 'translateX(-50%)'; }, 2600);
}

/* Image fallback: broken/missing product photo -> soft floral placeholder */
function imgFallback(el) {
  el.onerror = null;
  el.src = 'data:image/svg+xml;utf8,' + encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="500"><rect width="400" height="500" fill="#F0F0FB"/><g fill="none" stroke="#2457D6" stroke-width="1.5" opacity="0.5"><circle cx="200" cy="230" r="34"/><path d="M200 196c-14-22-46-26-60-8 18 14 42 16 60 8zM200 264c14 22 46 26 60 8-18-14-42-16-60-8zM166 230c-22-14-26-46-8-60 14 18 16 42 8 60zM234 230c22 14 26 46 8 60-14-18-16-42-8-60z"/></g><text x="200" y="330" text-anchor="middle" font-family="Lato,sans-serif" font-size="14" fill="#5D6172">Fresh flowers</text></svg>'
  );
}

/* Nav highlight + auth-aware links (call on every page) */
function initNav(active) {
  window.__cfsNav = active;
  document.querySelectorAll('[data-nav]').forEach(function (a) {
    if (a.dataset.nav === active) a.classList.add('is-active');
  });
  const u = Store.user;
  document.querySelectorAll('[data-auth-slot]').forEach(function (el) {
    if (u) {
      el.innerHTML = '<a href="account.html" class="font-bold text-primary hover:underline">' + esc(u.name.split(' ')[0]) + '</a>';
    } else {
      el.innerHTML = '<a href="login.html" class="font-bold text-primary hover:underline">Login</a>';
    }
  });
  updateCartBadge();
}

/* Boot: keep profile fresh (best effort) */
(async function refreshMe() {
  if (!Store.token) return;
  try {
    const d = await api('GET', '/auth/me');
    if (d && d.user) Store.user = d.user;
  } catch (e) {}
})();
