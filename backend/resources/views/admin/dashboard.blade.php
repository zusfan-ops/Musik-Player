<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Panel — MediaCenter</title>
    <link href="https://cdn.jsdelivr.net/npm/quill@2.0.2/dist/quill.snow.css" rel="stylesheet">
    <style>
        :root {
            --bg: #090b10;
            --sidebar: #0e1118;
            --surface: #141822;
            --surface-2: #1b202d;
            --border: #252b3b;
            --text: #f3f4f6;
            --muted: #9ca3af;
            --accent: #e50914;
            --green: #1db954;
        }
        * { box-sizing: border-box; }
        body {
            font-family: 'Inter', system-ui, -apple-system, sans-serif;
            background: var(--bg);
            color: var(--text);
            margin: 0;
            min-height: 100vh;
            display: flex;
        }
        .sidebar {
            width: 260px;
            flex-shrink: 0;
            background: var(--sidebar);
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 20px 14px;
            position: sticky;
            top: 0;
            height: 100vh;
        }
        .brand {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 6px 10px 18px;
            border-bottom: 1px solid var(--border);
            margin-bottom: 14px;
        }
        .brand-dot { width: 10px; height: 10px; background: var(--accent); border-radius: 2px; }
        .brand-title { font-weight: 800; font-size: 15px; letter-spacing: 0.02em; }
        .brand-sub { font-size: 11.5px; color: var(--muted); }
        .nav-list { display: flex; flex-direction: column; gap: 4px; }
        .nav-btn {
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: transparent;
            color: var(--muted);
            border: 0;
            border-radius: 9px;
            padding: 10px 12px;
            font-size: 13.5px;
            font-weight: 600;
            cursor: pointer;
            text-align: left;
            transition: background 0.15s ease, color 0.15s ease;
        }
        .nav-btn:hover { background: var(--surface); color: var(--text); }
        .nav-btn.active { background: var(--surface-2); color: #fff; border: 1px solid var(--border); }
        .nav-badge {
            font-size: 11px;
            padding: 2px 7px;
            border-radius: 999px;
            background: var(--surface);
            border: 1px solid var(--border);
            color: var(--muted);
        }
        .sidebar-foot {
            border-top: 1px solid var(--border);
            padding-top: 14px;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        .side-link {
            display: block;
            text-decoration: none;
            color: var(--muted);
            font-size: 12.5px;
            padding: 6px 10px;
            border-radius: 8px;
        }
        .side-link:hover { background: var(--surface); color: #fff; }
        .main {
            flex: 1;
            min-width: 0;
            padding: 26px 32px;
        }
        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            margin-bottom: 22px;
            flex-wrap: wrap;
        }
        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 14px;
            margin-bottom: 22px;
        }
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 20px;
            margin-bottom: 20px;
        }
        .card h2 { margin: 0 0 14px; font-size: 16px; }
        .stat-label { color: var(--muted); font-size: 12px; margin-bottom: 6px; }
        .stat-val { font-size: 26px; font-weight: 800; }
        table { width: 100%; border-collapse: collapse; font-size: 13px; }
        th, td { text-align: left; padding: 10px; border-bottom: 1px solid var(--border); vertical-align: middle; }
        th { color: var(--muted); font-size: 12px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.04em; }
        input, select, textarea {
            background: var(--bg);
            color: #fff;
            border: 1px solid #30374a;
            border-radius: 8px;
            padding: 9px 11px;
            margin-bottom: 10px;
            width: 100%;
            font-size: 13.5px;
        }
        .form-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 12px; }
        button.btn, .btn {
            background: var(--accent);
            color: #fff;
            border: 0;
            border-radius: 8px;
            padding: 9px 15px;
            font-weight: 700;
            font-size: 13px;
            cursor: pointer;
        }
        .btn-sec { background: #262c3d; color: #fff; border: 0; border-radius: 8px; padding: 7px 12px; font-weight: 600; font-size: 12.5px; cursor: pointer; }
        .status {
            background: rgba(29,185,84,.14);
            border: 1px solid var(--green);
            padding: 11px 14px;
            border-radius: 10px;
            margin-bottom: 18px;
            font-size: 13.5px;
        }
        .err-box {
            background: rgba(229,9,20,.14);
            border: 1px solid var(--accent);
            padding: 11px 14px;
            border-radius: 10px;
            margin-bottom: 18px;
            font-size: 13.5px;
        }
        .panel { display: none; }
        .panel.active { display: block; }
        .pill {
            display: inline-block;
            font-size: 11px;
            font-weight: 700;
            padding: 3px 8px;
            border-radius: 999px;
            background: var(--surface-2);
            border: 1px solid var(--border);
        }
        @media (max-width: 860px) {
            body { flex-direction: column; }
            .sidebar { width: 100%; height: auto; position: static; border-right: 0; border-bottom: 1px solid var(--border); }
            .nav-list { flex-direction: row; flex-wrap: wrap; }
            .nav-btn { width: auto; }
            .main { padding: 18px 16px; }
        }
    </style>
</head>
<body>
    <aside class="sidebar">
        <div>
            <div class="brand">
                <span class="brand-dot"></span>
                <div>
                    <div class="brand-title">MEDIACENTER</div>
                    <div class="brand-sub">{{ $user->name }} ({{ $user->role }})</div>
                </div>
            </div>

            <nav class="nav-list" aria-label="Menu Admin">
                <button class="nav-btn active" data-panel="overview">
                    <span>Ringkasan</span>
                </button>
                <button class="nav-btn" data-panel="analytics">
                    <span>Analisa Pengguna</span>
                </button>
                @if ($user->hasAdminRole(['content_admin']))
                <button class="nav-btn" data-panel="m3u">
                    <span>Sumber M3U</span>
                    <span class="nav-badge">{{ $m3uSources->count() }}</span>
                </button>
                <button class="nav-btn" data-panel="announcements">
                    <span>Pengumuman</span>
                    <span class="nav-badge">{{ $announcements->count() }}</span>
                </button>
                <button class="nav-btn" data-panel="releases">
                    <span>Rilis Aplikasi</span>
                    <span class="nav-badge">{{ $releases->count() }}</span>
                </button>
                <button class="nav-btn" data-panel="ads">
                    <span>Iklan Native</span>
                    <span class="nav-badge">{{ $ads->count() }}</span>
                </button>
        @endif

        @if ($user->hasAdminRole(['analytics_admin']))
                <button class="nav-btn" data-panel="feedback">
                    <span>Laporan &amp; Feedback</span>
                    <span class="nav-badge">{{ $feedbacks->where('status', 'open')->count() }}</span>
                </button>
        @endif
                <button class="nav-btn" data-panel="audit">
                    <span>Log Audit &amp; Pengguna</span>
                </button>
            </nav>
        </div>

        <div class="sidebar-foot">
            <a href="{{ route('landing') }}" class="side-link">Halaman Utama (Landing)</a>
            <form method="POST" action="{{ route('admin.logout') }}">
                @csrf
                <button class="btn-sec" style="width:100%;" type="submit">Keluar</button>
            </form>
        </div>
    </aside>

    <main class="main">
        <div class="topbar">
            <div>
                <h1 style="margin:0;font-size:21px;">MediaCenter Admin Console</h1>
                <small style="color:var(--muted);">Kelola M3U, rilis aplikasi, pengumuman, laporan, dan analitik dalam satu panel.</small>
            </div>
        </div>

        @if (session('status'))
            <div class="status">{{ session('status') }}</div>
        @endif
        @if ($errors->any())
            <div class="err-box">{{ $errors->first() }}</div>
        @endif

        <!-- Panel: Overview -->
        <section id="panel-overview" class="panel active">
            <div class="grid">
                <div class="card"><div class="stat-label">Sumber M3U Aktif</div><div class="stat-val">{{ $m3uSources->where('is_active', true)->count() }}</div></div>
                <div class="card"><div class="stat-label">Total Event Analitik</div><div class="stat-val">{{ $analyticsSummary['total_events'] }}</div></div>
                <div class="card"><div class="stat-label">Perangkat Aktif (7 Hari)</div><div class="stat-val">{{ $analyticsSummary['active_installations_7d'] }}</div></div>
                <div class="card"><div class="stat-label">Pengumuman Aktif</div><div class="stat-val">{{ $announcements->where('is_active', true)->count() }}</div></div>
                <div class="card"><div class="stat-label">Laporan Terbuka</div><div class="stat-val">{{ $feedbacks->where('status', 'open')->count() }}</div></div>
            </div>

            <div class="card">
                <h2>Ringkasan Analitik Platform</h2>
                <table>
                    <thead><tr><th>Platform</th><th>Total Event</th></tr></thead>
                    <tbody>
                    @forelse ($analyticsSummary['by_platform'] as $row)
                        <tr><td>{{ $row->platform }}</td><td>{{ $row->total }}</td></tr>
                    @empty
                        <tr><td colspan="2" style="color:var(--muted);">Belum ada event analitik.</td></tr>
                    @endforelse
                    </tbody>
                </table>
            </div>
        </section>

        <!-- Panel: Analisa Pengguna & Durasi -->
        <section id="panel-analytics" class="panel">
            @php
                $totalSec = (int) ($analyticsSummary['total_duration_seconds'] ?? 0);
                $avgSec = (int) ($analyticsSummary['avg_duration_seconds'] ?? 0);
                $fmtDur = function (int $sec): string {
                    if ($sec < 60) return $sec . ' dtk';
                    $m = intdiv($sec, 60);
                    $s = $sec % 60;
                    if ($m < 60) return $m . ' mnt ' . $s . ' dtk';
                    $h = intdiv($m, 60);
                    return $h . ' jam ' . ($m % 60) . ' mnt';
                };
            @endphp
            <div class="grid">
                <div class="card"><div class="stat-label">Pengguna Terdaftar</div><div class="stat-val">{{ $analyticsSummary['total_users'] }}</div></div>
                <div class="card"><div class="stat-label">Perangkat Tersinkron</div><div class="stat-val">{{ $analyticsSummary['total_devices'] }}</div></div>
                <div class="card"><div class="stat-label">Aktif (24 Jam)</div><div class="stat-val">{{ $analyticsSummary['active_installations_24h'] }}</div></div>
                <div class="card"><div class="stat-label">Aktif (7 Hari)</div><div class="stat-val">{{ $analyticsSummary['active_installations_7d'] }}</div></div>
                <div class="card"><div class="stat-label">Total Durasi Sesi/Putar</div><div class="stat-val">{{ $fmtDur($totalSec) }}</div></div>
                <div class="card"><div class="stat-label">Rata-rata Durasi</div><div class="stat-val">{{ $fmtDur($avgSec) }}</div></div>
                <div class="card"><div class="stat-label">Error (7 Hari)</div><div class="stat-val" style="color:var(--accent);">{{ $analyticsSummary['error_events_7d'] }}</div></div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Event Teratas</h2>
                    <table>
                        <thead><tr><th>Event</th><th>Jumlah</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['top_events'] as $ev)
                            <tr><td>{{ $ev->event_name }}</td><td>{{ $ev->total }}</td></tr>
                        @empty
                            <tr><td colspan="2" style="color:var(--muted);">Belum ada data event.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>

                <div class="card">
                    <h2>Distribusi Versi Aplikasi</h2>
                    <table>
                        <thead><tr><th>Versi</th><th>Event</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['by_version'] as $ver)
                            <tr><td>{{ $ver->app_version }}</td><td>{{ $ver->total }}</td></tr>
                        @empty
                            <tr><td colspan="2" style="color:var(--muted);">Belum ada data versi.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Aktif Harian (7 Hari Terakhir / DAU)</h2>
                    <table>
                        <thead><tr><th>Tanggal</th><th>Perangkat Aktif</th><th>Total Event</th></tr></thead>
                        <tbody>
                        @foreach ($analyticsSummary['daily_active_7d'] ?? [] as $day)
                            <tr>
                                <td>{{ $day['date'] }}</td>
                                <td>{{ $day['active_installations'] }}</td>
                                <td>{{ $day['total_events'] }}</td>
                            </tr>
                        @endforeach
                        </tbody>
                    </table>
                </div>

                <div class="card">
                    <h2>Pencarian Katalog Teratas</h2>
                    <table>
                        <thead><tr><th>Kata Kunci</th><th>Jumlah</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['top_searches'] ?? [] as $term => $cnt)
                            <tr><td>{{ $term }}</td><td>{{ $cnt }}</td></tr>
                        @empty
                            <tr><td colspan="2" style="color:var(--muted);">Belum ada pencarian tercatat.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Playlist Katalog Teratas</h2>
                    <table>
                        <thead><tr><th>Playlist</th><th>Dibuka</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['top_playlists'] ?? [] as $pname => $cnt)
                            <tr><td>{{ $pname }}</td><td>{{ $cnt }}</td></tr>
                        @empty
                            <tr><td colspan="2" style="color:var(--muted);">Belum ada data playlist.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>

                <div class="card">
                    <h2>Channel Paling Sering Dibuka</h2>
                    <table>
                        <thead><tr><th>Channel</th><th>Dibuka</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['top_channels'] ?? [] as $cname => $cnt)
                            <tr><td>{{ $cname }}</td><td>{{ $cnt }}</td></tr>
                        @empty
                            <tr><td colspan="2" style="color:var(--muted);">Belum ada data channel.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Error Pemutar (Dikelompokkan)</h2>
                    <table>
                        <thead><tr><th>Kode Error</th><th>Jumlah</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['grouped_player_errors'] ?? [] as $code => $cnt)
                            <tr><td><span class="pill">{{ $code }}</span></td><td>{{ $cnt }}</td></tr>
                        @empty
                            <tr><td colspan="2" style="color:var(--muted);">Tidak ada error pemutar tercatat.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>

                <div class="card">
                    <h2>Kegagalan Sinkronisasi</h2>
                    <table>
                        <thead><tr><th>Target</th><th>Jumlah</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['sync_failures'] ?? [] as $target => $cnt)
                            <tr><td>{{ $target }}</td><td>{{ $cnt }}</td></tr>
                        @empty
                            <tr><td colspan="2" style="color:var(--muted);">Tidak ada kegagalan sinkronisasi.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>


        @if ($user->hasAdminRole(['analytics_admin']))
            <div class="card" style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;">
                <div>
                    <h2 style="margin-bottom:4px;">Retensi Event Analitik ({{ $analyticsSummary['retention_days'] ?? 90 }} Hari)</h2>
                    <div style="font-size:12.5px;color:var(--muted);">Pembersihan otomatis berjalan setiap hari pukul 02:30. Anda juga dapat menjalankan pembersihan manual.</div>
                </div>
                <form method="POST" action="{{ route('admin.analytics.prune') }}" data-confirm="Yakin hapus event analitik lama sekarang?">
                    @csrf
                    <button class="btn-sec" type="submit">Hapus Event Lama Sekarang</button>
                </form>
            </div>
        @endif
        </section>

        @if ($user->hasAdminRole(['content_admin']))
        <!-- Panel: Sumber M3U -->
        <section id="panel-m3u" class="panel">
            <div class="card">
                <h2>CMS Katalog M3U (Link URL atau Upload File .m3u/.m3u8)</h2>
                <form method="POST" action="{{ route('admin.m3u-sources.store') }}" enctype="multipart/form-data">
                    @csrf
                    <div class="form-row">
                        <input name="name" placeholder="Nama Playlist (mis. TV Lokal / CCTV Kota)" required>
                        <select name="category">
                            <option value="TV & CCTV">TV &amp; CCTV</option>
                            <option value="Radio">Radio</option>
                            <option value="Musik">Musik</option>
                            <option value="Favorit">Favorit</option>
                            <option value="Umum">Umum</option>
                        </select>
                        <select name="source_type" id="m3u-source-type">
                            <option value="url">Link URL (.m3u / .m3u8)</option>
                            <option value="file">Upload File (.m3u / .m3u8)</option>
                        </select>
                    </div>
                    <div class="form-row">
                        <input name="region" placeholder="Wilayah (mis. Jawa Tengah)">
                        <input name="city" placeholder="Kota (mis. Semarang)">
                        <input name="language" placeholder="Bahasa (mis. Indonesia)">
                        <select name="status">
                            <option value="published">Publish Langsung</option>
                            <option value="draft">Simpan sebagai Draft</option>
                            <option value="scheduled">Jadwalkan Publikasi</option>
                        </select>
                    </div>
                    <input type="datetime-local" name="scheduled_at" placeholder="Jadwal Publish (jika scheduled)">
                    <div id="m3u-url-wrap">
                        <input name="source_url" placeholder="https://example.com/playlist.m3u8">
                    </div>
                    <div id="m3u-file-wrap" style="display:none;">
                        <input type="file" name="m3u_file" accept=".m3u,.m3u8,.txt">
                    </div>
                    <button class="btn" type="submit">Simpan Sumber M3U</button>
                </form>
            </div>

            <div class="card">
                <h2>Daftar Katalog M3U Backend ({{ $m3uSources->count() }})</h2>
                <table>
                    <thead><tr><th>Nama &amp; Wilayah</th><th>Status CMS</th><th>Stream</th><th>Sumber</th><th>Versi / Aksi</th></tr></thead>
                    <tbody>
                    @forelse ($m3uSources as $src)
                        <tr>
                            <td>
                                <strong>{{ $src->name }}</strong>
                                <div style="font-size:11.5px;color:var(--muted);">
                                    {{ $src->category }}
                                    @if ($src->city || $src->region) &bull; {{ $src->city ?? $src->region }} @endif
                                    @if ($src->language) &bull; {{ $src->language }} @endif
                                </div>
                            </td>
                            <td>
                                <span class="pill">{{ strtoupper($src->status ?? 'published') }}</span>
                                <div style="font-size:11px;color:var(--muted);">{{ $src->is_active ? 'Aktif' : 'Nonaktif' }}</div>
                            </td>
                            <td>
                                <form method="POST" action="{{ route('admin.m3u-sources.stream-status', $src) }}" style="display:flex;gap:4px;align-items:center;">
                                    @csrf
                                    <select name="stream_status" style="margin:0;width:auto;padding:4px 6px;font-size:11.5px;">
                                        @foreach (['online', 'degraded', 'offline'] as $st)
                                            <option value="{{ $st }}" @selected(($src->stream_status ?? 'online') === $st)>{{ $st }}</option>
                                        @endforeach
                                    </select>
                                    <button class="btn-sec" type="submit" style="padding:4px 8px;font-size:11px;">Set</button>
                                </form>
                            </td>
                            <td style="max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">
                                {{ $src->source_type === 'url' ? $src->source_url : basename((string) $src->file_path) }}
                            </td>
                            <td>
                                @if (($src->status ?? 'published') !== 'published')
                                    <form style="display:inline" method="POST" action="{{ route('admin.m3u-sources.publish', $src) }}">@csrf<button class="btn-sec" type="submit">Publish</button></form>
        @endif
                                <form style="display:inline" method="POST" action="{{ route('admin.m3u-sources.toggle', $src) }}">@csrf<button class="btn-sec" type="submit">Toggle</button></form>
                                @if ($src->versions->count() > 1)
                                    @php $prevVer = $src->versions->skip(1)->first(); @endphp
                                    @if ($prevVer)
                                        <form style="display:inline" method="POST" action="{{ route('admin.m3u-sources.rollback', [$src, $prevVer]) }}">@csrf<button class="btn-sec" type="submit">Rollback v{{ $prevVer->version_number }}</button></form>
        @endif
        @endif
                                <form style="display:inline" method="POST" action="{{ route('admin.m3u-sources.delete', $src) }}" data-confirm="Yakin hapus sumber M3U {{ $src->name }}?">@csrf @method('DELETE')<button class="btn" type="submit">Hapus</button></form>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="5" style="color:var(--muted);">Belum ada sumber M3U di backend.</td></tr>
                    @endforelse
                    </tbody>
                </table>
            </div>
        </section>

        <!-- Panel: Pengumuman -->
        <section id="panel-announcements" class="panel">
            <div class="card">
                <h2>Pengumuman &amp; Konten Jarak Jauh</h2>
                <form id="announcement-form" method="POST" action="{{ route('admin.announcements.store') }}">
                    @csrf
                    <div class="form-row">
                        <input name="title" placeholder="Judul pengumuman" required>
                        <select name="type"><option value="info">info</option><option value="maintenance">maintenance</option><option value="feature">feature</option><option value="warning">warning</option></select>
                    </div>
                    <input type="hidden" name="body" id="announcement-body-input">
                    <div id="announcement-editor" class="wysiwyg-editor" style="min-height:130px;margin-bottom:10px;"></div>
                    <button class="btn" type="submit">Tambah Pengumuman</button>
                </form>
            </div>
            <div class="card">
                <h2>Daftar Pengumuman</h2>
                <table>
                    <thead><tr><th>Judul</th><th>Tipe</th><th>Status</th><th>Aksi</th></tr></thead>
                    <tbody>
                    @foreach ($announcements as $a)
                        <tr>
                            <td>{{ $a->title }}</td><td>{{ $a->type }}</td><td>{{ $a->is_active ? 'Aktif' : 'Nonaktif' }}</td>
                            <td>
                                <form style="display:inline" method="POST" action="{{ route('admin.announcements.toggle', $a) }}">@csrf<button class="btn-sec" type="submit">Toggle</button></form>
                                <form style="display:inline" method="POST" action="{{ route('admin.announcements.delete', $a) }}" data-confirm="Yakin hapus pengumuman ini?">@csrf @method('DELETE')<button class="btn" type="submit">Hapus</button></form>
                            </td>
                        </tr>
                    @endforeach
                    </tbody>
                </table>
            </div>
        </section>

        <!-- Panel: Rilis Aplikasi -->
        <section id="panel-releases" class="panel">
            <div class="card">
                <h2>Metadata Rilis Aplikasi</h2>
                <form id="release-form" method="POST" action="{{ route('admin.releases.store') }}">
                    @csrf
                    <div class="form-row">
                        <input name="version" placeholder="Versi (mis. 1.12.2)" required>
                        <input name="build_number" type="number" placeholder="Build number" required>
                        <select name="platform"><option value="android">android</option><option value="android_tv">android_tv</option><option value="windows">windows</option></select>
                        <input name="abi" value="arm64-v8a" required>
                    </div>
                    <input name="download_url" placeholder="https://..." required>
                    <input type="hidden" name="release_notes" id="release-notes-input">
                    <div id="release-notes-editor" class="wysiwyg-editor" style="min-height:130px;margin-bottom:10px;"></div>
                    <button class="btn" type="submit">Simpan Rilis</button>
                </form>
            </div>
            <div class="card">
                <h2>Daftar Rilis ({{ $releases->count() }})</h2>
                <table>
                    <thead><tr><th>Versi</th><th>Build</th><th>Platform</th><th>ABI</th><th>Status</th><th>URL</th><th>Aksi</th></tr></thead>
                    <tbody>
                    @forelse ($releases as $rel)
                        <tr>
                            <td>
                                <strong>{{ $rel->version }}</strong>
                                @if ($rel->min_supported_version)
                                    <div style="font-size:11px;color:var(--muted);">Min: {{ $rel->min_supported_version }}{{ $rel->enforce_min_version ? ' (Wajib)' : '' }}</div>
                                @endif
                            </td>
                            <td>{{ $rel->build_number }}</td>
                            <td>{{ $rel->platform }}</td>
                            <td>{{ $rel->abi }}</td>
                            <td>
                                @if ($rel->is_active)
                                    <span class="pill" style="border-color:var(--green);color:#4ade80;">Aktif</span>
                                @else
                                    <span class="pill" style="border-color:var(--accent);color:#ff8086;">Nonaktif</span>
                                @endif
                            </td>
                            <td style="max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">{{ $rel->download_url }}</td>
                            <td style="white-space:nowrap;">
                                <button
                                    type="button"
                                    class="btn-sec btn-edit-release"
                                    style="padding:4px 8px;font-size:11px;"
                                    data-action="{{ route('admin.releases.update', $rel) }}"
                                    data-version="{{ $rel->version }}"
                                    data-build="{{ $rel->build_number }}"
                                    data-platform="{{ $rel->platform }}"
                                    data-abi="{{ $rel->abi }}"
                                    data-url="{{ $rel->download_url }}"
                                    data-min-version="{{ $rel->min_supported_version ?? '' }}"
                                    data-enforce="{{ $rel->enforce_min_version ? '1' : '0' }}"
                                    data-checksum="{{ $rel->checksum_sha256 ?? '' }}"
                                    data-notes="{{ strip_tags($rel->release_notes ?? '') }}"
                                >Edit</button>
                                <form style="display:inline" method="POST" action="{{ route('admin.releases.toggle', $rel) }}">
                                    @csrf
                                    <button class="btn-sec" type="submit" style="padding:4px 8px;font-size:11px;">{{ $rel->is_active ? 'Nonaktifkan' : 'Aktifkan' }}</button>
                                </form>
                                <form style="display:inline" method="POST" action="{{ route('admin.releases.delete', $rel) }}" data-confirm="Yakin hapus rilis {{ $rel->version }} ({{ $rel->platform }})?">
                                    @csrf @method('DELETE')
                                    <button class="btn" type="submit" style="padding:4px 8px;font-size:11px;">Hapus</button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="7" style="color:var(--muted);">Belum ada metadata rilis.</td></tr>
                    @endforelse
                    </tbody>
                </table>
            </div>

            <div id="release-edit-modal" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.68);z-index:90;align-items:center;justify-content:center;padding:16px;">
                <div class="card" style="width:100%;max-width:560px;margin:0;position:relative;">
                    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;">
                        <h2 style="margin:0;">Edit Metadata Rilis</h2>
                        <button type="button" id="release-edit-close" class="btn-sec" style="padding:4px 10px;">Tutup</button>
                    </div>
                    <form id="release-edit-form" method="POST">
                        @csrf
                        @method('PUT')
                        <div class="form-row">
                            <input name="version" id="edit-rel-version" placeholder="Versi" required>
                            <input name="build_number" id="edit-rel-build" type="number" placeholder="Build" required>
                            <select name="platform" id="edit-rel-platform">
                                <option value="android">android</option>
                                <option value="android_tv">android_tv</option>
                                <option value="windows">windows</option>
                            </select>
                            <input name="abi" id="edit-rel-abi" placeholder="ABI" required>
                        </div>
                        <input name="download_url" id="edit-rel-url" placeholder="https://..." required>
                        <div class="form-row">
                            <input name="min_supported_version" id="edit-rel-min-version" placeholder="Versi minimum (opsional)">
                            <input name="checksum_sha256" id="edit-rel-checksum" placeholder="SHA-256 (opsional)">
                        </div>
                        <label style="display:flex;align-items:center;gap:8px;font-size:12.5px;margin-bottom:10px;color:var(--muted);">
                            <input type="checkbox" name="enforce_min_version" id="edit-rel-enforce" value="1" style="width:auto;margin:0;">
                            Wajibkan update jika di bawah versi minimum (Force Update)
                        </label>
                        <textarea name="release_notes" id="edit-rel-notes" rows="3" placeholder="Catatan rilis"></textarea>
                        <button class="btn" type="submit">Simpan Perubahan</button>
                    </form>
                </div>
            </div>
        </section>

        <!-- Panel: Iklan Native -->
        <section id="panel-ads" class="panel">
            <div class="card">
                <h2>Analitik Performa Iklan</h2>
                <div class="grid" style="margin-bottom:14px;">
                    <div class="card" style="margin:0;padding:12px;">
                        <div class="stat-label">Kampanye Aktif</div>
                        <div class="stat">{{ $adAnalytics['active_campaigns'] }} / {{ $adAnalytics['total_campaigns'] }}</div>
                    </div>
                    <div class="card" style="margin:0;padding:12px;">
                        <div class="stat-label">Total Tayangan</div>
                        <div class="stat">{{ number_format($adAnalytics['total_impressions']) }}</div>
                        <div style="font-size:11px;color:var(--muted);">24j: {{ number_format($adAnalytics['impressions_24h']) }}</div>
                    </div>
                    <div class="card" style="margin:0;padding:12px;">
                        <div class="stat-label">Total Klik</div>
                        <div class="stat">{{ number_format($adAnalytics['total_clicks']) }}</div>
                        <div style="font-size:11px;color:var(--muted);">24j: {{ number_format($adAnalytics['clicks_24h']) }}</div>
                    </div>
                    <div class="card" style="margin:0;padding:12px;">
                        <div class="stat-label">CTR Keseluruhan</div>
                        <div class="stat">{{ $adAnalytics['overall_ctr'] }}%</div>
                        <div style="font-size:11px;color:var(--muted);">Reach 7h: {{ number_format($adAnalytics['unique_reach_7d']) }} device</div>
                    </div>
                </div>

                <div class="form-row" style="align-items:start;">
                    <div class="card" style="margin:0;padding:12px;">
                        <h3 style="margin-top:0;font-size:14px;">Performa per Lokasi (Placement)</h3>
                        <table>
                            <thead><tr><th>Lokasi</th><th>Iklan</th><th>Tayang</th><th>Klik</th><th>CTR</th></tr></thead>
                            <tbody>
                            @foreach ($adAnalytics['by_placement'] as $pl => $row)
                                <tr>
                                    <td>{{ $pl }}</td>
                                    <td>{{ $row['campaigns'] }}</td>
                                    <td>{{ number_format($row['impressions']) }}</td>
                                    <td>{{ number_format($row['clicks']) }}</td>
                                    <td><strong>{{ $row['ctr'] }}%</strong></td>
                                </tr>
                            @endforeach
                            </tbody>
                        </table>
                    </div>

                    <div class="card" style="margin:0;padding:12px;">
                        <h3 style="margin-top:0;font-size:14px;">Performa per Platform (7 Hari)</h3>
                        <table>
                            <thead><tr><th>Platform</th><th>Tayang</th><th>Klik</th><th>CTR</th></tr></thead>
                            <tbody>
                            @forelse ($adAnalytics['by_platform'] as $plat => $row)
                                <tr>
                                    <td>{{ strtoupper($plat) }}</td>
                                    <td>{{ number_format($row['impressions']) }}</td>
                                    <td>{{ number_format($row['clicks']) }}</td>
                                    <td><strong>{{ $row['ctr'] }}%</strong></td>
                                </tr>
                            @empty
                                <tr><td colspan="4" style="color:var(--muted);">Belum ada event iklan 7 hari terakhir.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="card" style="margin:14px 0 0;padding:12px;">
                    <h3 style="margin-top:0;font-size:14px;">Tren Tayangan &amp; Klik 7 Hari Terakhir</h3>
                    <table>
                        <thead><tr><th>Tanggal</th><th>Tayangan</th><th>Klik</th><th>CTR (%)</th></tr></thead>
                        <tbody>
                        @foreach ($adAnalytics['daily_7d'] as $day)
                            <tr>
                                <td>{{ $day['date'] }}</td>
                                <td>{{ number_format($day['impressions']) }}</td>
                                <td>{{ number_format($day['clicks']) }}</td>
                                <td>{{ $day['ctr'] }}%</td>
                            </tr>
                        @endforeach
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="card">
                <h2>Tambah Iklan Native (Upload File atau URL Image / Video)</h2>
                <form method="POST" action="{{ route('admin.ads.store') }}" enctype="multipart/form-data">
                    @csrf
                    <div class="form-row">
                        <input name="title" placeholder="Judul Iklan" required>
                        <select name="media_type">
                            <option value="image">Image (Banner / Poster)</option>
                            <option value="video">Video (MP4 / WebM / MOV)</option>
                        </select>
                        <select name="placement" id="ad-placement-select">
                            @foreach (\App\Models\AdCampaign::PLACEMENTS as $plKey => $plLabel)
                                @php $spec = \App\Models\AdCampaign::PLACEMENT_IMAGE_SPECS[$plKey] ?? '1200 × 675 px (16:9)'; @endphp
                                <option value="{{ $plKey }}" data-spec="{{ $spec }}">{{ $plLabel }} — {{ $spec }}</option>
                            @endforeach
                        </select>
                    </div>
                    <div id="ad-placement-spec-hint" style="margin:6px 0 8px;padding:8px 12px;border-radius:8px;background:var(--surface-2);border:1px solid var(--border);font-size:12px;color:var(--muted);">
                        Ukuran gambar ideal: <strong id="ad-placement-spec-value" style="color:var(--text);">1200 × 675 px (Rasio 16:9, max 25MB)</strong> &bull; Format disarankan: JPG / PNG / WebP (tanpa teks terlalu mepet ke tepi).
                    </div>
                    <div style="margin:8px 0;">
                        <label style="display:block;font-size:12px;color:var(--muted);margin-bottom:4px;">
                            Upload File Iklan (Gambar: JPG/PNG/WebP/GIF atau Video: MP4/WebM/MOV, maks 25MB)
                        </label>
                        <input type="file" name="media_file" accept="image/jpeg,image/png,image/webp,image/gif,video/mp4,video/webm,video/quicktime">
                    </div>
                    <input name="media_url" placeholder="Atau URL Media Eksternal jika tidak upload file (https://...)">
                    <input name="target_url" placeholder="URL Tujuan saat diklik (opsional, https://...)">
                    <textarea name="description" rows="2" placeholder="Deskripsi singkat iklan"></textarea>
                    <button class="btn" type="submit">Simpan Iklan</button>
                </form>
            </div>

            <div class="card">
                <h2>Daftar Iklan &amp; Statistik Detail ({{ $ads->count() }})</h2>
                <table>
                    <thead><tr><th>Preview &amp; Judul</th><th>Media</th><th>Lokasi</th><th>Tayang / Klik / CTR</th><th>Reach 7h / 24j</th><th>Status</th><th>Aksi</th></tr></thead>
                    <tbody>
                    @forelse ($ads as $ad)
                        @php
                            $adCtr = $ad->impressions_count > 0 ? round(($ad->clicks_count / $ad->impressions_count) * 100, 2) : 0;
                            $st = $adAnalytics['per_ad'][$ad->id] ?? ['reach_7d' => 0, 'impressions_24h' => 0, 'clicks_24h' => 0];
                        @endphp
                        <tr>
                            <td>
                                <div style="display:flex;align-items:center;gap:10px;">
                                    @if ($ad->media_type === 'image')
                                        <img src="{{ $ad->media_url }}" alt="{{ $ad->title }}" style="width:64px;height:42px;object-fit:contain;background:#090b10;border-radius:6px;border:1px solid var(--border);">
                                    @else
                                        <span class="pill">VIDEO</span>
                                    @endif
                                    <div>
                                        <strong>{{ $ad->title }}</strong>
                                        <div style="font-size:11px;color:var(--muted);max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">
                                            <a href="{{ $ad->media_url }}" target="_blank" rel="noopener noreferrer" style="color:#38bdf8;">{{ $ad->media_url }}</a>
                                        </div>
                                    </div>
                                </div>
                            </td>
                            <td>{{ strtoupper($ad->media_type) }}</td>
                            <td>{{ $ad->placement }}</td>
                            <td>
                                <strong>{{ number_format($ad->impressions_count) }}</strong> / <strong>{{ number_format($ad->clicks_count) }}</strong>
                                <div style="font-size:11px;color:#4ade80;">CTR: {{ $adCtr }}%</div>
                            </td>
                            <td style="font-size:12px;">
                                Reach: {{ $st['reach_7d'] }}<br>
                                24j: {{ $st['impressions_24h'] }}t / {{ $st['clicks_24h'] }}k
                            </td>
                            <td>{{ $ad->is_active ? 'Aktif' : 'Nonaktif' }} ({{ $ad->approval_status ?? 'approved' }})</td>
                            <td>
                                @if (($ad->approval_status ?? 'approved') === 'pending')
                                    <form style="display:inline" method="POST" action="{{ route('admin.ads.approve', $ad) }}">@csrf<button class="btn-sec" type="submit" style="border-color:#22c55e;color:#4ade80;">Approve</button></form>
                                    <form style="display:inline" method="POST" action="{{ route('admin.ads.reject', $ad) }}">@csrf<button class="btn-sec" type="submit" style="border-color:#ef4444;color:#f87171;">Reject</button></form>
                                @else
                                    <form style="display:inline" method="POST" action="{{ route('admin.ads.toggle', $ad) }}">@csrf<button class="btn-sec" type="submit">Toggle</button></form>
                                @endif
                                <form style="display:inline" method="POST" action="{{ route('admin.ads.delete', $ad) }}" data-confirm="Yakin hapus iklan {{ $ad->title }}?">@csrf @method('DELETE')<button class="btn" type="submit">Hapus</button></form>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="7" style="color:var(--muted);">Belum ada iklan.</td></tr>
                    @endforelse
                    </tbody>
                </table>
            </div>
        </section>
        @endif

        @if ($user->hasAdminRole(['analytics_admin']))
        <!-- Panel: Feedback -->
        <section id="panel-feedback" class="panel">
            <div class="card">
                <h2>Laporan Masalah, Permintaan Fitur &amp; Komunikasi 2 Arah</h2>
                @forelse ($feedbacks as $f)
                    <div style="border:1px solid var(--border);border-radius:10px;padding:16px;margin-bottom:14px;background:var(--surface);">
                        <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;margin-bottom:10px;">
                            <div>
                                <strong>#{{ $f->id }}</strong>
                                <span class="pill" style="margin-left:6px;">{{ $f->category }}</span>
                                <span class="pill" style="margin-left:4px;">{{ $f->status }}</span>
                                <span style="font-size:12px;color:var(--muted);margin-left:8px;">
                                    Pengirim: {{ $f->user?->name ?? 'Guest' }}
                                    @if($f->user?->email) ({{ $f->user->email }}) @endif
                                    &bull; {{ $f->platform }} {{ $f->app_version }}
                                    &bull; {{ $f->created_at?->format('d M Y H:i') }}
                                </span>
                            </div>
                            <form method="POST" action="{{ route('admin.feedback.status', $f) }}" style="display:flex;gap:6px;align-items:center;">
                                @csrf
                                <select name="status" style="margin:0;width:auto;">
                                    @foreach (['open','in_review','resolved','closed'] as $st)
                                        <option value="{{ $st }}" @selected($f->status === $st)>{{ $st }}</option>
                                    @endforeach
                                </select>
                                <button class="btn-sec" type="submit">Ubah Status</button>
                            </form>
                        </div>

                        <div style="background:#0a0a0a;border:1px solid var(--border);border-radius:8px;padding:10px 12px;margin-bottom:10px;">
                            <div style="font-size:11px;color:var(--muted);margin-bottom:4px;">Pesan Awal:</div>
                            <div>{{ $f->message }}</div>
                        </div>

                        @if ($f->messages->isNotEmpty())
                            <div style="display:flex;flex-direction:column;gap:8px;margin-bottom:12px;">
                                @foreach ($f->messages as $msg)
                                    <div style="padding:8px 12px;border-radius:8px;border:1px solid var(--border);background:{{ $msg->sender_type === 'admin' ? 'rgba(56,189,248,0.08)' : 'rgba(255,255,255,0.03)' }};">
                                        <div style="font-size:11px;color:{{ $msg->sender_type === 'admin' ? '#38bdf8' : '#a1a1aa' }};margin-bottom:2px;">
                                            <strong>{{ $msg->sender_type === 'admin' ? 'Admin' : ($msg->sender_name ?? 'Pengguna') }}</strong>
                                            &bull; {{ $msg->created_at?->format('d M Y H:i') }}
                                        </div>
                                        <div style="font-size:13.5px;">{{ $msg->body }}</div>
                                    </div>
                                @endforeach
                            </div>
                        @endif

                        <form method="POST" action="{{ route('admin.feedback.reply', $f) }}" style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
                            @csrf
                            <input type="text" name="body" placeholder="Tulis balasan ke pengguna..." required minlength="2" maxlength="2000" style="flex:1;min-width:220px;margin:0;">
                            <select name="status" style="margin:0;width:auto;">
                                <option value="">Pertahankan status</option>
                                <option value="in_review">in_review</option>
                                <option value="resolved">resolved</option>
                                <option value="closed">closed</option>
                            </select>
                            <button class="btn" type="submit">Kirim Balasan</button>
                        </form>
                    </div>
                @empty
                    <p style="color:var(--muted);">Belum ada laporan atau permintaan fitur.</p>
                @endforelse
            </div>
        </section>
        @endif

        <!-- Panel: Audit & Users -->
        <section id="panel-audit" class="panel">
            @if ($user->role === 'super_admin')
            <div class="card">
                <h2>Manajemen Pengguna, Toko &amp; Produk ({{ $users->total() }})</h2>
                <form method="GET" action="{{ route('admin.dashboard') }}" style="display:flex;gap:8px;flex-wrap:wrap;margin-bottom:12px;align-items:center;">
                    <input type="hidden" name="tab" value="audit">
                    <input name="user_q" value="{{ $userQ }}" placeholder="Cari nama, email, ID, atau nama/slug toko..." style="flex:1;min-width:200px;margin:0;">
                    <select name="user_status" style="width:auto;margin:0;">
                        <option value="all" @selected($userStatus === 'all')>Semua Status</option>
                        <option value="active" @selected($userStatus === 'active')>Aktif</option>
                        <option value="suspended" @selected($userStatus === 'suspended')>Suspend</option>
                    </select>
                    <select name="user_role" style="width:auto;margin:0;">
                        <option value="all" @selected($userRole === 'all')>Semua Role</option>
                        <option value="user" @selected($userRole === 'user')>User</option>
                        <option value="super_admin" @selected($userRole === 'super_admin')>Super Admin</option>
                        <option value="content_admin" @selected($userRole === 'content_admin')>Content Admin</option>
                        <option value="analytics_admin" @selected($userRole === 'analytics_admin')>Analytics Admin</option>
                    </select>
                    <button class="btn" type="submit">Cari</button>
                    <a class="btn-sec" href="{{ route('admin.dashboard', ['tab' => 'audit']) }}" style="text-decoration:none;padding:8px 12px;border-radius:8px;">Reset</a>
                </form>
                <table>
                    <thead><tr><th>Pengguna</th><th>Toko &amp; Domain</th><th>Produk Dijual</th><th>Status</th><th>Aksi Suspend / Hapus</th></tr></thead>
                    <tbody>
                    @forelse ($users as $u)
                        <tr>
                            <td>
                                <strong>#{{ $u->id }} {{ $u->name }}</strong>
                                <div style="font-size:11.5px;color:var(--muted);">{{ $u->email }} &bull; {{ $u->role }}</div>
                            </td>
                            <td>
                                @if ($u->store)
                                    <strong>{{ $u->store->name }}</strong> ({{ $u->store->store_type }})
                                    <div style="font-size:11.5px;color:var(--muted);">/{{ $u->store->slug }}</div>
                                @else
                                    <span style="color:var(--muted);">Tidak punya toko</span>
                                @endif
                            </td>
                            <td>
                                @if ($u->store && $u->store->products->isNotEmpty())
                                    <span class="pill">{{ $u->store->products->count() }} produk</span>
                                    <div style="font-size:11px;color:var(--muted);margin-top:4px;">
                                        {{ $u->store->products->take(4)->pluck('name')->join(', ') }}
                                    </div>
                                @else
                                    <span style="color:var(--muted);">-</span>
                                @endif
                            </td>
                            <td>
                                @if ($u->isSuspended())
                                    <span class="pill" style="border-color:var(--accent);color:#ff8086;">
                                        {{ !$u->is_active ? 'Suspend Permanen' : 'Suspend s/d ' . $u->suspended_until?->format('d/m H:i') }}
                                    </span>
                                @else
                                    <span class="pill" style="border-color:var(--green);color:#4ade80;">Aktif</span>
                                @endif
                            </td>
                            <td>
                                @if ($u->id !== $user->id)
                                    <form method="POST" action="{{ route('admin.users.suspend', $u) }}" data-confirm="Yakin terapkan perubahan status suspend untuk {{ $u->email }}?" style="display:flex;gap:4px;flex-wrap:wrap;margin-bottom:4px;">
                                        @csrf
                                        <select name="mode" style="margin:0;width:auto;padding:4px 6px;font-size:11px;">
                                            <option value="temporary">Suspend 7 Hari</option>
                                            <option value="permanent">Suspend Permanen</option>
                                            <option value="unsuspend">Aktifkan</option>
                                        </select>
                                        <input type="hidden" name="days" value="7">
                                        <button class="btn-sec" type="submit" style="padding:4px 8px;font-size:11px;">Terapkan</button>
                                    </form>
                                    <form method="POST" action="{{ route('admin.users.delete', $u) }}" data-confirm="PERINGATAN: Yakin hapus permanen user {{ $u->email }} beserta data tokonya?" style="display:inline;">
                                        @csrf @method('DELETE')
                                        <button class="btn" type="submit" style="padding:4px 8px;font-size:11px;">Hapus User</button>
                                    </form>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="5" style="color:var(--muted);">Tidak ada pengguna yang cocok dengan filter.</td></tr>
                    @endforelse
                    </tbody>
                </table>
                @if ($users->lastPage() > 1)
                <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px;font-size:12.5px;color:var(--muted);">
                    <span>Halaman {{ $users->currentPage() }} dari {{ $users->lastPage() }} (Total {{ $users->total() }} pengguna)</span>
                    <div style="display:flex;gap:8px;">
                        @if ($users->previousPageUrl())
                            <a class="btn-sec" style="text-decoration:none;padding:6px 10px;border-radius:8px;" href="{{ $users->appends(['tab' => 'audit'])->previousPageUrl() }}">&larr; Sebelumnya</a>
                        @endif
                        @if ($users->nextPageUrl())
                            <a class="btn-sec" style="text-decoration:none;padding:6px 10px;border-radius:8px;" href="{{ $users->appends(['tab' => 'audit'])->nextPageUrl() }}">Berikutnya &rarr;</a>
                        @endif
                    </div>
                </div>
                @endif
            </div>
            @endif

            <div class="card">
                <h2>Log Audit Admin ({{ $auditLogs->total() }})</h2>
                <form method="GET" action="{{ route('admin.dashboard') }}" style="display:flex;gap:8px;flex-wrap:wrap;margin-bottom:12px;align-items:center;">
                    <input type="hidden" name="tab" value="audit">
                    <input name="log_q" value="{{ $logQ }}" placeholder="Cari admin, aksi, atau target..." style="flex:1;min-width:180px;margin:0;">
                    <select name="log_action" style="width:auto;margin:0;">
                        <option value="">Semua Aksi</option>
                        @foreach ($auditActions as $act)
                            <option value="{{ $act }}" @selected($logAction === $act)>{{ $act }}</option>
                        @endforeach
                    </select>
                    <input type="date" name="log_date_from" value="{{ $logDateFrom }}" style="width:auto;margin:0;" title="Dari tanggal">
                    <input type="date" name="log_date_to" value="{{ $logDateTo }}" style="width:auto;margin:0;" title="Sampai tanggal">
                    <button class="btn" type="submit">Filter</button>
                    <a class="btn-sec" href="{{ route('admin.dashboard', ['tab' => 'audit']) }}" style="text-decoration:none;padding:8px 12px;border-radius:8px;">Reset</a>
                </form>
                <table>
                    <thead><tr><th>Waktu</th><th>Admin</th><th>Aksi</th><th>Target</th><th>Detail</th></tr></thead>
                    <tbody>
                    @forelse ($auditLogs as $log)
                        <tr>
                            <td style="white-space:nowrap;">{{ $log->created_at }}</td>
                            <td>{{ $log->adminUser?->email ?? '-' }}</td>
                            <td><span class="pill">{{ $log->action }}</span></td>
                            <td>{{ $log->target_type }}#{{ $log->target_id }}</td>
                            <td style="font-size:11.5px;color:var(--muted);max-width:260px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">
                                {{ !empty($log->details) ? json_encode($log->details, JSON_UNESCAPED_SLASHES) : '-' }}
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="5" style="color:var(--muted);">Belum ada log audit yang cocok.</td></tr>
                    @endforelse
                    </tbody>
                </table>
                @if ($auditLogs->lastPage() > 1)
                <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px;font-size:12.5px;color:var(--muted);">
                    <span>Halaman {{ $auditLogs->currentPage() }} dari {{ $auditLogs->lastPage() }} (Total {{ $auditLogs->total() }} log)</span>
                    <div style="display:flex;gap:8px;">
                        @if ($auditLogs->previousPageUrl())
                            <a class="btn-sec" style="text-decoration:none;padding:6px 10px;border-radius:8px;" href="{{ $auditLogs->appends(['tab' => 'audit'])->previousPageUrl() }}">&larr; Sebelumnya</a>
                        @endif
                        @if ($auditLogs->nextPageUrl())
                            <a class="btn-sec" style="text-decoration:none;padding:6px 10px;border-radius:8px;" href="{{ $auditLogs->appends(['tab' => 'audit'])->nextPageUrl() }}">Berikutnya &rarr;</a>
                        @endif
                    </div>
                </div>
                @endif
            </div>
        </section>
    </main>

    <script>
        (function () {
            const buttons = document.querySelectorAll('.nav-btn[data-panel]');
            const panels = document.querySelectorAll('.panel');
            function activate(key) {
                buttons.forEach((b) => b.classList.toggle('active', b.dataset.panel === key));
                panels.forEach((p) => p.classList.toggle('active', p.id === 'panel-' + key));
                try { sessionStorage.setItem('mc_admin_tab', key); } catch (_) {}
            }
            buttons.forEach((b) => b.addEventListener('click', () => activate(b.dataset.panel)));
            try {
                const urlTab = new URLSearchParams(window.location.search).get('tab');
                const saved = urlTab || sessionStorage.getItem('mc_admin_tab');
                if (saved && document.getElementById('panel-' + saved)) {
                    activate(saved);
                }
            } catch (_) {}

            document.querySelectorAll('form[data-confirm]').forEach((form) => {
                form.addEventListener('submit', (e) => {
                    const msg = form.getAttribute('data-confirm');
                    if (msg && !window.confirm(msg)) {
                        e.preventDefault();
                    }
                });
            });

            const relModal = document.getElementById('release-edit-modal');
            const relForm = document.getElementById('release-edit-form');
            const relClose = document.getElementById('release-edit-close');
            if (relModal && relForm) {
                document.querySelectorAll('.btn-edit-release').forEach((btn) => {
                    btn.addEventListener('click', () => {
                        relForm.action = btn.dataset.action || '';
                        document.getElementById('edit-rel-version').value = btn.dataset.version || '';
                        document.getElementById('edit-rel-build').value = btn.dataset.build || '';
                        document.getElementById('edit-rel-platform').value = btn.dataset.platform || 'android';
                        document.getElementById('edit-rel-abi').value = btn.dataset.abi || '';
                        document.getElementById('edit-rel-url').value = btn.dataset.url || '';
                        document.getElementById('edit-rel-min-version').value = btn.dataset.minVersion || '';
                        document.getElementById('edit-rel-checksum').value = btn.dataset.checksum || '';
                        document.getElementById('edit-rel-enforce').checked = btn.dataset.enforce === '1';
                        document.getElementById('edit-rel-notes').value = btn.dataset.notes || '';
                        relModal.style.display = 'flex';
                    });
                });
                if (relClose) {
                    relClose.addEventListener('click', () => { relModal.style.display = 'none'; });
                }
                relModal.addEventListener('click', (e) => {
                    if (e.target === relModal) relModal.style.display = 'none';
                });
            }

            const srcSel = document.getElementById('m3u-source-type');
            const urlWrap = document.getElementById('m3u-url-wrap');
            const fileWrap = document.getElementById('m3u-file-wrap');
            if (srcSel && urlWrap && fileWrap) {
                const toggleInputs = () => {
                    const isFile = srcSel.value === 'file';
                    urlWrap.style.display = isFile ? 'none' : 'block';
                    fileWrap.style.display = isFile ? 'block' : 'none';
                };
                srcSel.addEventListener('change', toggleInputs);
                toggleInputs();
            }

            const adSel = document.getElementById('ad-placement-select');
            const adSpecVal = document.getElementById('ad-placement-spec-value');
            if (adSel && adSpecVal) {
                const syncAdSpec = () => {
                    const opt = adSel.options[adSel.selectedIndex];
                    if (opt && opt.dataset.spec) {
                        adSpecVal.textContent = opt.dataset.spec;
                    }
                };
                adSel.addEventListener('change', syncAdSpec);
                syncAdSpec();
            }
        })();
    </script>
    <style>
        .ql-toolbar.ql-snow {
            background: var(--surface-2);
            border-color: var(--border) !important;
            border-radius: 8px 8px 0 0;
        }
        .ql-container.ql-snow {
            background: var(--surface);
            color: var(--text);
            border-color: var(--border) !important;
            border-radius: 0 0 8px 8px;
            font-size: 14px;
        }
        .ql-snow .ql-stroke { stroke: var(--text); }
        .ql-snow .ql-fill { fill: var(--text); }
        .ql-snow .ql-picker { color: var(--text); }
        .ql-snow .ql-picker-options { background: var(--surface-2); border-color: var(--border); }
        .ql-editor.ql-blank::before { color: var(--muted); }
    </style>
    <script src="https://cdn.jsdelivr.net/npm/quill@2.0.2/dist/quill.min.js"></script>
    <script>
        (function () {
            if (typeof Quill === 'undefined') return;
            const toolbar = [
                [{ header: [1, 2, 3, false] }],
                ['bold', 'italic', 'underline', 'strike'],
                [{ list: 'ordered' }, { list: 'bullet' }],
                ['blockquote', 'code-block', 'link'],
                ['clean']
            ];

            const annEl = document.getElementById('announcement-editor');
            const annInput = document.getElementById('announcement-body-input');
            const annForm = document.getElementById('announcement-form');
            if (annEl && annInput && annForm) {
                const annQuill = new Quill(annEl, {
                    theme: 'snow',
                    placeholder: 'Tulis isi pengumuman (mendukung heading, tebal, miring, list, tautan)...',
                    modules: { toolbar }
                });
                annForm.addEventListener('submit', function (e) {
                    const html = annQuill.root.innerHTML.trim();
                    const plain = annQuill.getText().trim();
                    if (!plain) {
                        e.preventDefault();
                        alert('Isi pengumuman wajib diisi.');
                        return;
                    }
                    annInput.value = html;
                });
            }

            const relEl = document.getElementById('release-notes-editor');
            const relInput = document.getElementById('release-notes-input');
            const relForm = document.getElementById('release-form');
            if (relEl && relInput && relForm) {
                const relQuill = new Quill(relEl, {
                    theme: 'snow',
                    placeholder: 'Tulis catatan rilis / changelog...',
                    modules: { toolbar }
                });
                relForm.addEventListener('submit', function () {
                    const plain = relQuill.getText().trim();
                    relInput.value = plain ? relQuill.root.innerHTML.trim() : '';
                });
            }
        })();
    </script>
</body>
</html>
