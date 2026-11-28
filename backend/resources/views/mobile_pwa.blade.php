<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
    <meta name="theme-color" content="#E50914">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <meta name="apple-mobile-web-app-title" content="MediaCenter">
    <title>MediaCenter Mobile (PWA)</title>
    <link rel="manifest" href="/mobile-manifest.webmanifest">
    <link rel="icon" type="image/png" href="/images/pwa-icon.png">
    <link rel="apple-touch-icon" href="/images/pwa-icon.png">
    <style>
        :root {
            --bg: #0B0F17;
            --card: #131A26;
            --elevated: #1C2536;
            --border: rgba(255, 255, 255, 0.08);
            --text: #F8FAFC;
            --subtext: #94A3B8;
            --red: #E50914;
            --green: #1DB954;
            --blue: #0EA5E9;
        }
        body.light {
            --bg: #F4F6FA;
            --card: #FFFFFF;
            --elevated: #E9EEF5;
            --border: rgba(15, 23, 42, 0.09);
            --text: #0F172A;
            --subtext: #475569;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; -webkit-tap-highlight-color: transparent; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, sans-serif;
            background: var(--bg);
            color: var(--text);
            min-height: 100vh;
            padding-bottom: 78px;
        }
        .topbar {
            position: sticky; top: 0; z-index: 30;
            background: var(--bg);
            border-bottom: 1px solid var(--border);
            padding: 12px 16px;
            display: flex; align-items: center; justify-content: space-between; gap: 10px;
        }
        .brand { display: flex; align-items: center; gap: 10px; }
        .brand img { width: 32px; height: 32px; border-radius: 9px; object-fit: cover; }
        .brand-title { font-weight: 900; font-size: 16px; line-height: 1.1; }
        .brand-sub { font-size: 11px; color: var(--subtext); }
        .top-actions { display: flex; align-items: center; gap: 8px; }
        .icon-btn {
            background: var(--elevated); color: var(--text);
            border: 1px solid var(--border); border-radius: 10px;
            padding: 7px 10px; font-size: 12.5px; font-weight: 700; cursor: pointer;
        }
        .install-btn {
            background: var(--red); color: #fff; border: none;
            border-radius: 10px; padding: 7px 11px; font-size: 12px; font-weight: 800; cursor: pointer;
            display: none;
        }
        .container { max-width: 760px; margin: 0 auto; padding: 14px 16px 24px; }
        .section-title { font-size: 16px; font-weight: 900; margin: 14px 0 10px; }
        .card {
            background: var(--card); border: 1px solid var(--border);
            border-radius: 16px; padding: 14px; margin-bottom: 12px;
        }
        .grid-2 { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; }
        .grid-movies { display: grid; grid-template-columns: repeat(auto-fill, minmax(145px, 1fr)); gap: 12px; }
        .shortcut {
            background: var(--card); border: 1px solid var(--border);
            border-radius: 14px; padding: 12px; cursor: pointer; text-align: left;
            color: var(--text);
        }
        .shortcut-title { font-weight: 800; font-size: 14px; margin-bottom: 3px; }
        .shortcut-sub { font-size: 11.5px; color: var(--subtext); }
        .chips { display: flex; gap: 8px; overflow-x: auto; padding-bottom: 8px; scrollbar-width: none; }
        .chips::-webkit-scrollbar { display: none; }
        .chip {
            flex: 0 0 auto; padding: 7px 13px; border-radius: 999px;
            border: 1px solid var(--border); background: var(--elevated);
            color: var(--text); font-size: 12.5px; font-weight: 700; cursor: pointer;
        }
        .chip.active { background: var(--red); color: #fff; border-color: var(--red); }
        .input {
            width: 100%; padding: 10px 12px; border-radius: 12px;
            border: 1px solid var(--border); background: var(--elevated);
            color: var(--text); font-size: 13.5px; outline: none; margin-bottom: 10px;
        }
        .btn {
            background: var(--red); color: #fff; border: none; border-radius: 12px;
            padding: 10px 14px; font-size: 13.5px; font-weight: 800; cursor: pointer;
        }
        .btn-green { background: var(--green); color: #fff; }
        .btn-outline {
            background: transparent; color: var(--text);
            border: 1px solid var(--border);
        }
        .movie-card {
            background: var(--card); border: 1px solid var(--border);
            border-radius: 14px; overflow: hidden; cursor: pointer; display: flex; flex-direction: column;
        }
        .movie-poster {
            width: 100%; aspect-ratio: 3/4; object-fit: cover; background: var(--elevated);
        }
        .movie-body { padding: 9px; }
        .movie-title { font-size: 13px; font-weight: 800; line-height: 1.25; margin-bottom: 4px; }
        .movie-meta { font-size: 11px; color: var(--subtext); }
        .badge {
            display: inline-block; padding: 3px 8px; border-radius: 999px;
            font-size: 10.5px; font-weight: 800;
            background: rgba(29, 185, 84, 0.18); color: #4ADE80;
        }
        .badge.closed { background: rgba(229, 9, 20, 0.16); color: #F87171; }
        body.light .badge { background: rgba(21, 128, 61, 0.14); color: #15803D; }
        body.light .badge.closed { background: rgba(185, 28, 28, 0.14); color: #B91C1C; }
        .bottom-nav {
            position: fixed; left: 0; right: 0; bottom: 0; z-index: 40;
            background: var(--card); border-top: 1px solid var(--border);
            display: grid; grid-template-columns: repeat(5, 1fr);
            padding: 6px 4px calc(6px + env(safe-area-inset-bottom));
        }
        .nav-item {
            background: none; border: none; color: var(--subtext);
            display: flex; flex-direction: column; align-items: center; gap: 3px;
            font-size: 10.5px; font-weight: 700; padding: 4px 2px; cursor: pointer;
        }
        .nav-item.active { color: var(--red); }
        .nav-icon { font-size: 18px; }
        .modal-backdrop {
            position: fixed; inset: 0; z-index: 60;
            background: rgba(0,0,0,0.72); display: none;
            align-items: flex-end; justify-content: center;
        }
        .modal-backdrop.open { display: flex; }
        .modal-sheet {
            width: 100%; max-width: 640px; max-height: 88vh; overflow-y: auto;
            background: var(--card); color: var(--text);
            border-radius: 20px 20px 0 0; padding: 16px;
            border-top: 1px solid var(--border);
        }
        .chat-box {
            max-height: 260px; overflow-y: auto; display: flex; flex-direction: column; gap: 8px;
            padding: 10px; background: var(--bg); border-radius: 12px; margin: 10px 0;
        }
        .bubble {
            max-width: 82%; padding: 8px 11px; border-radius: 12px; font-size: 13px; line-height: 1.35;
        }
        .bubble.buyer { align-self: flex-end; background: rgba(14,165,233,0.22); }
        .bubble.owner { align-self: flex-start; background: rgba(29,185,84,0.22); }
        .row { display: flex; gap: 8px; align-items: center; }
        .muted { color: var(--subtext); font-size: 12.5px; }
        video { width: 100%; border-radius: 12px; background: #000; max-height: 55vh; }
    </style>
</head>
<body>
    <header class="topbar">
        <div class="brand">
            <img src="/images/pwa-icon.png" alt="MediaCenter">
            <div>
                <div class="brand-title">MediaCenter</div>
                <div class="brand-sub">Versi Mobile (PWA)</div>
            </div>
        </div>
        <div class="top-actions">
            <button id="pwaInstallBtn" class="install-btn" type="button">Install App</button>
            <button id="themeToggleBtn" class="icon-btn" type="button">Tema</button>
            <a href="/" class="icon-btn" style="text-decoration:none;">Desktop/APK</a>
        </div>
    </header>

    <main id="appRoot" class="container"></main>

    <nav class="bottom-nav">
        <button class="nav-item active" data-tab="home" type="button"><span class="nav-icon">&#127968;</span><span>Beranda</span></button>
        <button class="nav-item" data-tab="stores" type="button"><span class="nav-icon">&#127978;</span><span>Toko</span></button>
        <button class="nav-item" data-tab="classic" type="button"><span class="nav-icon">&#127916;</span><span>Film Klasik</span></button>
        <button class="nav-item" data-tab="tv" type="button"><span class="nav-icon">&#128250;</span><span>TV &amp; Radio</span></button>
        <button class="nav-item" data-tab="account" type="button"><span class="nav-icon">&#128100;</span><span>Akun</span></button>
    </nav>

    <div id="modalBackdrop" class="modal-backdrop">
        <div id="modalSheet" class="modal-sheet"></div>
    </div>

    <script>
    (function () {
        const TOKEN_KEY = 'mc_pwa_token';
        const THEME_KEY = 'mc_pwa_theme';
        const CLASSIC_CATEGORIES = [
            'Semua', 'Horor & Thriller', 'Sci-Fi & Fantasi',
            'Komedi Klasik', 'Drama & Noir', 'Animasi & Kartun', 'Dokumenter & Arsip'
        ];
        const CURATED_CLASSICS = [
            { identifier: 'night_of_the_living_dead', title: 'Night of the Living Dead', year: '1968', category: 'Horor & Thriller', runtime: '1j 36m', description: 'Film zombie klasik karya George A. Romero.' },
            { identifier: 'Nosferatu_1922', title: 'Nosferatu', year: '1922', category: 'Horor & Thriller', runtime: '1j 34m', description: 'Film vampir bisu klasik dunia.' },
            { identifier: 'house_on_haunted_hill_1959', title: 'House on Haunted Hill', year: '1959', category: 'Horor & Thriller', runtime: '1j 15m', description: 'Menginap semalam di rumah berhantu.' },
            { identifier: 'LeVoyageDansLaLune1902', title: 'A Trip to the Moon', year: '1902', category: 'Sci-Fi & Fantasi', runtime: '14m', description: 'Film fiksi ilmiah pertama dalam sejarah sinema.' },
            { identifier: 'Plan_9_from_Outer_Space_1959', title: 'Plan 9 from Outer Space', year: '1959', category: 'Sci-Fi & Fantasi', runtime: '1j 19m', description: 'Klasik kultus fiksi ilmiah invasi alien.' },
            { identifier: 'TheKid1921', title: 'The Kid', year: '1921', category: 'Komedi Klasik', runtime: '53m', description: 'Mahakarya Charlie Chaplin.' },
            { identifier: 'TheGeneral1926', title: 'The General', year: '1926', category: 'Komedi Klasik', runtime: '1j 18m', description: 'Komedi aksi bisu Buster Keaton.' },
            { identifier: 'HisGirlFriday1940', title: 'His Girl Friday', year: '1940', category: 'Komedi Klasik', runtime: '1j 32m', description: 'Komedi cepat penuh dialog cerdas.' },
            { identifier: 'Charade1963', title: 'Charade', year: '1963', category: 'Drama & Noir', runtime: '1j 53m', description: 'Misteri romantis klasik di Paris.' },
            { identifier: 'DOA_1949', title: 'D.O.A.', year: '1949', category: 'Drama & Noir', runtime: '1j 23m', description: 'Film noir ikonik tentang misteri pembunuhan.' },
            { identifier: 'superman_the_mad_scientist_1941', title: 'Superman: The Mad Scientist', year: '1941', category: 'Animasi & Kartun', runtime: '10m', description: 'Animasi klasik Superman tahun 1941.' },
            { identifier: 'popeye_sindbad', title: 'Popeye Meets Sindbad', year: '1936', category: 'Animasi & Kartun', runtime: '16m', description: 'Kartun klasik berwarna Popeye.' },
            { identifier: 'Apollo11_1969_NASA', title: 'Apollo 11: Mission Highlights', year: '1969', category: 'Dokumenter & Arsip', runtime: '28m', description: 'Arsip dokumenter resmi NASA misi Bulan.' }
        ];

        let state = {
            tab: 'home',
            token: localStorage.getItem(TOKEN_KEY) || '',
            user: null,
            announcements: [],
            stores: [],
            storeCategory: 'Semua',
            classicCategory: 'Semua',
            classicQuery: '',
            archiveResults: null,
            m3uSources: []
        };

        if (localStorage.getItem(THEME_KEY) === 'light') {
            document.body.classList.add('light');
        }

        function el(tag, attrs, text) {
            const node = document.createElement(tag);
            if (attrs) {
                Object.entries(attrs).forEach(([k, v]) => {
                    if (k === 'class') node.className = v;
                    else if (k.startsWith('on') && typeof v === 'function') node.addEventListener(k.slice(2).toLowerCase(), v);
                    else if (v !== undefined && v !== null) node.setAttribute(k, v);
                });
            }
            if (text !== undefined && text !== null) node.textContent = String(text);
            return node;
        }

        async function api(path, options) {
            const opts = Object.assign({ headers: {} }, options || {});
            opts.headers['Accept'] = 'application/json';
            if (opts.body && !opts.headers['Content-Type']) {
                opts.headers['Content-Type'] = 'application/json';
            }
            if (state.token) {
                opts.headers['Authorization'] = 'Bearer ' + state.token;
            }
            const res = await fetch('/api/v1' + path, opts);
            const data = await res.json().catch(() => ({}));
            return { ok: res.ok, status: res.status, data };
        }

        function openModal(builder) {
            const backdrop = document.getElementById('modalBackdrop');
            const sheet = document.getElementById('modalSheet');
            sheet.innerHTML = '';
            builder(sheet, closeModal);
            backdrop.classList.add('open');
        }

        function closeModal() {
            const backdrop = document.getElementById('modalBackdrop');
            const sheet = document.getElementById('modalSheet');
            const vids = sheet.querySelectorAll('video, audio');
            vids.forEach((v) => { try { v.pause(); v.src = ''; } catch (_) {} });
            backdrop.classList.remove('open');
            sheet.innerHTML = '';
        }

        document.getElementById('modalBackdrop').addEventListener('click', (e) => {
            if (e.target.id === 'modalBackdrop') closeModal();
        });

        document.getElementById('themeToggleBtn').addEventListener('click', () => {
            document.body.classList.toggle('light');
            localStorage.setItem(THEME_KEY, document.body.classList.contains('light') ? 'light' : 'dark');
        });

        // PWA Install Prompt
        let deferredPrompt = null;
        const installBtn = document.getElementById('pwaInstallBtn');
        window.addEventListener('beforeinstallprompt', (e) => {
            e.preventDefault();
            deferredPrompt = e;
            installBtn.style.display = 'inline-block';
        });
        installBtn.addEventListener('click', async () => {
            if (!deferredPrompt) return;
            deferredPrompt.prompt();
            await deferredPrompt.userChoice;
            deferredPrompt = null;
            installBtn.style.display = 'none';
        });

        if ('serviceWorker' in navigator) {
            navigator.serviceWorker.register('/mobile-sw.js', { scope: '/mobile' }).catch(() => {});
        }

        document.querySelectorAll('.nav-item').forEach((btn) => {
            btn.addEventListener('click', () => switchTab(btn.dataset.tab));
        });

        function switchTab(tab) {
            state.tab = tab;
            document.querySelectorAll('.nav-item').forEach((b) => {
                b.classList.toggle('active', b.dataset.tab === tab);
            });
            render();
        }

        async function bootstrap() {
            if (state.token) {
                const me = await api('/me');
                if (me.ok && me.data && me.data.user) state.user = me.data.user;
                else if (me.status === 401) {
                    state.token = '';
                    localStorage.removeItem(TOKEN_KEY);
                }
            }
            const [ann, stores, m3u] = await Promise.all([
                api('/announcements'),
                api('/stores/discover'),
                api('/m3u-sources')
            ]);
            if (ann.ok && Array.isArray(ann.data.data)) state.announcements = ann.data.data;
            if (stores.ok && Array.isArray(stores.data.data)) state.stores = stores.data.data;
            if (m3u.ok && Array.isArray(m3u.data.data)) state.m3uSources = m3u.data.data;
            else if (m3u.ok && Array.isArray(m3u.data.sources)) state.m3uSources = m3u.data.sources;
            render();
        }

        function render() {
            const root = document.getElementById('appRoot');
            root.innerHTML = '';
            if (state.tab === 'home') renderHome(root);
            else if (state.tab === 'stores') renderStores(root);
            else if (state.tab === 'classic') renderClassic(root);
            else if (state.tab === 'tv') renderTv(root);
            else if (state.tab === 'account') renderAccount(root);
        }

        function renderHome(root) {
            const hero = el('div', { class: 'card' });
            hero.appendChild(el('div', { class: 'shortcut-title' }, state.user ? 'Halo, ' + state.user.name : 'Selamat Datang di MediaCenter Mobile'));
            hero.appendChild(el('div', { class: 'muted', style: 'margin-top:4px;' }, 'Akses toko lokal, chat pemilik toko, Film Klasik Public Domain, dan Live TV langsung dari browser HP Anda.'));
            root.appendChild(hero);

            const grid = el('div', { class: 'grid-2' });
            const shortcuts = [
                ['Toko & Chat', state.stores.length + ' toko aktif', () => switchTab('stores')],
                ['Film Klasik', CURATED_CLASSICS.length + '+ film public domain', () => switchTab('classic')],
                ['TV & Radio M3U', state.m3uSources.length + ' sumber channel', () => switchTab('tv')],
                ['Akun Cloud', state.user ? state.user.email : 'Login / Daftar Akun', () => switchTab('account')]
            ];
            shortcuts.forEach(([t, s, fn]) => {
                const b = el('button', { class: 'shortcut', type: 'button', onClick: fn });
                b.appendChild(el('div', { class: 'shortcut-title' }, t));
                b.appendChild(el('div', { class: 'shortcut-sub' }, s));
                grid.appendChild(b);
            });
            root.appendChild(grid);

            root.appendChild(el('div', { class: 'section-title' }, 'Pengumuman Terbaru'));
            if (!state.announcements.length) {
                root.appendChild(el('div', { class: 'card muted' }, 'Belum ada pengumuman aktif saat ini.'));
            } else {
                state.announcements.slice(0, 3).forEach((a) => {
                    const c = el('div', { class: 'card' });
                    c.appendChild(el('div', { class: 'shortcut-title' }, a.title || 'Info'));
                    c.appendChild(el('div', { class: 'muted', style: 'margin-top:4px;' }, a.body || ''));
                    root.appendChild(c);
                });
            }
        }

        function renderStores(root) {
            root.appendChild(el('div', { class: 'section-title' }, 'Toko & Rekomendasi'));
            const chips = el('div', { class: 'chips' });
            ['Semua', 'Coffeeshop', 'Resto', 'Buka Sekarang'].forEach((cat) => {
                const c = el('button', {
                    class: 'chip' + (state.storeCategory === cat ? ' active' : ''),
                    type: 'button',
                    onClick: () => { state.storeCategory = cat; render(); }
                }, cat);
                chips.appendChild(c);
            });
            root.appendChild(chips);

            const filtered = state.stores.filter((s) => {
                if (state.storeCategory === 'Buka Sekarang') return !!s.is_open;
                if (state.storeCategory === 'Semua') return true;
                return (s.store_type || s.category || '').toLowerCase() === state.storeCategory.toLowerCase();
            });

            if (!filtered.length) {
                root.appendChild(el('div', { class: 'card muted' }, 'Belum ada toko yang sesuai filter saat ini.'));
                return;
            }

            filtered.forEach((s) => {
                const c = el('div', { class: 'card', style: 'cursor:pointer;', onClick: () => openStoreModal(s) });
                const top = el('div', { class: 'row', style: 'justify-content:space-between;' });
                top.appendChild(el('div', { class: 'shortcut-title' }, s.name || 'Toko'));
                top.appendChild(el('span', { class: 'badge' + (s.is_open ? '' : ' closed') }, s.is_open ? 'BUKA' : 'TUTUP'));
                c.appendChild(top);
                if (s.address) c.appendChild(el('div', { class: 'muted', style: 'margin-top:4px;' }, s.address));
                const prods = Array.isArray(s.products) ? s.products : [];
                c.appendChild(el('div', { class: 'muted', style: 'margin-top:6px; font-weight:700;' }, prods.length + ' produk • Ketuk untuk profil & chat'));
                root.appendChild(c);
            });
        }

        function openStoreModal(store) {
            openModal((sheet) => {
                const head = el('div', { class: 'row', style: 'justify-content:space-between; margin-bottom:10px;' });
                head.appendChild(el('div', { class: 'shortcut-title', style: 'font-size:17px;' }, store.name || 'Toko'));
                head.appendChild(el('button', { class: 'icon-btn', type: 'button', onClick: closeModal }, 'Tutup'));
                sheet.appendChild(head);

                if (store.address) sheet.appendChild(el('div', { class: 'muted', style: 'margin-bottom:8px;' }, store.address));
                if (store.latitude && store.longitude) {
                    const mapLink = el('a', {
                        href: 'https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent(store.latitude + ',' + store.longitude),
                        target: '_blank', rel: 'noopener noreferrer',
                        class: 'icon-btn', style: 'display:inline-block; text-decoration:none; margin-bottom:12px;'
                    }, 'Buka Lokasi di Google Maps');
                    sheet.appendChild(mapLink);
                }

                const prods = Array.isArray(store.products) ? store.products : [];
                sheet.appendChild(el('div', { class: 'section-title' }, 'Daftar Produk (' + prods.length + ')'));
                prods.forEach((p) => {
                    const row = el('div', { class: 'card', style: 'padding:10px; margin-bottom:8px;' });
                    row.appendChild(el('div', { class: 'shortcut-title' }, p.name || 'Produk'));
                    row.appendChild(el('div', { class: 'muted' }, 'Rp ' + (p.price || 0)));
                    sheet.appendChild(row);
                });

                sheet.appendChild(el('div', { class: 'section-title' }, 'Chat Pemilik Toko'));
                if (!state.token) {
                    sheet.appendChild(el('div', { class: 'muted', style: 'margin-bottom:10px;' }, 'Silakan login terlebih dahulu di tab Akun untuk mengirim pesan ke pemilik toko.'));
                    sheet.appendChild(el('button', { class: 'btn', type: 'button', onClick: () => { closeModal(); switchTab('account'); } }, 'Login / Daftar Akun'));
                    return;
                }

                const chatBox = el('div', { class: 'chat-box' }, 'Memuat pesan...');
                sheet.appendChild(chatBox);

                async function loadChat() {
                    const res = await api('/stores/' + encodeURIComponent(store.slug) + '/chat');
                    chatBox.innerHTML = '';
                    if (!res.ok) {
                        chatBox.appendChild(el('div', { class: 'muted' }, 'Gagal memuat chat.'));
                        return;
                    }
                    const msgs = Array.isArray(res.data.data) ? res.data.data : [];
                    if (!msgs.length) {
                        chatBox.appendChild(el('div', { class: 'muted' }, 'Belum ada pesan. Mulai percakapan!'));
                        return;
                    }
                    msgs.forEach((m) => {
                        const b = el('div', { class: 'bubble ' + (m.sender_type === 'owner' ? 'owner' : 'buyer') }, m.body || '');
                        chatBox.appendChild(b);
                    });
                    chatBox.scrollTop = chatBox.scrollHeight;
                }
                loadChat();

                const msgInput = el('input', { class: 'input', type: 'text', placeholder: 'Tulis pesan ke pemilik toko...' });
                const sendBtn = el('button', {
                    class: 'btn btn-green', type: 'button',
                    onClick: async () => {
                        const txt = msgInput.value.trim();
                        if (!txt) return;
                        sendBtn.disabled = true;
                        const res = await api('/stores/' + encodeURIComponent(store.slug) + '/chat', {
                            method: 'POST',
                            body: JSON.stringify({ body: txt })
                        });
                        sendBtn.disabled = false;
                        if (res.ok) {
                            msgInput.value = '';
                            loadChat();
                        }
                    }
                }, 'Kirim');
                const formRow = el('div', { class: 'row' });
                msgInput.style.marginBottom = '0';
                formRow.appendChild(msgInput);
                formRow.appendChild(sendBtn);
                sheet.appendChild(formRow);
            });
        }

        function renderClassic(root) {
            root.appendChild(el('div', { class: 'section-title' }, 'Film Klasik (Public Domain)'));
            const searchRow = el('div', { class: 'row', style: 'margin-bottom:10px;' });
            const qInput = el('input', { class: 'input', type: 'search', placeholder: 'Cari film klasik...', value: state.classicQuery, style: 'margin-bottom:0;' });
            qInput.addEventListener('input', (e) => {
                state.classicQuery = e.target.value;
                if (!state.classicQuery.trim()) state.archiveResults = null;
            });
            const searchBtn = el('button', {
                class: 'btn', type: 'button',
                onClick: async () => {
                    const q = state.classicQuery.trim();
                    if (!q) { state.archiveResults = null; render(); return; }
                    searchBtn.disabled = true;
                    searchBtn.textContent = '...';
                    const rawQ = '(' + q.replace(/["():]/g, ' ') + ') AND collection:(feature_films) AND mediatype:(movies) NOT subject:(adult OR exploitation OR erotica)';
                    const url = 'https://archive.org/advancedsearch.php?q=' + encodeURIComponent(rawQ) + '&fl[]=identifier,title,year,description,runtime&sort[]=downloads+desc&rows=18&page=1&output=json';
                    try {
                        const r = await fetch(url);
                        const j = await r.json();
                        const docs = (j.response && j.response.docs) || [];
                        state.archiveResults = docs.map((d) => ({
                            identifier: d.identifier,
                            title: d.title || d.identifier,
                            year: d.year ? String(d.year) : '',
                            category: state.classicCategory === 'Semua' ? 'Arsip Publik' : state.classicCategory,
                            runtime: d.runtime ? String(d.runtime) : '',
                            description: Array.isArray(d.description) ? d.description.join(' ') : (d.description || '')
                        }));
                    } catch (_) {
                        state.archiveResults = [];
                    }
                    render();
                }
            }, 'Cari');
            searchRow.appendChild(qInput);
            searchRow.appendChild(searchBtn);
            root.appendChild(searchRow);

            const chips = el('div', { class: 'chips' });
            CLASSIC_CATEGORIES.forEach((cat) => {
                chips.appendChild(el('button', {
                    class: 'chip' + (state.classicCategory === cat ? ' active' : ''),
                    type: 'button',
                    onClick: () => { state.classicCategory = cat; state.archiveResults = null; render(); }
                }, cat));
            });
            root.appendChild(chips);

            const list = state.archiveResults || CURATED_CLASSICS.filter((m) => {
                const catOk = state.classicCategory === 'Semua' || m.category === state.classicCategory;
                const q = state.classicQuery.trim().toLowerCase();
                return catOk && (!q || m.title.toLowerCase().includes(q) || m.description.toLowerCase().includes(q));
            });

            if (!list.length) {
                root.appendChild(el('div', { class: 'card muted' }, 'Tidak ada film ditemukan.'));
                return;
            }

            const grid = el('div', { class: 'grid-movies' });
            list.forEach((m) => {
                const card = el('div', { class: 'movie-card', onClick: () => openClassicPlayer(m) });
                card.appendChild(el('img', {
                    class: 'movie-poster',
                    src: 'https://archive.org/services/img/' + encodeURIComponent(m.identifier),
                    alt: m.title,
                    loading: 'lazy'
                }));
                const body = el('div', { class: 'movie-body' });
                body.appendChild(el('div', { class: 'movie-title' }, m.title));
                body.appendChild(el('div', { class: 'movie-meta' }, [m.year, m.category].filter(Boolean).join(' • ')));
                card.appendChild(body);
                grid.appendChild(card);
            });
            root.appendChild(grid);
        }

        function openClassicPlayer(movie) {
            openModal(async (sheet) => {
                const head = el('div', { class: 'row', style: 'justify-content:space-between; margin-bottom:10px;' });
                head.appendChild(el('div', { class: 'shortcut-title', style: 'font-size:16px;' }, movie.title));
                head.appendChild(el('button', { class: 'icon-btn', type: 'button', onClick: closeModal }, 'Tutup'));
                sheet.appendChild(head);

                const statusEl = el('div', { class: 'muted', style: 'margin-bottom:10px;' }, 'Menyiapkan video MP4 dari Internet Archive...');
                sheet.appendChild(statusEl);
                const videoEl = el('video', { controls: '', playsinline: '', poster: 'https://archive.org/services/img/' + encodeURIComponent(movie.identifier) });
                sheet.appendChild(videoEl);
                if (movie.description) {
                    sheet.appendChild(el('div', { class: 'muted', style: 'margin-top:10px;' }, movie.description.replace(/<[^>]*>/g, '')));
                }

                try {
                    const res = await fetch('https://archive.org/metadata/' + encodeURIComponent(movie.identifier));
                    const meta = await res.json();
                    const files = Array.isArray(meta.files) ? meta.files : [];
                    const mp4 = files.find((f) => (f.name || '').toLowerCase().endsWith('.mp4') && ((f.format || '').toLowerCase().includes('h.264') || (f.format || '').toLowerCase().includes('mpeg4')))
                        || files.find((f) => (f.name || '').toLowerCase().endsWith('.mp4'));
                    if (!mp4) {
                        statusEl.textContent = 'File MP4 tidak tersedia untuk judul ini.';
                        return;
                    }
                    const streamUrl = 'https://archive.org/download/' + encodeURIComponent(movie.identifier) + '/' + mp4.name.split('/').map(encodeURIComponent).join('/');
                    statusEl.textContent = [movie.year, movie.runtime, 'Public Domain'].filter(Boolean).join(' • ');
                    videoEl.src = streamUrl;
                    videoEl.play().catch(() => {});
                } catch (_) {
                    statusEl.textContent = 'Gagal memuat stream video.';
                }
            });
        }

        function renderTv(root) {
            root.appendChild(el('div', { class: 'section-title' }, 'Sumber TV & Radio M3U'));
            if (!state.m3uSources.length) {
                root.appendChild(el('div', { class: 'card muted' }, 'Belum ada sumber M3U publik tersedia.'));
                return;
            }
            state.m3uSources.forEach((src) => {
                const c = el('div', { class: 'card' });
                c.appendChild(el('div', { class: 'shortcut-title' }, src.name || src.title || 'Playlist M3U'));
                c.appendChild(el('div', { class: 'muted', style: 'margin-top:4px;' }, (src.description || 'Playlist IPTV & Radio M3U') + ' • Gunakan aplikasi Android/Desktop untuk pemutaran IPTV lengkap.'));
                root.appendChild(c);
            });
        }

        function renderAccount(root) {
            root.appendChild(el('div', { class: 'section-title' }, 'Akun MediaCenter'));
            if (state.user) {
                const c = el('div', { class: 'card' });
                c.appendChild(el('div', { class: 'shortcut-title' }, state.user.name || 'Pengguna'));
                if (state.user.email) c.appendChild(el('div', { class: 'muted', style: 'margin-top:4px;' }, 'Email: ' + state.user.email));
                if (state.user.phone) c.appendChild(el('div', { class: 'muted', style: 'margin-top:2px;' }, 'WhatsApp: ' + state.user.phone));
                if (state.user.address) c.appendChild(el('div', { class: 'muted', style: 'margin-top:2px;' }, 'Alamat: ' + state.user.address));
                const logoutBtn = el('button', {
                    class: 'btn btn-outline', type: 'button', style: 'margin-top:12px;',
                    onClick: async () => {
                        await api('/auth/logout', { method: 'POST' });
                        state.token = '';
                        state.user = null;
                        localStorage.removeItem(TOKEN_KEY);
                        render();
                    }
                }, 'Keluar');
                c.appendChild(logoutBtn);
                root.appendChild(c);
                return;
            }

            const loginCard = el('div', { class: 'card' });
            loginCard.appendChild(el('div', { class: 'shortcut-title', style: 'margin-bottom:8px;' }, 'Login (Email atau No. WhatsApp)'));
            const idInput = el('input', { class: 'input', type: 'text', placeholder: 'Email atau No. WhatsApp (cth: 08123456789)' });
            const pwInput = el('input', { class: 'input', type: 'password', placeholder: 'Kata Sandi' });
            const loginMsg = el('div', { class: 'muted', style: 'margin-bottom:8px;' });
            const loginBtn = el('button', {
                class: 'btn', type: 'button',
                onClick: async () => {
                    loginMsg.textContent = 'Memproses...';
                    const res = await api('/auth/login', {
                        method: 'POST',
                        body: JSON.stringify({
                            login: idInput.value.trim(),
                            password: pwInput.value,
                            device_name: 'PWA Mobile',
                            platform: 'web'
                        })
                    });
                    if (res.ok && res.data.token) {
                        state.token = res.data.token;
                        state.user = res.data.user || null;
                        localStorage.setItem(TOKEN_KEY, state.token);
                        render();
                    } else {
                        loginMsg.textContent = res.data.message || 'Login gagal. Periksa email/WA & password.';
                    }
                }
            }, 'Masuk');
            loginCard.append(idInput, pwInput, loginMsg, loginBtn);
            root.appendChild(loginCard);

            const regCard = el('div', { class: 'card' });
            regCard.appendChild(el('div', { class: 'shortcut-title', style: 'margin-bottom:8px;' }, 'Daftar Akun Baru'));
            const rName = el('input', { class: 'input', type: 'text', placeholder: 'Nama Lengkap' });
            const rAddr = el('input', { class: 'input', type: 'text', placeholder: 'Alamat Lengkap' });
            const rWa = el('input', { class: 'input', type: 'tel', placeholder: 'No. WhatsApp (cth: 08123456789)' });
            const rEmail = el('input', { class: 'input', type: 'email', placeholder: 'Email' });
            const rPass = el('input', { class: 'input', type: 'password', placeholder: 'Kata Sandi (min. 8 karakter)' });
            const regMsg = el('div', { class: 'muted', style: 'margin-bottom:8px;' });
            const regBtn = el('button', {
                class: 'btn btn-green', type: 'button',
                onClick: async () => {
                    regMsg.textContent = 'Mendaftarkan akun...';
                    const res = await api('/auth/register', {
                        method: 'POST',
                        body: JSON.stringify({
                            name: rName.value.trim(),
                            address: rAddr.value.trim(),
                            phone: rWa.value.trim(),
                            email: rEmail.value.trim(),
                            password: rPass.value,
                            device_name: 'PWA Mobile',
                            platform: 'web'
                        })
                    });
                    if (res.ok && res.data.token) {
                        state.token = res.data.token;
                        state.user = res.data.user || null;
                        localStorage.setItem(TOKEN_KEY, state.token);
                        render();
                    } else {
                        regMsg.textContent = res.data.message || 'Registrasi gagal. Lengkapi semua data.';
                    }
                }
            }, 'Daftar Sekarang');
            regCard.append(rName, rAddr, rWa, rEmail, rPass, regMsg, regBtn);
            root.appendChild(regCard);
        }

        bootstrap();
    })();
    </script>
</body>
</html>
