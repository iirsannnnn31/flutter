/* Pencarian Kost - static web app (GitHub Pages friendly). */
(function () {
  'use strict';

  var OWNER_WA = window.OWNER_WHATSAPP || '628313755507';
  var USERS = window.USERS || [];

  /* ---------------------------------------------------------------- storage */
  var LS = { kosts: 'pk_kosts_v1', orders: 'pk_orders_v1', auth: 'pk_auth_v1' };

  function read(key, fallback) {
    try {
      var raw = localStorage.getItem(key);
      return raw ? JSON.parse(raw) : fallback;
    } catch (e) {
      return fallback;
    }
  }
  function write(key, value) {
    try {
      localStorage.setItem(key, JSON.stringify(value));
    } catch (e) {
      /* ignore quota errors */
    }
  }

  var kosts = read(LS.kosts, null);
  if (!Array.isArray(kosts) || !kosts.length) {
    kosts = (window.SEED_KOSTS || []).map(function (k) {
      return Object.assign({}, k);
    });
  }
  var orders = read(LS.orders, []);
  var auth = read(LS.auth, null);

  function persistKosts() { write(LS.kosts, kosts); }
  function persistOrders() { write(LS.orders, orders); }
  function persistAuth() { write(LS.auth, auth); }

  /* ------------------------------------------------------------------ utils */
  function rupiah(n) { return 'Rp ' + Number(n || 0).toLocaleString('id-ID'); }
  function esc(s) {
    return String(s == null ? '' : s)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }
  function byId(id) {
    for (var i = 0; i < kosts.length; i++) if (kosts[i].id === id) return kosts[i];
    return null;
  }
  function uniqueCities() {
    var seen = {};
    var out = [];
    kosts.forEach(function (k) {
      if (!seen[k.city]) { seen[k.city] = 1; out.push(k.city); }
    });
    return out;
  }
  function waLink(text) {
    return 'https://wa.me/' + OWNER_WA + '?text=' + encodeURIComponent(text || '');
  }
  function ownerPhonePretty() { return '+62 831-3755-507'; }

  function toast(message, kind) {
    var box = document.getElementById('toasts');
    if (!box) { box = document.createElement('div'); box.id = 'toasts'; document.body.appendChild(box); }
    var t = document.createElement('div');
    t.className = 'toast ' + (kind || '');
    t.textContent = message;
    box.appendChild(t);
    setTimeout(function () { t.classList.add('show'); }, 20);
    setTimeout(function () {
      t.classList.remove('show');
      setTimeout(function () { t.remove(); }, 250);
    }, 2600);
  }

  /* ------------------------------------------------------------------ icons */
  var paths = {
    logo: '<path d="M4 21V9l8-6 8 6v12h-5v-7H9v7H4z"/>',
    home: '<path d="M3 11.5 12 4l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1v-8.5z"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
    receipt: '<path d="M6 3h12v18l-3-2-3 2-3-2-3 2V3z"/><path d="M9 8h6M9 12h6"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/>',
    back: '<path d="m15 18-6-6 6-6"/>',
    location: '<path d="M12 21s7-6.2 7-11a7 7 0 1 0-14 0c0 4.8 7 11 7 11z"/><circle cx="12" cy="10" r="2.5"/>',
    arrow: '<path d="M5 12h14M13 6l6 6-6 6"/>',
    check: '<path d="m20 6-11 11-5-5"/>',
    close: '<path d="M6 6l12 12M18 6 6 18"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    edit: '<path d="M4 20h4L20 8l-4-4L4 16v4z"/>',
    trash: '<path d="M4 7h16M9 4h6M7 7l1 13h8l1-13"/>',
    eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
    star: '<path d="m12 3 2.6 5.6 6.1.8-4.5 4.2 1.2 6L12 16.9 6.6 19.6l1.2-6L3.3 9.4l6.1-.8L12 3z"/>',
    shield: '<path d="M12 3 5 6v6c0 4.5 3 7.6 7 9 4-1.4 7-4.5 7-9V6l-7-3z"/><path d="m9 12 2 2 4-4"/>',
    wallet: '<path d="M3 7h16a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7z"/><path d="M3 7V6a2 2 0 0 1 2-2h12"/><circle cx="17" cy="13" r="1.2"/>',
    whatsapp:
      '<path d="M17.47 14.38c-.3-.15-1.76-.87-2.03-.97-.27-.1-.47-.15-.67.15-.2.3-.77.97-.94 1.16-.17.2-.35.22-.64.08-.3-.15-1.26-.46-2.39-1.48-.88-.79-1.48-1.76-1.65-2.06-.17-.3-.02-.46.13-.6.13-.14.3-.35.45-.52.15-.17.2-.3.3-.5.1-.2.05-.37-.03-.52-.07-.15-.67-1.61-.92-2.2-.24-.58-.49-.5-.67-.51h-.57c-.2 0-.52.07-.79.37-.27.3-1.04 1.02-1.04 2.48s1.06 2.88 1.21 3.07c.15.2 2.1 3.2 5.08 4.49.71.3 1.26.49 1.69.62.71.23 1.36.2 1.87.12.57-.09 1.76-.72 2-1.41.25-.7.25-1.29.18-1.41-.08-.13-.27-.2-.57-.35M12.05 21.8a9.87 9.87 0 0 1-5.03-1.38l-.36-.21-3.74.98 1-3.65-.24-.37a9.86 9.86 0 0 1-1.51-5.26c0-5.45 4.44-9.88 9.89-9.88 2.64 0 5.12 1.03 6.99 2.9a9.82 9.82 0 0 1 2.89 6.99c0 5.45-4.44 9.88-9.89 9.88m8.41-18.3A11.82 11.82 0 0 0 12.05 0C5.49 0 .16 5.34.16 11.9c0 2.09.55 4.14 1.59 5.94L.06 24l6.3-1.65a11.88 11.88 0 0 0 5.69 1.45h.01c6.55 0 11.89-5.34 11.89-11.9a11.82 11.82 0 0 0-3.48-8.41Z"/>',
    users: '<circle cx="9" cy="8" r="3.2"/><path d="M3 20c0-3.3 2.7-5 6-5s6 1.7 6 5"/><path d="M16 5.5a3 3 0 0 1 0 5.8M18 20c0-2.4-.8-4-2.2-4.8"/>',
  };
  function icon(name, cls) {
    return '<span class="ic ' + (cls || '') + '"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + (paths[name] || '') + '</svg></span>';
  }

  /* ---------------------------------------------------------------- routing */
  function parseHash() {
    var raw = location.hash.replace(/^#/, '');
    if (!raw) raw = '/home';
    var qi = raw.indexOf('?');
    var path = qi >= 0 ? raw.slice(0, qi) : raw;
    var query = qi >= 0 ? raw.slice(qi + 1) : '';
    var parts = path.split('/').filter(Boolean);
    return { parts: parts, params: new URLSearchParams(query) };
  }
  function navigate(path) {
    if (location.hash === '#' + path) { render(); return; }
    location.hash = '#' + path;
  }

  var searchFilters = { q: '', city: 'Semua Kota', type: 'Semua Tipe', max: 3000000, sort: 'Terbaru' };

  function isLoggedIn() { return !!(auth && auth.username); }
  function isAdmin() { return !!(auth && auth.role === 'admin'); }

  /* --------------------------------------------------------------- fragments */
  function typeClass(type) {
    if (type === 'Putra') return 'putra';
    if (type === 'Putri') return 'putri';
    return 'campur';
  }

  function topBar() {
    var right = isLoggedIn()
      ? '<a class="user-chip" href="#/dashboard" data-action="go" data-to="/dashboard">' +
          '<span class="avatar">' + esc((auth.displayName || 'U').charAt(0)) + '</span>' +
          '<span class="user-name">' + esc(auth.displayName || '') + '</span></a>'
      : '<a class="btn btn-ghost btn-sm" href="#/login" data-action="go" data-to="/login">Masuk</a>';
    return (
      '<header class="topbar"><div class="topbar-inner">' +
        '<a class="brand" href="#/home" data-action="go" data-to="/home">' +
          '<span class="brand-mark">' + icon('logo') + '</span>' +
          '<span class="brand-text">Pencarian <b>Kost</b></span>' +
        '</a>' +
        '<div class="topbar-right">' + right + '</div>' +
      '</div></header>'
    );
  }

  function bottomNav(active) {
    var items = [
      { key: 'home', label: 'Beranda', ic: 'home', to: '/home' },
      { key: 'search', label: 'Cari Kost', ic: 'search', to: '/search' },
      { key: 'orders', label: 'Pesanan', ic: 'receipt', to: '/orders' },
      { key: 'account', label: isLoggedIn() ? 'Dashboard' : 'Masuk', ic: 'user', to: isLoggedIn() ? '/dashboard' : '/login' },
    ];
    return (
      '<nav class="bottomnav" aria-label="Navigasi utama"><div class="bottomnav-inner">' +
        items.map(function (it) {
          var on = it.key === active ? ' active' : '';
          return '<a class="navbtn' + on + '" href="#' + it.to + '" data-action="go" data-to="' + it.to + '">' +
            icon(it.ic) + '<span>' + it.label + '</span></a>';
        }).join('') +
      '</div></nav>'
    );
  }

  function pageHead(title, subtitle, opts) {
    opts = opts || {};
    return (
      '<div class="pagehead">' +
        (opts.back ? '<button class="icon-btn" data-action="back" aria-label="Kembali">' + icon('back') + '</button>' : '') +
        '<div class="pagehead-text"><h1>' + esc(title) + '</h1>' +
        (subtitle ? '<p>' + esc(subtitle) + '</p>' : '') + '</div>' +
        (opts.action || '') +
      '</div>'
    );
  }

  function thumb(imageUrl, alt) {
    return (
      '<div class="thumb">' +
        '<img src="' + esc(imageUrl) + '" alt="' + esc(alt) + '" loading="lazy" onerror="this.style.display=\'none\'">' +
      '</div>'
    );
  }

  function kostCard(k) {
    var chips = k.facilities.slice(0, 3).map(function (f) {
      return '<span class="chip">' + esc(f) + '</span>';
    }).join('');
    return (
      '<article class="kost-card" data-action="detail" data-id="' + k.id + '" tabindex="0" role="link" aria-label="' + esc(k.name) + '">' +
        '<div class="kost-media">' +
          thumb(k.imageUrl, k.name) +
          '<span class="badge ' + typeClass(k.type) + '">' + esc(k.type) + '</span>' +
          (k.isAvailable ? '' : '<span class="badge-full">PENUH</span>') +
        '</div>' +
        '<div class="kost-body">' +
          '<h3>' + esc(k.name) + '</h3>' +
          '<p class="loc">' + icon('location') + '<span>' + esc(k.area) + ', ' + esc(k.city) + '</span></p>' +
          '<div class="chips">' + chips + '</div>' +
          '<div class="kost-price"><span class="price">' + rupiah(k.price) + '</span><span class="per">/bulan</span><span class="go">' + icon('arrow') + '</span></div>' +
        '</div>' +
      '</article>'
    );
  }

  function carouselCard(k) {
    return (
      '<article class="carousel-card" data-action="detail" data-id="' + k.id + '">' +
        thumb(k.imageUrl, k.name) +
        '<div class="carousel-shade"></div>' +
        '<div class="carousel-info">' +
          '<span class="pill">Kost ' + esc(k.type) + '</span>' +
          '<h3>' + esc(k.name) + '</h3>' +
          '<div class="carousel-meta">' +
            '<span class="c-loc">' + icon('location') + '<span>' + esc(k.area) + ', ' + esc(k.city) + '</span></span>' +
            '<strong>' + rupiah(k.price) + '<small>/bulan</small></strong>' +
          '</div>' +
        '</div>' +
      '</article>'
    );
  }

  function footer() {
    return (
      '<footer class="footer">' +
        '<div class="footer-brand">' + icon('logo') + '<span>Pencarian Kost</span></div>' +
        '<p>Temukan kost terbaik dengan mudah dan cepat.</p>' +
        '<small>&copy; 2026 Pencarian Kost. All rights reserved.</small>' +
      '</footer>'
    );
  }

  function cityOptions(selected) {
    return ['Semua Kota'].concat(uniqueCities()).map(function (c) {
      return '<option value="' + esc(c) + '"' + (c === selected ? ' selected' : '') + '>' + esc(c) + '</option>';
    }).join('');
  }
  function typeOptions(selected) {
    return ['Semua Tipe', 'Putra', 'Putri', 'Campur'].map(function (t) {
      return '<option value="' + t + '"' + (t === selected ? ' selected' : '') + '>' + t + '</option>';
    }).join('');
  }

  /* ------------------------------------------------------------------- home */
  function viewHome() {
    var featured = kosts.slice(0, 4);
    var recs = kosts.slice(0, 6);
    return (
      '<section class="hero">' +
        '<div class="hero-inner">' +
          '<span class="hero-eyebrow">' + icon('star') + ' Platform pencarian kost #1</span>' +
          '<h1>Temukan Kost Impianmu</h1>' +
          '<p>Cari kost nyaman, aman, dan sesuai budget di berbagai kota Indonesia.</p>' +
          '<form class="searchbox" id="heroSearch" autocomplete="off">' +
            '<div class="field grow">' + icon('search') + '<input id="heroQ" type="text" placeholder="Cari nama kost atau lokasi..." value="' + esc(searchFilters.q) + '"></div>' +
            '<div class="field"><select id="heroCity">' + cityOptions(searchFilters.city) + '</select></div>' +
            '<div class="field"><select id="heroType">' + typeOptions(searchFilters.type) + '</select></div>' +
            '<button class="btn btn-primary" type="submit">' + icon('search') + '<span>Cari Kost</span></button>' +
          '</form>' +
        '</div>' +
      '</section>' +

      '<section class="section">' +
        sectionHead('Kost Pilihan', 'Rekomendasi terbaik untuk kamu', true) +
        '<div class="carousel" id="carousel">' + featured.map(carouselCard).join('') + '</div>' +
        '<div class="dots" id="dots">' + featured.map(function (_, i) {
          return '<button class="dot' + (i === 0 ? ' active' : '') + '" data-dot="' + i + '" aria-label="Slide ' + (i + 1) + '"></button>';
        }).join('') + '</div>' +
      '</section>' +

      '<section class="features">' +
        '<div class="features-inner">' +
          feature('shield', 'Terverifikasi', 'Data kost dikelola langsung oleh pemilik terpercaya.') +
          feature('search', 'Pencarian Mudah', 'Filter berdasarkan kota, tipe, dan nama kost dengan cepat.') +
          feature('wallet', 'Sesuai Budget', 'Temukan kost dengan harga transparan sesuai kebutuhanmu.') +
        '</div>' +
      '</section>' +

      '<section class="section">' +
        sectionHead('Rekomendasi Untukmu', 'Pilihan kost populer di berbagai kota', true) +
        '<div class="grid">' + recs.map(kostCard).join('') + '</div>' +
      '</section>' +

      footer()
    );
  }

  function sectionHead(title, subtitle, withAction) {
    return (
      '<div class="section-head">' +
        '<div><h2>' + esc(title) + '</h2><p>' + esc(subtitle) + '</p></div>' +
        (withAction ? '<a class="link" href="#/search" data-action="go" data-to="/search">Lihat semua ' + icon('arrow') + '</a>' : '') +
      '</div>'
    );
  }

  function feature(ic, title, desc) {
    return (
      '<div class="feature">' +
        '<span class="feature-ic">' + icon(ic) + '</span>' +
        '<div><h3>' + esc(title) + '</h3><p>' + esc(desc) + '</p></div>' +
      '</div>'
    );
  }

  /* ----------------------------------------------------------------- search */
  function filteredKosts() {
    var q = (searchFilters.q || '').trim().toLowerCase();
    var list = kosts.filter(function (k) {
      var matchQ = !q || k.name.toLowerCase().indexOf(q) >= 0 || k.city.toLowerCase().indexOf(q) >= 0 || k.area.toLowerCase().indexOf(q) >= 0;
      var matchCity = searchFilters.city === 'Semua Kota' || k.city === searchFilters.city;
      var matchType = searchFilters.type === 'Semua Tipe' || k.type === searchFilters.type;
      var matchPrice = Number(k.price) <= Number(searchFilters.max);
      return matchQ && matchCity && matchType && matchPrice;
    });
    switch (searchFilters.sort) {
      case 'Harga Terendah': list.sort(function (a, b) { return a.price - b.price; }); break;
      case 'Harga Tertinggi': list.sort(function (a, b) { return b.price - a.price; }); break;
      case 'Nama A-Z': list.sort(function (a, b) { return a.name.localeCompare(b.name); }); break;
      default: break;
    }
    return list;
  }

  function viewSearch() {
    return (
      '<div class="pagehead">' +
        '<div class="pagehead-text"><h1>Hasil Pencarian Kost</h1><p>Cari dan filter kost sesuai kebutuhanmu.</p></div>' +
      '</div>' +
      '<div class="search-layout">' +
        '<aside class="filters card">' +
          '<div class="card-title">' + icon('search') + '<span>Filter Pencarian</span></div>' +
          '<label class="label">Kata kunci</label>' +
          '<div class="field"><input id="fQ" type="text" placeholder="Nama / lokasi..." value="' + esc(searchFilters.q) + '"></div>' +
          '<label class="label">Kota</label>' +
          '<div class="field"><select id="fCity">' + cityOptions(searchFilters.city) + '</select></div>' +
          '<label class="label">Tipe Kost</label>' +
          '<div class="field"><select id="fType">' + typeOptions(searchFilters.type) + '</select></div>' +
          '<label class="label">Harga maksimal: <b id="maxLabel">' + rupiah(searchFilters.max) + '</b></label>' +
          '<input id="fMax" class="range" type="range" min="500000" max="3000000" step="100000" value="' + searchFilters.max + '">' +
          '<label class="label">Urutkan</label>' +
          '<div class="field"><select id="fSort">' +
            ['Terbaru', 'Harga Terendah', 'Harga Tertinggi', 'Nama A-Z'].map(function (s) {
              return '<option' + (s === searchFilters.sort ? ' selected' : '') + '>' + s + '</option>';
            }).join('') +
          '</select></div>' +
          '<button class="btn btn-outline btn-block" id="fReset">Reset Filter</button>' +
        '</aside>' +
        '<section class="results">' +
          '<div class="results-head"><div><h2 id="resultTitle">Hasil Pencarian</h2><p id="resultCount" class="muted"></p></div></div>' +
          '<div id="resultsGrid" class="grid"></div>' +
        '</section>' +
      '</div>'
    );
  }

  function renderResults() {
    var grid = document.getElementById('resultsGrid');
    var count = document.getElementById('resultCount');
    if (!grid) return;
    var list = filteredKosts();
    if (count) count.textContent = list.length + ' kost ditemukan';
    if (!list.length) {
      grid.innerHTML =
        '<div class="empty">' + icon('search') +
          '<h3>Kost tidak ditemukan</h3><p>Coba ubah kata kunci atau filter pencarian.</p></div>';
      return;
    }
    grid.innerHTML = list.map(kostCard).join('');
  }

  /* ----------------------------------------------------------------- detail */
  function viewDetail(id) {
    var k = byId(id);
    if (!k) return notFound();
    var chips = k.facilities.map(function (f) { return '<span class="chip chip-lg">' + icon('check') + esc(f) + '</span>'; }).join('');
    var similar = kosts.filter(function (x) { return x.id !== k.id; }).slice(0, 3);
    return (
      pageHead(k.name, k.area + ', ' + k.city, { back: true }) +
      '<div class="detail">' +
        '<div class="detail-media">' +
          '<div class="detail-img">' + '<img src="' + esc(k.imageUrl) + '" alt="' + esc(k.name) + '" onerror="this.style.display=\'none\'">' +
            '<span class="badge ' + typeClass(k.type) + ' bad-lg">Kost ' + esc(k.type) + '</span>' +
            '<span class="status-pill ' + (k.isAvailable ? 'ok' : 'no') + '">' + (k.isAvailable ? 'Tersedia' : 'Penuh') + '</span>' +
          '</div>' +
        '</div>' +
        '<div class="detail-main">' +
          '<div class="detail-top">' +
            '<div><h1>' + esc(k.name) + '</h1>' +
              '<p class="loc">' + icon('location') + '<span>' + esc(k.area) + ', ' + esc(k.city) + '</span></p></div>' +
            '<div class="detail-price"><strong>' + rupiah(k.price) + '</strong><span>per bulan</span></div>' +
          '</div>' +
          '<p class="detail-desc">' + esc(k.description) + '</p>' +
          '<h2 class="sub">Fasilitas</h2>' +
          '<div class="chips">' + chips + '</div>' +
          '<div class="owner-card">' +
            '<div class="owner-ic">' + icon('whatsapp') + '</div>' +
            '<div class="owner-text"><strong>Hubungi Pemilik Kost</strong><span>WhatsApp: ' + ownerPhonePretty() + '</span></div>' +
            '<a class="btn btn-wa" href="' + waLink('Halo, saya tertarik dengan ' + k.name + ' di ' + k.area + ', ' + k.city + '. Apakah masih tersedia?') + '" target="_blank" rel="noopener">' + icon('whatsapp') + '<span>Chat WA</span></a>' +
          '</div>' +
          '<div class="detail-actions">' +
            '<button class="btn btn-primary btn-lg" data-action="booking" data-id="' + k.id + '">' + icon('receipt') + '<span>Pesan &amp; Bayar</span></button>' +
            '<a class="btn btn-outline btn-lg" href="' + waLink('Halo, saya ingin bertanya tentang ' + k.name + '.') + '" target="_blank" rel="noopener">' + icon('whatsapp') + '<span>Tanya Pemilik</span></a>' +
          '</div>' +
        '</div>' +
      '</div>' +
      (similar.length ? '<section class="section">' + sectionHead('Kost Lainnya', 'Mungkin kamu juga suka', false) + '<div class="grid">' + similar.map(kostCard).join('') + '</div></section>' : '')
    );
  }

  /* ---------------------------------------------------------------- booking */
  function viewBooking(id) {
    var k = byId(id);
    if (!k) return notFound();
    var today = new Date().toISOString().slice(0, 10);
    return (
      pageHead('Detail Pembelian', 'Lengkapi data dan selesaikan pembayaran', { back: true }) +
      '<div class="booking">' +
        '<form class="booking-form card" id="bookingForm" data-kost="' + k.id + '">' +
          '<h2 class="sub">Data Penyewa</h2>' +
          '<label class="label">Nama lengkap</label>' +
          '<div class="field"><input id="bName" type="text" required placeholder="Nama sesuai KTP"></div>' +
          '<label class="label">Nomor WhatsApp</label>' +
          '<div class="field"><input id="bWa" type="tel" required placeholder="08xxxxxxxxxx"></div>' +
          '<div class="row2">' +
            '<div><label class="label">Tanggal masuk</label><div class="field"><input id="bDate" type="date" required value="' + today + '"></div></div>' +
            '<div><label class="label">Durasi sewa</label><div class="field"><select id="bMonths">' +
              [1, 3, 6, 12].map(function (m) { return '<option value="' + m + '">' + m + ' bulan</option>'; }).join('') +
            '</select></div></div>' +
          '</div>' +
          '<label class="label">Catatan (opsional)</label>' +
          '<div class="field"><textarea id="bNote" rows="2" placeholder="Misalnya: kamar lantai 2, dsb."></textarea></div>' +
          '<h2 class="sub">Metode Pembayaran</h2>' +
          '<label class="pay-option">' +
            '<input type="radio" name="pay" value="QRIS" checked>' +
            '<span class="pay-ic">' + icon('wallet') + '</span>' +
            '<span class="pay-text"><strong>QRIS</strong><small>Scan dengan aplikasi e-wallet atau m-banking apa pun</small></span>' +
            '<span class="pay-badge">Instan</span>' +
          '</label>' +
          '<button class="btn btn-primary btn-lg btn-block" type="submit" id="bookingSubmit">' + icon('check') + '<span>Konfirmasi &amp; Buat Pesanan</span></button>' +
          '<p class="fine">Dengan melanjutkan, kamu menyetujui syarat &amp; ketentuan Pencarian Kost.</p>' +
        '</form>' +

        '<aside class="booking-side">' +
          '<div class="card summary">' +
            '<h2 class="sub">Ringkasan Pesanan</h2>' +
            '<div class="summary-kost">' +
              '<div class="summary-thumb">' + thumb(k.imageUrl, k.name) + '</div>' +
              '<div><strong>' + esc(k.name) + '</strong><span>' + esc(k.area) + ', ' + esc(k.city) + '</span></div>' +
            '</div>' +
            '<div class="summary-row"><span>Harga / bulan</span><b id="sPrice">' + rupiah(k.price) + '</b></div>' +
            '<div class="summary-row"><span>Durasi</span><b id="sDur">1 bulan</b></div>' +
            '<div class="summary-row"><span>Biaya layanan</span><b class="free">Gratis</b></div>' +
            '<div class="summary-total"><span>Total bayar</span><strong id="sTotal">' + rupiah(k.price) + '</strong></div>' +
          '</div>' +

          '<div class="qris-card" id="qrisCard">' +
            '<div class="qris-head"><span class="qris-logo">QRIS</span><span class="qris-badge">CONTOH</span></div>' +
            '<p class="qris-merchant">Pencarian Kost</p>' +
            '<p class="qris-nmid">NMID: ID1234567890123</p>' +
            '<div class="qris-canvas-wrap">' +
              '<canvas id="qrisCanvas" width="520" height="520"></canvas>' +
              '<span class="qris-center">QRIS</span>' +
            '</div>' +
            '<p class="qris-amount-label">Nominal pembayaran</p>' +
            '<p class="qris-amount" id="qrisAmount">' + rupiah(k.price) + '</p>' +
            '<p class="qris-hint">Scan QR ini dengan aplikasi pembayaran. Ini adalah contoh QRIS untuk demo.</p>' +
          '</div>' +
        '</aside>' +
      '</div>'
    );
  }

  function monthsNow() {
    var el = document.getElementById('bMonths');
    return el ? parseInt(el.value, 10) || 1 : 1;
  }

  function updateBookingTotals() {
    var form = document.getElementById('bookingForm');
    if (!form) return;
    var k = byId(form.getAttribute('data-kost'));
    if (!k) return;
    var months = monthsNow();
    var total = k.price * months;
    var t = document.getElementById('sTotal');
    var d = document.getElementById('sDur');
    var qa = document.getElementById('qrisAmount');
    if (d) d.textContent = months + ' bulan';
    if (t) t.textContent = rupiah(total);
    if (qa) qa.textContent = rupiah(total);
    if (window.__qrisRedraw) window.__qrisRedraw(total);
  }

  /* ------------------------------------------------------------------ order */
  function newOrderId() {
    return 'INV' + Date.now().toString().slice(-8) + Math.floor(Math.random() * 90 + 10);
  }

  function viewOrders() {
    if (!orders.length) {
      return pageHead('Pesanan Saya', 'Riwayat pembelian kost', {}) +
        '<div class="empty big">' + icon('receipt') + '<h3>Belum ada pesanan</h3><p>Pesanan yang kamu buat akan muncul di sini.</p>' +
        '<a class="btn btn-primary" href="#/search" data-action="go" data-to="/search">' + icon('search') + '<span>Cari Kost</span></a></div>';
    }
    var list = orders.slice().reverse().map(function (o) {
      return (
        '<article class="order-card card" data-action="order" data-id="' + esc(o.id) + '">' +
          '<div class="order-thumb">' + thumb(o.imageUrl, o.kostName) + '</div>' +
          '<div class="order-body">' +
            '<div class="order-top"><strong>' + esc(o.kostName) + '</strong>' + statusPill(o.status) + '</div>' +
            '<p class="muted small">' + esc(o.id) + ' &middot; ' + esc(o.date) + '</p>' +
            '<div class="order-foot"><span>' + o.months + ' bulan &middot; ' + esc(o.name) + '</span><b>' + rupiah(o.total) + '</b></div>' +
          '</div>' +
        '</article>'
      );
    }).join('');
    return pageHead('Pesanan Saya', orders.length + ' pesanan', {}) + '<div class="orders">' + list + '</div>';
  }

  function statusPill(status) {
    var cls = status === 'Menunggu Konfirmasi' ? 'wait' : status === 'Selesai' ? 'done' : 'wait';
    return '<span class="status-pill ' + cls + '">' + esc(status) + '</span>';
  }

  function viewOrder(id) {
    var o = null;
    for (var i = 0; i < orders.length; i++) if (orders[i].id === id) o = orders[i];
    if (!o) return notFound();
    return (
      pageHead('Detail Pembelian', 'Bukti & status pesanan kamu', { back: true }) +
      '<div class="order-detail">' +
        '<div class="card receipt">' +
          '<div class="receipt-head">' +
            '<div><p class="muted small">Nomor Pesanan</p><h2>' + esc(o.id) + '</h2></div>' +
            statusPill(o.status) +
          '</div>' +
          '<div class="summary-kost">' +
            '<div class="summary-thumb">' + thumb(o.imageUrl, o.kostName) + '</div>' +
            '<div><strong>' + esc(o.kostName) + '</strong><span>' + esc(o.area) + ', ' + esc(o.city) + '</span></div>' +
          '</div>' +
          '<div class="kv"><span>Nama penyewa</span><b>' + esc(o.name) + '</b></div>' +
          '<div class="kv"><span>WhatsApp</span><b>' + esc(o.wa) + '</b></div>' +
          '<div class="kv"><span>Tanggal masuk</span><b>' + esc(o.checkIn) + '</b></div>' +
          '<div class="kv"><span>Durasi</span><b>' + o.months + ' bulan</b></div>' +
          '<div class="kv"><span>Metode</span><b>' + esc(o.method) + '</b></div>' +
          '<div class="kv"><span>Dibuat</span><b>' + esc(o.date) + '</b></div>' +
          '<div class="summary-total"><span>Total</span><strong>' + rupiah(o.total) + '</strong></div>' +
          '<div class="receipt-actions">' +
            '<a class="btn btn-wa" href="' + waLink('Konfirmasi pesanan ' + o.id + ' - ' + o.kostName + ' (' + o.months + ' bulan) a/n ' + o.name + '. Total ' + rupiah(o.total) + '.') + '" target="_blank" rel="noopener">' + icon('whatsapp') + '<span>Konfirmasi ke Pemilik</span></a>' +
            '<a class="btn btn-outline" href="#/orders" data-action="go" data-to="/orders">Lihat Semua Pesanan</a>' +
          '</div>' +
        '</div>' +
        '<div class="qris-card" id="qrisCard">' +
          '<div class="qris-head"><span class="qris-logo">QRIS</span><span class="qris-badge">CONTOH</span></div>' +
          '<p class="qris-merchant">Pencarian Kost</p>' +
          '<p class="qris-nmid">NMID: ID1234567890123</p>' +
          '<div class="qris-canvas-wrap"><canvas id="qrisCanvas" width="520" height="520"></canvas><span class="qris-center">QRIS</span></div>' +
          '<p class="qris-amount-label">Nominal pembayaran</p>' +
          '<p class="qris-amount" id="qrisAmount">' + rupiah(o.total) + '</p>' +
          '<p class="qris-hint">Scan QR ini dengan aplikasi pembayaran. Ini adalah contoh QRIS untuk demo.</p>' +
          '<button class="btn btn-primary btn-block" id="payDone">' + icon('check') + '<span>Tandai Sudah Dibayar</span></button>' +
        '</div>' +
      '</div>'
    );
  }

  /* ------------------------------------------------------------------ login */
  function viewLogin() {
    if (isLoggedIn()) {
      return pageHead('Akun', 'Kamu sudah masuk', {}) +
        '<div class="empty">' + icon('user') + '<h3>Halo, ' + esc(auth.displayName) + '</h3>' +
        '<p>Kamu masuk sebagai ' + (isAdmin() ? 'Admin' : 'Pemilik Kost') + '.</p>' +
        '<a class="btn btn-primary" href="#/dashboard" data-action="go" data-to="/dashboard">Buka Dashboard</a></div>';
    }
    return (
      pageHead('Masuk', 'Kelola data kost Anda', { back: true }) +
      '<div class="auth">' +
        '<div class="auth-info">' +
          '<span class="auth-ic">' + icon('logo') + '</span>' +
          '<h1>Pencarian Kost</h1>' +
          '<p>Masuk untuk mengelola data kost Anda. Platform ini mendukung dua peran: Admin dan Pemilik Kost.</p>' +
          '<div class="auth-row">' + icon('shield') + '<div><strong>Admin</strong><span>Kelola seluruh data kost dan pantau listing.</span></div></div>' +
          '<div class="auth-row">' + icon('logo') + '<div><strong>Pemilik Kost</strong><span>Tambah dan kelola kost milik Anda sendiri.</span></div></div>' +
          '<div class="demo-box"><b>Akun demo:</b><br>Admin: admin / admin123<br>Pemilik: owner1 / owner123</div>' +
        '</div>' +
        '<form class="card auth-form" id="loginForm">' +
          '<h2>Masuk ke Akun</h2>' +
          '<p class="muted">Silakan pilih role dan masukkan kredensial Anda.</p>' +
          '<label class="label">Masuk sebagai</label>' +
          '<div class="role-row">' +
            '<label class="role-card"><input type="radio" name="role" value="owner" checked><span>' + icon('logo') + '<b>Pemilik Kost</b></span></label>' +
            '<label class="role-card"><input type="radio" name="role" value="admin"><span>' + icon('shield') + '<b>Admin</b></span></label>' +
          '</div>' +
          '<label class="label">Username</label>' +
          '<div class="field">' + icon('user') + '<input id="lUser" type="text" required placeholder="Masukkan username"></div>' +
          '<label class="label">Password</label>' +
          '<div class="field">' + icon('shield') + '<input id="lPass" type="password" required placeholder="Masukkan password"></div>' +
          '<p class="form-error" id="loginError"></p>' +
          '<button class="btn btn-primary btn-block btn-lg" type="submit">Masuk</button>' +
        '</form>' +
      '</div>'
    );
  }

  /* -------------------------------------------------------------- dashboard */
  function visibleKosts() {
    if (isAdmin()) return kosts.slice();
    return kosts.filter(function (k) { return k.ownerUsername === auth.username; });
  }

  function viewDashboard() {
    if (!isLoggedIn()) {
      return pageHead('Dashboard', 'Silakan masuk terlebih dahulu', { back: true }) +
        '<div class="empty">' + icon('user') + '<h3>Belum masuk</h3><p>Masuk untuk mengakses dashboard.</p>' +
        '<a class="btn btn-primary" href="#/login" data-action="go" data-to="/login">Masuk</a></div>';
    }
    var mine = visibleKosts();
    var available = mine.filter(function (k) { return k.isAvailable; }).length;
    var rows = mine.map(function (k) {
      return (
        '<tr>' +
          '<td><div class="tbl-kost"><span class="tbl-thumb">' + thumb(k.imageUrl, k.name) + '</span><b>' + esc(k.name) + '</b></div></td>' +
          '<td>' + esc(k.area) + ', ' + esc(k.city) + '</td>' +
          '<td><span class="badge ' + typeClass(k.type) + '">' + esc(k.type) + '</span></td>' +
          '<td>' + rupiah(k.price) + '</td>' +
          '<td>' + (k.isAvailable ? '<span class="status-pill ok">Tersedia</span>' : '<span class="status-pill no">Penuh</span>') + '</td>' +
          '<td class="tbl-actions">' +
            '<button class="icon-btn sm" data-action="detail" data-id="' + k.id + '" title="Lihat">' + icon('eye') + '</button>' +
            '<button class="icon-btn sm" data-action="edit" data-id="' + k.id + '" title="Edit">' + icon('edit') + '</button>' +
            '<button class="icon-btn sm danger" data-action="delete" data-id="' + k.id + '" title="Hapus">' + icon('trash') + '</button>' +
          '</td>' +
        '</tr>'
      );
    }).join('');

    return (
      pageHead(isAdmin() ? 'Dashboard Admin' : 'Dashboard Pemilik', 'Halo ' + esc(auth.displayName) + ', kelola data kost di sini.', {
        action: '<button class="btn btn-primary" data-action="add">' + icon('plus') + '<span>Tambah Kost</span></button>',
      }) +
      '<div class="stats">' +
        stat('Total Kost', mine.length, 'logo', 'green') +
        stat('Tersedia', available, 'check', 'green') +
        stat('Penuh', mine.length - available, 'close', 'orange') +
        stat('Peran', isAdmin() ? 'Admin' : 'Pemilik', 'user', 'blue') +
      '</div>' +
      '<div class="card table-card">' +
        '<div class="table-head"><h2>Daftar Kost</h2></div>' +
        '<div class="table-wrap">' +
          (mine.length
            ? '<table class="data-table"><thead><tr><th>Nama Kost</th><th>Lokasi</th><th>Tipe</th><th>Harga/Bulan</th><th>Status</th><th>Aksi</th></tr></thead><tbody>' + rows + '</tbody></table>'
            : '<div class="empty">' + icon('logo') + '<h3>Belum ada data kost</h3><p>Klik "Tambah Kost" untuk menambahkan data.</p></div>') +
        '</div>' +
      '</div>' +
      '<button class="btn btn-outline btn-block logout-btn" data-action="logout">' + icon('user') + '<span>Keluar Akun</span></button>' +
      kostDialog()
    );
  }

  function stat(label, value, ic, color) {
    return (
      '<div class="stat">' +
        '<span class="stat-ic ' + color + '">' + icon(ic) + '</span>' +
        '<div><strong>' + esc(value) + '</strong><span>' + esc(label) + '</span></div>' +
      '</div>'
    );
  }

  function kostDialog() {
    return (
      '<dialog class="modal" id="kostDialog">' +
        '<form id="kostForm" autocomplete="off">' +
          '<div class="modal-head"><h2 id="kostFormTitle">Tambah Kost</h2>' +
            '<button type="button" class="icon-btn" data-action="closeModal">' + icon('close') + '</button></div>' +
          '<input type="hidden" id="kId">' +
          '<label class="label">Nama Kost</label><div class="field"><input id="kName" required></div>' +
          '<div class="row2">' +
            '<div><label class="label">Kota</label><div class="field"><input id="kCity" required></div></div>' +
            '<div><label class="label">Area</label><div class="field"><input id="kArea" required></div></div>' +
          '</div>' +
          '<div class="row2">' +
            '<div><label class="label">Harga / bulan</label><div class="field"><input id="kPrice" type="number" min="0" required></div></div>' +
            '<div><label class="label">Tipe</label><div class="field"><select id="kType"><option>Putra</option><option>Putri</option><option>Campur</option></select></div></div>' +
          '</div>' +
          '<label class="label">Deskripsi</label><div class="field"><textarea id="kDesc" rows="2"></textarea></div>' +
          '<label class="label">Fasilitas (pisahkan dengan koma)</label><div class="field"><input id="kFac" placeholder="WiFi, AC, Kamar Mandi Dalam"></div>' +
          '<label class="label">URL Gambar (opsional)</label><div class="field"><input id="kImg" placeholder="https://..."></div>' +
          '<label class="switch-row"><input type="checkbox" id="kAvail" checked><span>Tersedia</span></label>' +
          '<div class="modal-actions">' +
            '<button type="button" class="btn btn-outline" data-action="closeModal">Batal</button>' +
            '<button type="submit" class="btn btn-primary">Simpan</button>' +
          '</div>' +
        '</form>' +
      '</dialog>'
    );
  }

  function openKostForm(id) {
    var dlg = document.getElementById('kostDialog');
    if (!dlg) return;
    var k = id ? byId(id) : null;
    document.getElementById('kostFormTitle').textContent = k ? 'Edit Kost' : 'Tambah Kost';
    document.getElementById('kId').value = k ? k.id : '';
    document.getElementById('kName').value = k ? k.name : '';
    document.getElementById('kCity').value = k ? k.city : '';
    document.getElementById('kArea').value = k ? k.area : '';
    document.getElementById('kPrice').value = k ? k.price : '';
    document.getElementById('kType').value = k ? k.type : 'Campur';
    document.getElementById('kDesc').value = k ? k.description : '';
    document.getElementById('kFac').value = k ? k.facilities.join(', ') : '';
    document.getElementById('kImg').value = k ? k.imageUrl : '';
    document.getElementById('kAvail').checked = k ? k.isAvailable : true;
    if (typeof dlg.showModal === 'function') dlg.showModal();
    else dlg.setAttribute('open', '');
  }

  function saveKostForm(e) {
    e.preventDefault();
    var id = document.getElementById('kId').value;
    var data = {
      name: document.getElementById('kName').value.trim(),
      city: document.getElementById('kCity').value.trim(),
      area: document.getElementById('kArea').value.trim(),
      price: parseInt(document.getElementById('kPrice').value, 10) || 0,
      type: document.getElementById('kType').value,
      description: document.getElementById('kDesc').value.trim(),
      facilities: document.getElementById('kFac').value.split(',').map(function (s) { return s.trim(); }).filter(Boolean),
      imageUrl: document.getElementById('kImg').value.trim() || 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=1200&q=80&auto=format&fit=crop',
      isAvailable: document.getElementById('kAvail').checked,
    };
    if (id) {
      var k = byId(id);
      if (k) Object.assign(k, data);
    } else {
      kosts.unshift(Object.assign({
        id: 'k' + Date.now(),
        ownerUsername: auth.username,
      }, data));
    }
    persistKosts();
    closeModal();
    toast(id ? 'Kost berhasil diperbarui.' : 'Kost berhasil ditambahkan.');
    render();
  }

  function closeModal() {
    var dlg = document.getElementById('kostDialog');
    if (!dlg) return;
    if (typeof dlg.close === 'function') dlg.close();
    else dlg.removeAttribute('open');
  }

  /* ----------------------------------------------------------- qris drawing */
  function hashStr(str) {
    var h = 2166136261;
    for (var i = 0; i < str.length; i++) {
      h ^= str.charCodeAt(i);
      h = Math.imul(h, 16777619);
    }
    return h >>> 0;
  }
  function mulberry32(a) {
    return function () {
      a |= 0; a = (a + 0x6D2B79F5) | 0;
      var t = Math.imul(a ^ (a >>> 15), 1 | a);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }
  function drawQris(canvas, seedValue) {
    if (!canvas || !canvas.getContext) return;
    var ctx = canvas.getContext('2d');
    var size = canvas.width;
    var N = 33;
    var cell = size / N;
    ctx.clearRect(0, 0, size, size);
    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, size, size);

    var rnd = mulberry32(hashStr(String(seedValue)));
    function inFinder(r, c) {
      return (r < 7 && c < 7) || (r < 7 && c >= N - 7) || (r >= N - 7 && c < 7);
    }
    function inCenter(r, c) {
      return r >= 13 && r <= 19 && c >= 13 && c <= 19;
    }
    ctx.fillStyle = '#101615';
    for (var r = 0; r < N; r++) {
      for (var c = 0; c < N; c++) {
        if (inFinder(r, c) || inCenter(r, c)) continue;
        if (rnd() > 0.54) {
          ctx.fillRect(c * cell, r * cell, Math.ceil(cell), Math.ceil(cell));
        }
      }
    }
    function finder(r, c) {
      ctx.fillStyle = '#101615';
      ctx.fillRect(c * cell, r * cell, 7 * cell, 7 * cell);
      ctx.fillStyle = '#ffffff';
      ctx.fillRect((c + 1) * cell, (r + 1) * cell, 5 * cell, 5 * cell);
      ctx.fillStyle = '#101615';
      ctx.fillRect((c + 2) * cell, (r + 2) * cell, 3 * cell, 3 * cell);
    }
    finder(0, 0);
    finder(0, N - 7);
    finder(N - 7, 0);
  }

  function initQris(canvasId, seed) {
    var canvas = document.getElementById(canvasId);
    if (!canvas) return;
    drawQris(canvas, seed);
    window.__qrisRedraw = function (val) { drawQris(canvas, val); };
  }

  /* --------------------------------------------------------------- notfound */
  function notFound() {
    return pageHead('Tidak Ditemukan', '', { back: true }) +
      '<div class="empty">' + icon('search') + '<h3>Data tidak ditemukan</h3><p>Halaman atau kost yang kamu cari tidak tersedia.</p>' +
      '<a class="btn btn-primary" href="#/home" data-action="go" data-to="/home">Kembali ke Beranda</a></div>';
  }

  /* ----------------------------------------------------------------- render */
  function render() {
    var route = parseHash();
    var page = route.parts[0] || 'home';
    var id = route.parts[1];
    var content = '';
    var active = 'home';

    if (page === 'search') {
      if (route.params.has('q')) searchFilters.q = route.params.get('q') || '';
      if (route.params.has('city')) searchFilters.city = route.params.get('city') || 'Semua Kota';
      if (route.params.has('type')) searchFilters.type = route.params.get('type') || 'Semua Tipe';
      content = viewSearch();
      active = 'search';
    } else if (page === 'detail') {
      content = viewDetail(id);
      active = 'search';
    } else if (page === 'booking') {
      content = viewBooking(id);
      active = 'search';
    } else if (page === 'order') {
      content = viewOrder(id);
      active = 'orders';
    } else if (page === 'orders') {
      content = viewOrders();
      active = 'orders';
    } else if (page === 'login') {
      content = viewLogin();
      active = 'account';
    } else if (page === 'dashboard') {
      content = viewDashboard();
      active = 'account';
    } else {
      content = viewHome();
      active = 'home';
    }

    var app = document.getElementById('app');
    app.innerHTML = topBar() + '<main class="page">' + content + '</main>' + bottomNav(active);
    window.scrollTo(0, 0);
    afterRender(page, route);
  }

  /* ---------------------------------------------------------- after-render */
  function afterRender(page, route) {
    if (page === 'home') {
      var form = document.getElementById('heroSearch');
      if (form) {
        form.addEventListener('submit', function (e) {
          e.preventDefault();
          searchFilters.q = document.getElementById('heroQ').value.trim();
          searchFilters.city = document.getElementById('heroCity').value;
          searchFilters.type = document.getElementById('heroType').value;
          navigate('/search');
        });
      }
      setupCarousel();
    } else if (page === 'search') {
      setupSearch();
    } else if (page === 'booking') {
      var bf = document.getElementById('bookingForm');
      if (bf) setupBooking(bf);
    } else if (page === 'order') {
      var o = null;
      for (var i = 0; i < orders.length; i++) if (orders[i].id === route.parts[1]) o = orders[i];
      initQris('qrisCanvas', o ? o.id + o.total : 'demo');
      var payDone = document.getElementById('payDone');
      if (payDone) payDone.addEventListener('click', function () {
        o.status = 'Menunggu Konfirmasi';
        persistOrders();
        toast('Terima kasih! Pembayaran akan dikonfirmasi pemilik.');
        render();
      });
    } else if (page === 'login') {
      setupLogin();
    } else if (page === 'dashboard') {
      setupDashboard();
    }
  }

  function setupCarousel() {
    var car = document.getElementById('carousel');
    var dots = document.getElementById('dots');
    if (!car || !dots) return;
    var cards = car.querySelectorAll('.carousel-card');
    function update() {
      var idx = Math.round(car.scrollLeft / (car.clientWidth || 1));
      dots.querySelectorAll('.dot').forEach(function (d, i) {
        d.classList.toggle('active', i === idx);
      });
    }
    car.addEventListener('scroll', update, { passive: true });
    dots.querySelectorAll('.dot').forEach(function (d) {
      d.addEventListener('click', function () {
        var i = parseInt(d.getAttribute('data-dot'), 10) || 0;
        var target = cards[i];
        if (target) car.scrollTo({ left: target.offsetLeft - car.offsetLeft, behavior: 'smooth' });
      });
    });
  }

  function setupSearch() {
    var q = document.getElementById('fQ');
    var city = document.getElementById('fCity');
    var type = document.getElementById('fType');
    var max = document.getElementById('fMax');
    var maxLabel = document.getElementById('maxLabel');
    var sort = document.getElementById('fSort');
    var reset = document.getElementById('fReset');
    if (q) q.addEventListener('input', function () { searchFilters.q = q.value; renderResults(); });
    if (city) city.addEventListener('change', function () { searchFilters.city = city.value; renderResults(); });
    if (type) type.addEventListener('change', function () { searchFilters.type = type.value; renderResults(); });
    if (max) max.addEventListener('input', function () {
      searchFilters.max = parseInt(max.value, 10) || 3000000;
      if (maxLabel) maxLabel.textContent = rupiah(searchFilters.max);
      renderResults();
    });
    if (sort) sort.addEventListener('change', function () { searchFilters.sort = sort.value; renderResults(); });
    if (reset) reset.addEventListener('click', function () {
      searchFilters = { q: '', city: 'Semua Kota', type: 'Semua Tipe', max: 3000000, sort: 'Terbaru' };
      render();
    });
    renderResults();
  }

  function setupBooking(form) {
    var k = byId(form.getAttribute('data-kost'));
    if (!k) return;
    var months = document.getElementById('bMonths');
    if (months) months.addEventListener('change', updateBookingTotals);
    updateBookingTotals();
    initQris('qrisCanvas', k.id + k.price);
    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var name = document.getElementById('bName').value.trim();
      var wa = document.getElementById('bWa').value.trim();
      if (!name) { toast('Nama wajib diisi.', 'err'); return; }
      if (!/^[0-9+\-\s]{8,}$/.test(wa)) { toast('Nomor WhatsApp tidak valid.', 'err'); return; }
      var m = monthsNow();
      var order = {
        id: newOrderId(),
        kostId: k.id,
        kostName: k.name,
        area: k.area,
        city: k.city,
        imageUrl: k.imageUrl,
        name: name,
        wa: wa,
        checkIn: document.getElementById('bDate').value,
        months: m,
        price: k.price,
        total: k.price * m,
        method: 'QRIS',
        note: document.getElementById('bNote').value.trim(),
        status: 'Menunggu Konfirmasi',
        date: new Date().toLocaleDateString('id-ID', { day: '2-digit', month: 'short', year: 'numeric' }),
      };
      orders.push(order);
      persistOrders();
      toast('Pesanan dibuat. Silakan selesaikan pembayaran.');
      navigate('/order/' + order.id);
    });
  }

  function setupLogin() {
    var form = document.getElementById('loginForm');
    if (!form) return;
    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var user = document.getElementById('lUser').value.trim();
      var pass = document.getElementById('lPass').value.trim();
      var roleEl = form.querySelector('input[name="role"]:checked');
      var role = roleEl ? roleEl.value : 'owner';
      var errEl = document.getElementById('loginError');
      var found = null;
      for (var i = 0; i < USERS.length; i++) {
        if (USERS[i].username === user && USERS[i].password === pass && USERS[i].role === role) { found = USERS[i]; break; }
      }
      if (!found) {
        if (errEl) errEl.textContent = 'Username, password, atau role salah.';
        return;
      }
      auth = { username: found.username, role: found.role, displayName: found.displayName };
      persistAuth();
      toast('Login berhasil!');
      navigate('/dashboard');
    });
  }

  function setupDashboard() {
    var form = document.getElementById('kostForm');
    if (form) form.addEventListener('submit', saveKostForm);
  }

  /* --------------------------------------------------------------- delegation */
  function handleAction(e) {
    var trigger = e.target.closest('[data-action]');
    if (!trigger) return;
    var action = trigger.getAttribute('data-action');
    var id = trigger.getAttribute('data-id');

    if (action === 'go') {
      e.preventDefault();
      navigate(trigger.getAttribute('data-to') || '/home');
    } else if (action === 'back') {
      e.preventDefault();
      if (window.history.length > 1) window.history.back();
      else navigate('/home');
    } else if (action === 'detail') {
      if (trigger.tagName === 'A') e.preventDefault();
      navigate('/detail/' + id);
    } else if (action === 'booking') {
      navigate('/booking/' + id);
    } else if (action === 'order') {
      navigate('/order/' + id);
    } else if (action === 'add') {
      openKostForm(null);
    } else if (action === 'edit') {
      openKostForm(id);
    } else if (action === 'delete') {
      var k = byId(id);
      if (k && window.confirm('Yakin ingin menghapus "' + k.name + '"?')) {
        kosts = kosts.filter(function (x) { return x.id !== id; });
        persistKosts();
        toast('Kost berhasil dihapus.');
        render();
      }
    } else if (action === 'closeModal') {
      closeModal();
    } else if (action === 'logout') {
      auth = null;
      persistAuth();
      toast('Berhasil logout.');
      navigate('/home');
    }
  }

  /* --------------------------------------------------------------------- init */
  document.addEventListener('click', handleAction);
  document.addEventListener('keydown', function (e) {
    var card = e.target.closest && e.target.closest('.kost-card');
    if (card && (e.key === 'Enter' || e.key === ' ') && e.target === card) {
      e.preventDefault();
      navigate('/detail/' + card.getAttribute('data-id'));
    }
  });
  window.addEventListener('hashchange', render);
  window.addEventListener('DOMContentLoaded', render);

  /* Allow deep-links like #/detail/k1 to keep working when reloaded */
  if (document.readyState !== 'loading') render();
})();
