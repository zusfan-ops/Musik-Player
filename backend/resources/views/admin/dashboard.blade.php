<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Panel — MediaCenter</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500;600&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/quill@2.0.2/dist/quill.snow.css" rel="stylesheet" crossorigin="anonymous">
    <style>
        :root {
            color-scheme: dark;
            --bg: #000000;
            --sidebar: #09090b;
            --surface: #0e0e0e;
            --surface-2: #161616;
            --surface-3: #1c1c1f;
            --border: #242424;
            --border-hover: #3a3a3a;
            --text: #ffffff;
            --text-muted: #9a9a9e;
            --text-dim: #636366;
            --accent: #e50914;
            --accent-hover: #c80812;
            --accent-soft: rgba(229, 9, 20, 0.14);
            --success: #1db954;
            --success-text: #4ade80;
            --success-soft: rgba(29, 185, 84, 0.14);
            --warning: #f59e0b;
            --warning-text: #fbbf24;
            --warning-soft: rgba(245, 158, 11, 0.14);
            --info: #38bdf8;
            --info-soft: rgba(56, 189, 248, 0.10);
            --danger-text: #f87171;
            --danger-soft: rgba(239, 68, 68, 0.14);
            --row-hover: rgba(255, 255, 255, 0.025);
            --user-msg-bg: rgba(255, 255, 255, 0.03);
            --overlay-bg: rgba(0, 0, 0, 0.72);
            --focus-ring: rgba(229, 9, 20, 0.35);
            --radius-sm: 6px;
            --radius-md: 8px;
            --radius-lg: 12px;
        }

        * { box-sizing: border-box; }

        html {
            color-scheme: dark;
            background: var(--bg);
            color: var(--text);
        }

        body {
            font-family: 'Inter', system-ui, -apple-system, BlinkMacSystemFont, sans-serif;
            background: var(--bg);
            color: var(--text);
            margin: 0;
            min-height: 100vh;
            display: flex;
            font-size: 14px;
            line-height: 1.5;
            -webkit-font-smoothing: antialiased;
        }

        body.drawer-open,
        body.modal-open {
            overflow: hidden;
        }

        .mono {
            font-family: 'JetBrains Mono', ui-monospace, SFMono-Regular, monospace;
        }

        .num {
            font-variant-numeric: tabular-nums;
        }

        .icon {
            width: 16px;
            height: 16px;
            flex-shrink: 0;
            display: inline-block;
            vertical-align: middle;
        }

        .is-hidden {
            display: none !important;
        }

        .text-muted { color: var(--text-muted); }
        .text-dim { color: var(--text-dim); }
        .text-accent { color: var(--accent); }
        .text-success { color: var(--success-text); }
        .text-info { color: var(--info); }
        .text-xs { font-size: 11.5px; }
        .text-sm { font-size: 12.5px; }
        .mt-1 { margin-top: 4px; }
        .mt-3 { margin-top: 14px; }

        a { color: var(--info); }
        a:focus-visible,
        button:focus-visible,
        input:focus-visible,
        select:focus-visible,
        textarea:focus-visible {
            outline: 2px solid var(--accent);
            outline-offset: 2px;
        }

        /* Mobile Topbar & Drawer Backdrop */
        .mobile-bar {
            display: none;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 12px 16px;
            background: var(--sidebar);
            border-bottom: 1px solid var(--border);
            position: sticky;
            top: 0;
            z-index: 45;
        }

        .mobile-brand {
            display: flex;
            align-items: center;
            gap: 10px;
            min-width: 0;
        }

        .mobile-title-wrap {
            min-width: 0;
        }

        .mobile-brand-kicker {
            font-size: 10.5px;
            font-weight: 700;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            color: var(--text-dim);
        }

        .mobile-panel-title {
            font-size: 14px;
            font-weight: 700;
            color: var(--text);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .mobile-menu-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 38px;
            height: 38px;
            border-radius: var(--radius-md);
            background: var(--surface-2);
            border: 1px solid var(--border);
            color: var(--text);
            cursor: pointer;
            flex-shrink: 0;
        }

        .mobile-menu-btn:hover {
            border-color: var(--border-hover);
            background: var(--surface-3);
        }

        .sidebar-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            background: var(--overlay-bg);
            backdrop-filter: blur(4px);
            -webkit-backdrop-filter: blur(4px);
            z-index: 55;
        }

        .sidebar-backdrop.is-open {
            display: block;
        }

        /* Sidebar */
        .sidebar {
            width: 264px;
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
            overflow-y: auto;
        }

        .brand {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 4px 10px 16px;
            border-bottom: 1px solid var(--border);
            margin-bottom: 14px;
        }

        .brand-left {
            display: flex;
            align-items: center;
            gap: 10px;
            min-width: 0;
        }

        .brand-dot {
            width: 10px;
            height: 10px;
            background: var(--accent);
            border-radius: 2px;
            flex-shrink: 0;
        }

        .brand-title {
            font-weight: 800;
            font-size: 14.5px;
            letter-spacing: 0.04em;
        }

        .brand-sub {
            font-size: 11.5px;
            color: var(--text-muted);
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .sidebar-close-btn {
            display: none;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 32px;
            border-radius: var(--radius-sm);
            background: var(--surface-2);
            border: 1px solid var(--border);
            color: var(--text-muted);
            cursor: pointer;
            flex-shrink: 0;
        }

        .sidebar-close-btn:hover {
            color: var(--text);
            border-color: var(--border-hover);
        }

        .nav-list {
            display: flex;
            flex-direction: column;
            gap: 3px;
        }

        .nav-group-label {
            font-size: 10.5px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.06em;
            color: var(--text-dim);
            padding: 12px 10px 4px;
        }

        .nav-group-label:first-child {
            padding-top: 2px;
        }

        .nav-btn {
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: transparent;
            color: var(--text-muted);
            border: 0;
            border-radius: var(--radius-md);
            padding: 9px 12px;
            font-family: inherit;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            text-align: left;
            transition: background 0.15s ease, color 0.15s ease;
        }

        .nav-btn:hover {
            background: var(--surface);
            color: var(--text);
        }

        .nav-btn.active {
            background: var(--surface-2);
            color: var(--text);
            box-shadow: inset 2px 0 0 var(--accent);
        }

        .nav-btn-main {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            min-width: 0;
        }

        .nav-label {
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .nav-badge {
            font-size: 11px;
            font-weight: 600;
            padding: 2px 7px;
            border-radius: 999px;
            background: var(--surface);
            border: 1px solid var(--border);
            color: var(--text-muted);
            flex-shrink: 0;
        }

        .nav-btn.active .nav-badge {
            background: var(--surface-3);
            color: var(--text);
            border-color: var(--border-hover);
        }

        .sidebar-foot {
            border-top: 1px solid var(--border);
            padding-top: 14px;
            margin-top: 16px;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .side-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            color: var(--text-muted);
            font-size: 12.5px;
            font-weight: 500;
            padding: 7px 10px;
            border-radius: var(--radius-md);
            transition: background 0.15s ease, color 0.15s ease;
        }

        .side-link:hover {
            background: var(--surface);
            color: var(--text);
        }

        /* Main Shell */
        .main {
            flex: 1;
            min-width: 0;
            padding: 28px 34px;
            max-width: 1440px;
        }

        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            margin-bottom: 22px;
            flex-wrap: wrap;
        }

        .topbar h1 {
            margin: 0;
            font-size: 21px;
            font-weight: 700;
            letter-spacing: -0.02em;
        }

        .topbar-sub {
            color: var(--text-muted);
            font-size: 13px;
            margin-top: 2px;
        }

        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(195px, 1fr));
            gap: 12px;
            margin-bottom: 20px;
        }

        .grid-compact {
            margin-bottom: 16px;
        }

        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            padding: 20px;
            margin-bottom: 20px;
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .grid .card {
            margin-bottom: 0;
        }

        .card h2 {
            margin: 0 0 14px;
            font-size: 15.5px;
            font-weight: 700;
            letter-spacing: -0.01em;
        }

        .kpi-tile {
            background: var(--surface-2);
            border-radius: var(--radius-md);
            padding: 14px 16px;
        }

        .sub-panel {
            background: var(--surface-2);
            border-radius: var(--radius-md);
            padding: 16px;
        }

        .sub-panel-mt {
            margin-top: 14px;
        }

        .sub-panel h3 {
            margin: 0 0 12px;
            font-size: 13.5px;
            font-weight: 600;
            color: var(--text);
        }

        .stat-label {
            color: var(--text-muted);
            font-size: 12px;
            font-weight: 500;
            margin-bottom: 6px;
        }

        .stat-val {
            font-size: 25px;
            font-weight: 800;
            letter-spacing: -0.02em;
            line-height: 1.15;
            font-variant-numeric: tabular-nums;
        }

        .stat-sub {
            font-size: 11.5px;
            color: var(--text-muted);
            margin-top: 5px;
        }

        /* Tables */
        .table-wrap {
            width: 100%;
            overflow-x: auto;
            -webkit-overflow-scrolling: touch;
            border: 1px solid var(--border);
            border-radius: var(--radius-md);
            background: var(--surface);
        }

        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }

        th, td {
            text-align: left;
            padding: 10px 12px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }

        th {
            background: var(--surface-2);
            color: var(--text-muted);
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            white-space: nowrap;
        }

        tbody tr:hover {
            background: var(--row-hover);
        }

        tbody tr:last-child td {
            border-bottom: 0;
        }

        .cell-num {
            text-align: right;
            font-variant-numeric: tabular-nums;
            white-space: nowrap;
        }

        .cell-nowrap {
            white-space: nowrap;
        }

        .cell-truncate {
            max-width: 220px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .cell-truncate-wide {
            max-width: 260px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .empty-cell {
            color: var(--text-muted);
            text-align: center;
            padding: 20px 12px;
        }

        /* Forms & Inputs */
        input, select, textarea {
            background: var(--bg);
            color: var(--text);
            border: 1px solid var(--border);
            border-radius: var(--radius-md);
            padding: 9px 11px;
            width: 100%;
            font-family: inherit;
            font-size: 13.5px;
            transition: border-color 0.15s ease;
        }

        input:hover, select:hover, textarea:hover {
            border-color: var(--border-hover);
        }

        input::placeholder, textarea::placeholder {
            color: var(--text-dim);
        }

        .form-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(min(100%, 220px), 1fr));
            gap: 12px;
            margin-bottom: 12px;
        }

        .form-row-start {
            align-items: start;
            margin-bottom: 0;
        }

        .form-field {
            display: flex;
            flex-direction: column;
            gap: 5px;
            margin-bottom: 12px;
        }

        .form-row .form-field {
            margin-bottom: 0;
        }

        .form-field label,
        .field label {
            font-size: 11.5px;
            font-weight: 600;
            color: var(--text-muted);
        }

        .checkbox-field {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 12.5px;
            color: var(--text-muted);
            margin-bottom: 12px;
            cursor: pointer;
        }

        .checkbox-field input[type="checkbox"] {
            width: auto;
            margin: 0;
            accent-color: var(--accent);
        }

        .form-hint-box {
            margin: 4px 0 12px;
            padding: 10px 12px;
            border-radius: var(--radius-md);
            background: var(--surface-2);
            border: 1px solid var(--border);
            font-size: 12px;
            color: var(--text-muted);
        }

        .form-hint-box strong {
            color: var(--text);
        }

        .field-error {
            color: var(--danger-text);
            font-size: 12px;
            font-weight: 500;
            margin-top: 6px;
        }

        /* Buttons */
        button.btn, .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            background: var(--accent);
            color: var(--text);
            border: 0;
            border-radius: var(--radius-md);
            padding: 9px 15px;
            font-family: inherit;
            font-weight: 600;
            font-size: 13px;
            cursor: pointer;
            text-decoration: none;
            transition: background 0.15s ease;
        }

        button.btn:hover, .btn:hover {
            background: var(--accent-hover);
        }

        .btn-sec {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            background: var(--surface-3);
            color: var(--text);
            border: 1px solid var(--border);
            border-radius: var(--radius-md);
            padding: 8px 13px;
            font-family: inherit;
            font-weight: 600;
            font-size: 12.5px;
            cursor: pointer;
            text-decoration: none;
            transition: border-color 0.15s ease, background 0.15s ease;
        }

        .btn-sec:hover {
            background: var(--surface-2);
            border-color: var(--border-hover);
        }

        .btn-sm {
            padding: 5px 10px;
            font-size: 11.5px;
            border-radius: var(--radius-sm);
        }

        .btn-approve {
            background: var(--success-soft);
            color: var(--success-text);
            border-color: var(--success);
        }

        .btn-approve:hover {
            background: var(--success-soft);
            border-color: var(--success-text);
        }

        .btn-reject {
            background: var(--danger-soft);
            color: var(--danger-text);
            border-color: var(--accent);
        }

        .btn-reject:hover {
            background: var(--danger-soft);
            border-color: var(--danger-text);
        }

        .btn-block {
            width: 100%;
        }

        .row-actions {
            display: flex;
            align-items: center;
            gap: 6px;
            flex-wrap: wrap;
        }

        .inline-form {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            flex-wrap: wrap;
            margin: 0;
        }

        .select-compact {
            width: auto;
            max-width: 100%;
            padding: 4px 8px;
            font-size: 11.5px;
            border-radius: var(--radius-sm);
        }

        /* Alerts */
        .status {
            background: var(--success-soft);
            border: 1px solid var(--success);
            color: var(--text);
            padding: 11px 14px;
            border-radius: var(--radius-md);
            margin-bottom: 18px;
            font-size: 13.5px;
        }

        .err-box {
            background: var(--accent-soft);
            border: 1px solid var(--accent);
            color: var(--text);
            padding: 11px 14px;
            border-radius: var(--radius-md);
            margin-bottom: 18px;
            font-size: 13.5px;
        }

        .panel { display: none; }
        .panel.active { display: block; }

        /* Pills */
        .pill {
            display: inline-flex;
            align-items: center;
            font-size: 11px;
            font-weight: 600;
            padding: 3px 8px;
            border-radius: 999px;
            background: var(--surface-2);
            border: 1px solid var(--border);
            color: var(--text-muted);
            white-space: nowrap;
        }

        .pill--success {
            background: var(--success-soft);
            border-color: var(--success);
            color: var(--success-text);
        }

        .pill--danger {
            background: var(--danger-soft);
            border-color: var(--accent);
            color: var(--danger-text);
        }

        .pill--warning {
            background: var(--warning-soft);
            border-color: var(--warning);
            color: var(--warning-text);
        }

        .pill--info {
            background: var(--info-soft);
            border-color: var(--info);
            color: var(--info);
        }

        /* Retention Banner Card */
        .prune-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }

        .prune-row h2 {
            margin-bottom: 4px;
        }

        /* Ads Media Cell */
        .ad-preview-cell {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .ad-thumb {
            width: 64px;
            height: 42px;
            object-fit: contain;
            background: var(--bg);
            border-radius: var(--radius-sm);
            border: 1px solid var(--border);
            flex-shrink: 0;
        }

        /* Feedback Thread */
        .feedback-item {
            background: var(--surface-2);
            border-radius: var(--radius-md);
            padding: 16px;
            margin-bottom: 14px;
            min-width: 0;
            overflow-wrap: anywhere;
            word-break: break-word;
        }

        .feedback-item:last-child {
            margin-bottom: 0;
        }

        .feedback-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 12px;
            min-width: 0;
        }

        .feedback-meta {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 6px;
            min-width: 0;
            max-width: 100%;
        }

        .feedback-initial {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-md);
            padding: 10px 12px;
            margin-bottom: 10px;
            min-width: 0;
            overflow-wrap: anywhere;
            word-break: break-word;
        }

        .feedback-thread {
            display: flex;
            flex-direction: column;
            gap: 8px;
            margin-bottom: 12px;
            min-width: 0;
        }

        .feedback-msg {
            padding: 9px 12px;
            border-radius: var(--radius-md);
            border: 1px solid var(--border);
            min-width: 0;
            overflow-wrap: anywhere;
            word-break: break-word;
        }

        .feedback-msg--admin {
            background: var(--info-soft);
        }

        .feedback-msg--user {
            background: var(--user-msg-bg);
        }

        .feedback-msg-meta {
            font-size: 11px;
            margin-bottom: 2px;
            color: var(--text-muted);
        }

        .feedback-msg--admin .feedback-msg-meta {
            color: var(--info);
        }

        .feedback-reply-form {
            display: flex;
            gap: 8px;
            align-items: center;
            flex-wrap: wrap;
        }

        .feedback-reply-input {
            flex: 1;
            min-width: min(100%, 220px);
        }

        .feedback-reply-select {
            width: auto;
            max-width: 100%;
        }

        /* Filter Bars & Pagination */
        .filter-bar {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            align-items: flex-end;
            padding: 12px 14px;
            background: var(--surface-2);
            border: 1px solid var(--border);
            border-radius: var(--radius-md);
            margin-bottom: 14px;
            min-width: 0;
        }

        .field {
            display: flex;
            flex-direction: column;
            gap: 4px;
            min-width: 0;
            max-width: 100%;
        }

        .field-grow {
            flex: 1 1 200px;
            min-width: min(100%, 180px);
            max-width: 100%;
        }

        .field-auto {
            flex: 0 1 auto;
            min-width: 0;
            max-width: 100%;
        }

        .field-auto select,
        .field-auto input[type="date"] {
            width: auto;
            min-width: 0;
            max-width: 100%;
        }

        .filter-actions {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .pagination-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 14px;
            font-size: 12.5px;
            color: var(--text-muted);
        }

        .pagination-actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        /* Modal */
        .modal-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            background: var(--overlay-bg);
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
            z-index: 90;
            align-items: center;
            justify-content: center;
            padding: 16px;
        }

        .modal-backdrop.is-open {
            display: flex;
        }

        .modal-dialog {
            width: 100%;
            max-width: 580px;
            max-height: calc(100dvh - 32px);
            overflow-y: auto;
            overscroll-behavior: contain;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            padding: 20px;
            position: relative;
        }

        .modal-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            margin-bottom: 14px;
        }

        .modal-head h2 {
            margin: 0;
            font-size: 16px;
        }

        .modal-foot {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            gap: 8px;
            margin-top: 4px;
        }

        /* Quill 2.0.2 Dark Theme */
        .editor-group {
            margin-bottom: 12px;
        }

        .editor-label {
            display: block;
            font-size: 11.5px;
            font-weight: 600;
            color: var(--text-muted);
            margin-bottom: 5px;
        }

        .ql-toolbar.ql-snow {
            background: var(--surface-2);
            border-color: var(--border) !important;
            border-radius: var(--radius-md) var(--radius-md) 0 0;
        }

        .ql-container.ql-snow {
            background: var(--bg);
            color: var(--text);
            border-color: var(--border) !important;
            border-radius: 0 0 var(--radius-md) var(--radius-md);
            font-family: inherit;
            font-size: 13.5px;
        }

        .ql-container.ql-snow:focus-within {
            border-color: var(--border-hover) !important;
            box-shadow: 0 0 0 2px var(--focus-ring);
        }

        .ql-container.ql-snow.is-invalid {
            border-color: var(--accent) !important;
        }

        .ql-editor {
            min-height: 130px;
            line-height: 1.55;
        }

        .ql-editor.ql-blank::before {
            color: var(--text-dim);
            font-style: normal;
        }

        .ql-editor a {
            color: var(--info);
        }

        .ql-editor blockquote {
            border-left: 3px solid var(--border-hover);
            color: var(--text-muted);
            padding-left: 12px;
            margin: 8px 0;
        }

        .ql-editor pre.ql-syntax {
            background: var(--surface-2);
            color: var(--text);
            border: 1px solid var(--border);
            border-radius: var(--radius-sm);
            font-family: 'JetBrains Mono', ui-monospace, SFMono-Regular, monospace;
            font-size: 12.5px;
            padding: 10px 12px;
        }

        .ql-snow .ql-stroke { stroke: var(--text-muted); }
        .ql-snow .ql-fill { fill: var(--text-muted); }
        .ql-snow .ql-picker { color: var(--text-muted); }
        .ql-snow .ql-picker-options {
            background: var(--surface-2);
            border-color: var(--border);
            color: var(--text);
            border-radius: var(--radius-sm);
        }

        .ql-snow button:hover .ql-stroke,
        .ql-snow button:focus .ql-stroke,
        .ql-snow button.ql-active .ql-stroke,
        .ql-snow .ql-picker-label:hover .ql-stroke,
        .ql-snow .ql-picker-label.ql-active .ql-stroke {
            stroke: var(--text);
        }

        .ql-snow button:hover .ql-fill,
        .ql-snow button:focus .ql-fill,
        .ql-snow button.ql-active .ql-fill {
            fill: var(--text);
        }

        .ql-snow button.ql-active {
            background: var(--surface-3);
            border-radius: var(--radius-sm);
        }

        .ql-snow .ql-picker-label:hover,
        .ql-snow .ql-picker-label.ql-active,
        .ql-snow .ql-picker-item:hover,
        .ql-snow .ql-picker-item.ql-selected {
            color: var(--text);
        }

        .ql-snow .ql-tooltip {
            background-color: var(--surface-2);
            border: 1px solid var(--border);
            color: var(--text);
            border-radius: var(--radius-md);
            box-shadow: 0 8px 24px var(--overlay-bg);
            padding: 8px 10px;
            z-index: 30;
        }

        .ql-snow .ql-tooltip input[type="text"] {
            background: var(--bg);
            color: var(--text);
            border: 1px solid var(--border);
            border-radius: var(--radius-sm);
            padding: 5px 8px;
            width: 190px;
            font-size: 12.5px;
        }

        .ql-snow .ql-tooltip a.ql-action,
        .ql-snow .ql-tooltip a.ql-remove,
        .ql-snow .ql-tooltip a.ql-preview {
            color: var(--info);
        }

        .wysiwyg-fallback {
            min-height: 130px;
            resize: vertical;
        }

        @media (max-width: 900px) {
            body {
                flex-direction: column;
            }

            .mobile-bar {
                display: flex;
            }

            .sidebar {
                position: fixed;
                inset: 0 auto 0 0;
                width: 276px;
                max-width: 85vw;
                height: 100dvh;
                z-index: 60;
                transform: translateX(-100%);
                visibility: hidden;
                transition: transform 0.2s ease, visibility 0s linear 0.2s;
            }

            .sidebar:not(.is-open) {
                visibility: hidden;
            }

            .sidebar.is-open {
                transform: translateX(0);
                visibility: visible;
                transition: transform 0.2s ease, visibility 0s linear 0s;
            }

            .sidebar-close-btn {
                display: inline-flex;
            }

            .main {
                padding: 18px 16px;
            }

            .ql-snow .ql-tooltip {
                left: 0 !important;
                right: auto !important;
                max-width: 100%;
                white-space: normal;
            }

            .ql-snow .ql-tooltip input[type="text"] {
                width: 100%;
                margin: 6px 0;
            }
        }
    </style>
</head>
<body>
    <header class="mobile-bar">
        <div class="mobile-brand">
            <span class="brand-dot"></span>
            <div class="mobile-title-wrap">
                <div class="mobile-brand-kicker">MediaCenter Admin</div>
                <div id="mobile-panel-title" class="mobile-panel-title">Ringkasan</div>
            </div>
        </div>
        <button type="button" id="mobile-menu-toggle" class="mobile-menu-btn" aria-expanded="false" aria-controls="admin-sidebar" aria-label="Buka menu navigasi">
            <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <line x1="4" y1="6" x2="20" y2="6"></line>
                <line x1="4" y1="12" x2="20" y2="12"></line>
                <line x1="4" y1="18" x2="20" y2="18"></line>
            </svg>
        </button>
    </header>

    <div id="sidebar-backdrop" class="sidebar-backdrop" aria-hidden="true"></div>

    <aside id="admin-sidebar" class="sidebar">
        <div>
            <div class="brand">
                <div class="brand-left">
                    <span class="brand-dot"></span>
                    <div>
                        <div class="brand-title">MEDIACENTER</div>
                        <div class="brand-sub">{{ $user->name }} ({{ $user->role }})</div>
                    </div>
                </div>
                <button type="button" id="sidebar-close-btn" class="sidebar-close-btn" aria-label="Tutup menu navigasi">
                    <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <line x1="18" y1="6" x2="6" y2="18"></line>
                        <line x1="6" y1="6" x2="18" y2="18"></line>
                    </svg>
                </button>
            </div>

            <nav class="nav-list" aria-label="Menu Admin">
                <div class="nav-group-label">Operasional</div>
                <button type="button" class="nav-btn active" data-panel="overview" aria-current="page">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <rect x="3" y="3" width="7" height="7" rx="1"></rect>
                            <rect x="14" y="3" width="7" height="7" rx="1"></rect>
                            <rect x="3" y="14" width="7" height="7" rx="1"></rect>
                            <rect x="14" y="14" width="7" height="7" rx="1"></rect>
                        </svg>
                        <span class="nav-label">Ringkasan</span>
                    </span>
                </button>
                <button type="button" class="nav-btn" data-panel="analytics">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <line x1="18" y1="20" x2="18" y2="10"></line>
                            <line x1="12" y1="20" x2="12" y2="4"></line>
                            <line x1="6" y1="20" x2="6" y2="14"></line>
                        </svg>
                        <span class="nav-label">Analisa Pengguna</span>
                    </span>
                </button>

                @if ($user->hasAdminRole(['content_admin']))
                <div class="nav-group-label">Konten &amp; Aplikasi</div>
                <button type="button" class="nav-btn" data-panel="m3u">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <rect x="2" y="7" width="20" height="15" rx="2"></rect>
                            <polyline points="17 2 12 7 7 2"></polyline>
                        </svg>
                        <span class="nav-label">Sumber M3U</span>
                    </span>
                    <span class="nav-badge num">{{ $m3uSources->count() }}</span>
                </button>
                <button type="button" class="nav-btn" data-panel="announcements">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path>
                            <path d="M13.73 21a2 2 0 0 1-3.46 0"></path>
                        </svg>
                        <span class="nav-label">Pengumuman</span>
                    </span>
                    <span class="nav-badge num">{{ $announcements->count() }}</span>
                </button>
                <button type="button" class="nav-btn" data-panel="releases">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"></path>
                            <polyline points="3.27 6.96 12 12.01 20.73 6.96"></polyline>
                            <line x1="12" y1="22.08" x2="12" y2="12"></line>
                        </svg>
                        <span class="nav-label">Rilis Aplikasi</span>
                    </span>
                    <span class="nav-badge num">{{ $releases->count() }}</span>
                </button>
                <button type="button" class="nav-btn" data-panel="ads">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <rect x="3" y="3" width="18" height="18" rx="2"></rect>
                            <circle cx="8.5" cy="8.5" r="1.5"></circle>
                            <polyline points="21 15 16 10 5 21"></polyline>
                        </svg>
                        <span class="nav-label">Iklan Native</span>
                    </span>
                    <span class="nav-badge num">{{ $ads->count() }}</span>
                </button>
                @endif

                <div class="nav-group-label">Sistem &amp; Dukungan</div>
                @if ($user->hasAdminRole(['analytics_admin']))
                <button type="button" class="nav-btn" data-panel="feedback">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
                        </svg>
                        <span class="nav-label">Laporan &amp; Feedback</span>
                    </span>
                    <span class="nav-badge num">{{ $feedbacks->where('status', 'open')->count() }}</span>
                </button>
                @endif
                <button type="button" class="nav-btn" data-panel="audit">
                    <span class="nav-btn-main">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
                            <polyline points="9 12 11 14 15 10"></polyline>
                        </svg>
                        <span class="nav-label">{{ $user->role === 'super_admin' ? 'Log Audit & Pengguna' : 'Log Audit' }}</span>
                    </span>
                </button>
            </nav>
        </div>

        <div class="sidebar-foot">
            <a href="{{ route('landing') }}" class="side-link">
                <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path>
                    <polyline points="15 3 21 3 21 9"></polyline>
                    <line x1="10" y1="14" x2="21" y2="3"></line>
                </svg>
                <span>Halaman Utama (Landing)</span>
            </a>
            <form method="POST" action="{{ route('admin.logout') }}">
                @csrf
                <button class="btn-sec btn-block" type="submit">Keluar</button>
            </form>
        </div>
    </aside>

    <main class="main">
        <div class="topbar">
            <div>
                <h1>MediaCenter Admin Console</h1>
                <div class="topbar-sub">Kelola M3U, rilis aplikasi, pengumuman, laporan, dan analitik dalam satu panel.</div>
            </div>
        </div>

        @if (session('status'))
            <div class="status" role="status">{{ session('status') }}</div>
        @endif
        @if ($errors->any())
            <div class="err-box" role="alert">{{ $errors->first() }}</div>
        @endif

        <!-- Panel: Overview -->
        <section id="panel-overview" class="panel active">
            <div class="grid">
                <div class="card"><div class="stat-label">Sumber M3U Aktif</div><div class="stat-val num">{{ $m3uSources->where('is_active', true)->count() }}</div></div>
                <div class="card"><div class="stat-label">Total Event Analitik</div><div class="stat-val num">{{ $analyticsSummary['total_events'] }}</div></div>
                <div class="card"><div class="stat-label">Perangkat Aktif (7 Hari)</div><div class="stat-val num">{{ $analyticsSummary['active_installations_7d'] }}</div></div>
                <div class="card"><div class="stat-label">Pengumuman Aktif</div><div class="stat-val num">{{ $announcements->where('is_active', true)->count() }}</div></div>
                <div class="card"><div class="stat-label">Laporan Terbuka</div><div class="stat-val num">{{ $feedbacks->where('status', 'open')->count() }}</div></div>
            </div>

            <div class="card">
                <h2>Ringkasan Analitik Platform</h2>
                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Platform</th><th class="cell-num">Total Event</th></tr></thead>
                        <tbody>
                        @forelse ($analyticsSummary['by_platform'] as $row)
                            <tr><td>{{ $row->platform }}</td><td class="cell-num">{{ $row->total }}</td></tr>
                        @empty
                            <tr><td colspan="2" class="empty-cell">Belum ada event analitik.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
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
                <div class="card"><div class="stat-label">Pengguna Terdaftar</div><div class="stat-val num">{{ $analyticsSummary['total_users'] }}</div></div>
                <div class="card"><div class="stat-label">Perangkat Tersinkron</div><div class="stat-val num">{{ $analyticsSummary['total_devices'] }}</div></div>
                <div class="card"><div class="stat-label">Aktif (24 Jam)</div><div class="stat-val num">{{ $analyticsSummary['active_installations_24h'] }}</div></div>
                <div class="card"><div class="stat-label">Aktif (7 Hari)</div><div class="stat-val num">{{ $analyticsSummary['active_installations_7d'] }}</div></div>
                <div class="card"><div class="stat-label">Total Durasi Sesi/Putar</div><div class="stat-val num">{{ $fmtDur($totalSec) }}</div></div>
                <div class="card"><div class="stat-label">Rata-rata Durasi</div><div class="stat-val num">{{ $fmtDur($avgSec) }}</div></div>
                <div class="card"><div class="stat-label">Error (7 Hari)</div><div class="stat-val num text-accent">{{ $analyticsSummary['error_events_7d'] }}</div></div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Event Teratas</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Event</th><th class="cell-num">Jumlah</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['top_events'] as $ev)
                                <tr><td class="mono">{{ $ev->event_name }}</td><td class="cell-num">{{ $ev->total }}</td></tr>
                            @empty
                                <tr><td colspan="2" class="empty-cell">Belum ada data event.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="card">
                    <h2>Distribusi Versi Aplikasi</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Versi</th><th class="cell-num">Event</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['by_version'] as $ver)
                                <tr><td class="mono">{{ $ver->app_version }}</td><td class="cell-num">{{ $ver->total }}</td></tr>
                            @empty
                                <tr><td colspan="2" class="empty-cell">Belum ada data versi.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Aktif Harian (7 Hari Terakhir / DAU)</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Tanggal</th><th class="cell-num">Perangkat Aktif</th><th class="cell-num">Total Event</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['daily_active_7d'] ?? [] as $day)
                                <tr>
                                    <td class="mono">{{ $day['date'] }}</td>
                                    <td class="cell-num">{{ $day['active_installations'] }}</td>
                                    <td class="cell-num">{{ $day['total_events'] }}</td>
                                </tr>
                            @empty
                                <tr><td colspan="3" class="empty-cell">Belum ada data aktivitas harian.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="card">
                    <h2>Pencarian Katalog Teratas</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Kata Kunci</th><th class="cell-num">Jumlah</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['top_searches'] ?? [] as $term => $cnt)
                                <tr><td>{{ $term }}</td><td class="cell-num">{{ $cnt }}</td></tr>
                            @empty
                                <tr><td colspan="2" class="empty-cell">Belum ada pencarian tercatat.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Playlist Katalog Teratas</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Playlist</th><th class="cell-num">Dibuka</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['top_playlists'] ?? [] as $pname => $cnt)
                                <tr><td>{{ $pname }}</td><td class="cell-num">{{ $cnt }}</td></tr>
                            @empty
                                <tr><td colspan="2" class="empty-cell">Belum ada data playlist.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="card">
                    <h2>Channel Paling Sering Dibuka</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Channel</th><th class="cell-num">Dibuka</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['top_channels'] ?? [] as $cname => $cnt)
                                <tr><td>{{ $cname }}</td><td class="cell-num">{{ $cnt }}</td></tr>
                            @empty
                                <tr><td colspan="2" class="empty-cell">Belum ada data channel.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div class="form-row">
                <div class="card">
                    <h2>Error Pemutar (Dikelompokkan)</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Kode Error</th><th class="cell-num">Jumlah</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['grouped_player_errors'] ?? [] as $code => $cnt)
                                <tr><td><span class="pill pill--danger mono">{{ $code }}</span></td><td class="cell-num">{{ $cnt }}</td></tr>
                            @empty
                                <tr><td colspan="2" class="empty-cell">Tidak ada error pemutar tercatat.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="card">
                    <h2>Kegagalan Sinkronisasi</h2>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Target</th><th class="cell-num">Jumlah</th></tr></thead>
                            <tbody>
                            @forelse ($analyticsSummary['sync_failures'] ?? [] as $target => $cnt)
                                <tr><td class="mono">{{ $target }}</td><td class="cell-num">{{ $cnt }}</td></tr>
                            @empty
                                <tr><td colspan="2" class="empty-cell">Tidak ada kegagalan sinkronisasi.</td></tr>
                            @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            @if ($user->hasAdminRole(['analytics_admin']))
            <div class="card prune-row">
                <div>
                    <h2>Retensi Event Analitik ({{ $analyticsSummary['retention_days'] ?? 90 }} Hari)</h2>
                    <div class="text-sm text-muted">Pembersihan otomatis berjalan setiap hari pukul 02:30. Anda juga dapat menjalankan pembersihan manual.</div>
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
                        <div class="form-field">
                            <label for="m3u-name">Nama Playlist</label>
                            <input id="m3u-name" name="name" value="{{ old('name', '') }}" placeholder="Nama Playlist (mis. TV Lokal / CCTV Kota)" required>
                        </div>
                        <div class="form-field">
                            <label for="m3u-category">Kategori</label>
                            <select id="m3u-category" name="category">
                                @foreach (['TV & CCTV', 'Radio', 'Musik', 'Favorit', 'Umum'] as $m3uCat)
                                    <option value="{{ $m3uCat }}" @selected(old('category', 'TV & CCTV') === $m3uCat)>{{ $m3uCat }}</option>
                                @endforeach
                            </select>
                        </div>
                        <div class="form-field">
                            <label for="m3u-source-type">Tipe Sumber</label>
                            <select name="source_type" id="m3u-source-type">
                                <option value="url" @selected(old('source_type', 'url') === 'url')>Link URL (.m3u / .m3u8)</option>
                                <option value="file" @selected(old('source_type', 'url') === 'file')>Upload File (.m3u / .m3u8)</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-field">
                            <label for="m3u-region">Wilayah</label>
                            <input id="m3u-region" name="region" value="{{ old('region', '') }}" placeholder="Wilayah (mis. Jawa Tengah)">
                        </div>
                        <div class="form-field">
                            <label for="m3u-city">Kota</label>
                            <input id="m3u-city" name="city" value="{{ old('city', '') }}" placeholder="Kota (mis. Semarang)">
                        </div>
                        <div class="form-field">
                            <label for="m3u-language">Bahasa</label>
                            <input id="m3u-language" name="language" value="{{ old('language', '') }}" placeholder="Bahasa (mis. Indonesia)">
                        </div>
                        <div class="form-field">
                            <label for="m3u-status-select">Status Publikasi</label>
                            <select id="m3u-status-select" name="status">
                                <option value="published" @selected(old('status', 'published') === 'published')>Publish Langsung</option>
                                <option value="draft" @selected(old('status', 'published') === 'draft')>Simpan sebagai Draft</option>
                                <option value="scheduled" @selected(old('status', 'published') === 'scheduled')>Jadwalkan Publikasi</option>
                            </select>
                        </div>
                    </div>
                    <div id="m3u-scheduled-wrap" class="form-field is-hidden">
                        <label for="m3u-scheduled-at">Jadwal Publish</label>
                        <input id="m3u-scheduled-at" type="datetime-local" name="scheduled_at" value="{{ old('scheduled_at', '') }}">
                    </div>
                    <div id="m3u-url-wrap" class="form-field">
                        <label for="m3u-source-url">URL Playlist (.m3u / .m3u8)</label>
                        <input id="m3u-source-url" name="source_url" value="{{ old('source_url', '') }}" placeholder="https://example.com/playlist.m3u8">
                    </div>
                    <div id="m3u-file-wrap" class="form-field is-hidden">
                        <label for="m3u-source-file">Upload File Playlist (.m3u / .m3u8 / .txt)</label>
                        <input id="m3u-source-file" type="file" name="m3u_file" accept=".m3u,.m3u8,.txt">
                    </div>
                    <button class="btn" type="submit">Simpan Sumber M3U</button>
                </form>
            </div>

            <div class="card">
                <h2>Daftar Katalog M3U Backend ({{ $m3uSources->count() }})</h2>
                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Nama &amp; Wilayah</th><th>Status CMS</th><th>Stream</th><th>Sumber</th><th>Versi / Aksi</th></tr></thead>
                        <tbody>
                        @forelse ($m3uSources as $src)
                            <tr>
                                <td>
                                    <strong>{{ $src->name }}</strong>
                                    <div class="text-xs text-muted">
                                        {{ $src->category }}
                                        @if ($src->city || $src->region) &bull; {{ $src->city ?? $src->region }} @endif
                                        @if ($src->language) &bull; {{ $src->language }} @endif
                                    </div>
                                </td>
                                <td>
                                    @php
                                        $cmsStatus = $src->status ?? 'published';
                                        $cmsPill = $cmsStatus === 'published' ? 'pill--success' : ($cmsStatus === 'scheduled' ? 'pill--warning' : '');
                                    @endphp
                                    <span class="pill {{ $cmsPill }}">{{ strtoupper($cmsStatus) }}</span>
                                    <div class="text-xs text-muted mt-1">{{ $src->is_active ? 'Aktif' : 'Nonaktif' }}</div>
                                </td>
                                <td>
                                    <form method="POST" action="{{ route('admin.m3u-sources.stream-status', $src) }}" class="inline-form">
                                        @csrf
                                        <select name="stream_status" class="select-compact" aria-label="Status stream {{ $src->name }}">
                                            @foreach (['online', 'degraded', 'offline'] as $st)
                                                <option value="{{ $st }}" @selected(($src->stream_status ?? 'online') === $st)>{{ $st }}</option>
                                            @endforeach
                                        </select>
                                        <button class="btn-sec btn-sm" type="submit">Set</button>
                                    </form>
                                </td>
                                <td class="cell-truncate mono">
                                    {{ $src->source_type === 'url' ? $src->source_url : basename((string) $src->file_path) }}
                                </td>
                                <td>
                                    <div class="row-actions">
                                        @if (($src->status ?? 'published') !== 'published')
                                            <form class="inline-form" method="POST" action="{{ route('admin.m3u-sources.publish', $src) }}">@csrf<button class="btn-sec btn-sm" type="submit">Publish</button></form>
                                        @endif
                                        <form class="inline-form" method="POST" action="{{ route('admin.m3u-sources.toggle', $src) }}">@csrf<button class="btn-sec btn-sm" type="submit">Toggle</button></form>
                                        @if ($src->versions->count() > 1)
                                            @php $prevVer = $src->versions->skip(1)->first(); @endphp
                                            @if ($prevVer)
                                                <form class="inline-form" method="POST" action="{{ route('admin.m3u-sources.rollback', [$src, $prevVer]) }}">@csrf<button class="btn-sec btn-sm" type="submit">Rollback v{{ $prevVer->version_number }}</button></form>
                                            @endif
                                        @endif
                                        <form class="inline-form" method="POST" action="{{ route('admin.m3u-sources.delete', $src) }}" data-confirm="Yakin hapus sumber M3U {{ $src->name }}?">@csrf @method('DELETE')<button class="btn btn-sm" type="submit">Hapus</button></form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="5" class="empty-cell">Belum ada sumber M3U di backend.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </section>

        <!-- Panel: Pengumuman -->
        <section id="panel-announcements" class="panel">
            <div class="card">
                <h2>Pengumuman &amp; Konten Jarak Jauh</h2>
                <form id="announcement-form" method="POST" action="{{ route('admin.announcements.store') }}">
                    @csrf
                    <div class="form-row">
                        <div class="form-field">
                            <label for="ann-title">Judul Pengumuman</label>
                            <input id="ann-title" name="title" value="{{ old('title', '') }}" placeholder="Judul pengumuman" required>
                        </div>
                        <div class="form-field">
                            <label for="ann-type">Tipe</label>
                            <select id="ann-type" name="type">
                                @foreach (['info', 'maintenance', 'feature', 'warning'] as $annType)
                                    <option value="{{ $annType }}" @selected(old('type', 'info') === $annType)>{{ $annType }}</option>
                                @endforeach
                            </select>
                        </div>
                    </div>
                    <div class="editor-group">
                        <span class="editor-label">Isi Pengumuman</span>
                        <input type="hidden" name="body" id="announcement-body-input" value="{{ old('body', '') }}">
                        <div id="announcement-editor" class="wysiwyg-editor"></div>
                        <textarea id="announcement-body-fallback" class="wysiwyg-fallback is-hidden" rows="5" placeholder="Tulis isi pengumuman..." disabled>{{ old('body', '') }}</textarea>
                        <div id="announcement-body-error" class="field-error is-hidden" role="alert">Isi pengumuman wajib diisi.</div>
                    </div>
                    <button class="btn" type="submit">Tambah Pengumuman</button>
                </form>
            </div>
            <div class="card">
                <h2>Daftar Pengumuman</h2>
                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Judul</th><th>Tipe</th><th>Status</th><th>Aksi</th></tr></thead>
                        <tbody>
                        @forelse ($announcements as $a)
                            <tr>
                                <td><strong>{{ $a->title }}</strong></td>
                                <td>
                                    @php
                                        $annPill = $a->type === 'warning' ? 'pill--warning' : ($a->type === 'maintenance' ? 'pill--danger' : ($a->type === 'feature' ? 'pill--success' : 'pill--info'));
                                    @endphp
                                    <span class="pill {{ $annPill }}">{{ $a->type }}</span>
                                </td>
                                <td>
                                    @if ($a->is_active)
                                        <span class="pill pill--success">Aktif</span>
                                    @else
                                        <span class="pill pill--danger">Nonaktif</span>
                                    @endif
                                </td>
                                <td>
                                    <div class="row-actions">
                                        <form class="inline-form" method="POST" action="{{ route('admin.announcements.toggle', $a) }}">@csrf<button class="btn-sec btn-sm" type="submit">Toggle</button></form>
                                        <form class="inline-form" method="POST" action="{{ route('admin.announcements.delete', $a) }}" data-confirm="Yakin hapus pengumuman ini?">@csrf @method('DELETE')<button class="btn btn-sm" type="submit">Hapus</button></form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="4" class="empty-cell">Belum ada pengumuman.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </section>

        <!-- Panel: Rilis Aplikasi -->
        <section id="panel-releases" class="panel">
            <div class="card">
                <h2>Metadata Rilis Aplikasi</h2>
                <form id="release-form" method="POST" action="{{ route('admin.releases.store') }}">
                    @csrf
                    <div class="form-row">
                        <div class="form-field">
                            <label for="rel-version">Versi</label>
                            <input id="rel-version" name="version" value="{{ old('version', '') }}" placeholder="Versi (mis. 1.12.2)" required>
                        </div>
                        <div class="form-field">
                            <label for="rel-build">Build Number</label>
                            <input id="rel-build" name="build_number" type="number" value="{{ old('build_number', '') }}" placeholder="Build number" required>
                        </div>
                        <div class="form-field">
                            <label for="rel-platform">Platform</label>
                            <select id="rel-platform" name="platform">
                                @foreach (['android', 'android_tv', 'windows'] as $relPlat)
                                    <option value="{{ $relPlat }}" @selected(old('platform', 'android') === $relPlat)>{{ $relPlat }}</option>
                                @endforeach
                            </select>
                        </div>
                        <div class="form-field">
                            <label for="rel-abi">ABI</label>
                            <input id="rel-abi" name="abi" value="{{ old('abi', 'arm64-v8a') }}" required>
                        </div>
                    </div>
                    <div class="form-field">
                        <label for="rel-download-url">URL Unduhan</label>
                        <input id="rel-download-url" name="download_url" value="{{ old('download_url', '') }}" placeholder="https://..." required>
                    </div>
                    <div class="editor-group">
                        <span class="editor-label">Catatan Rilis</span>
                        <input type="hidden" name="release_notes" id="release-notes-input" value="{{ old('release_notes', '') }}">
                        <div id="release-notes-editor" class="wysiwyg-editor"></div>
                        <textarea id="release-notes-fallback" class="wysiwyg-fallback is-hidden" rows="4" placeholder="Tulis catatan rilis / changelog..." disabled>{{ old('release_notes', '') }}</textarea>
                    </div>
                    <button class="btn" type="submit">Simpan Rilis</button>
                </form>
            </div>
            <div class="card">
                <h2>Daftar Rilis ({{ $releases->count() }})</h2>
                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Versi</th><th class="cell-num">Build</th><th>Platform</th><th>ABI</th><th>Status</th><th>URL</th><th>Aksi</th></tr></thead>
                        <tbody>
                        @forelse ($releases as $rel)
                            <tr>
                                <td>
                                    <strong class="mono">{{ $rel->version }}</strong>
                                    @if ($rel->min_supported_version)
                                        <div class="text-xs text-muted">Min: {{ $rel->min_supported_version }}{{ $rel->enforce_min_version ? ' (Wajib)' : '' }}</div>
                                    @endif
                                </td>
                                <td class="cell-num mono">{{ $rel->build_number }}</td>
                                <td>{{ $rel->platform }}</td>
                                <td class="mono">{{ $rel->abi }}</td>
                                <td>
                                    @if ($rel->is_active)
                                        <span class="pill pill--success">Aktif</span>
                                    @else
                                        <span class="pill pill--danger">Nonaktif</span>
                                    @endif
                                </td>
                                <td class="cell-truncate mono">{{ $rel->download_url }}</td>
                                <td class="cell-nowrap">
                                    <div class="row-actions">
                                        <button
                                            type="button"
                                            class="btn-sec btn-sm btn-edit-release"
                                            data-action="{{ route('admin.releases.update', $rel) }}"
                                            data-version="{{ $rel->version }}"
                                            data-build="{{ $rel->build_number }}"
                                            data-platform="{{ $rel->platform }}"
                                            data-abi="{{ $rel->abi }}"
                                            data-url="{{ $rel->download_url }}"
                                            data-min-version="{{ $rel->min_supported_version ?? '' }}"
                                            data-enforce="{{ $rel->enforce_min_version ? '1' : '0' }}"
                                            data-checksum="{{ $rel->checksum_sha256 ?? '' }}"
                                            data-notes="{{ trim(preg_replace("/\n{3,}/", "\n\n", html_entity_decode(strip_tags(preg_replace('/<\/(p|li|h[1-6]|blockquote|div)>|<br\s*\/?>/i', "\n", $rel->release_notes ?? '')), ENT_QUOTES | ENT_HTML5, 'UTF-8'))) }}"
                                        >Edit</button>
                                        <form class="inline-form" method="POST" action="{{ route('admin.releases.toggle', $rel) }}">
                                            @csrf
                                            <button class="btn-sec btn-sm" type="submit">{{ $rel->is_active ? 'Nonaktifkan' : 'Aktifkan' }}</button>
                                        </form>
                                        <form class="inline-form" method="POST" action="{{ route('admin.releases.delete', $rel) }}" data-confirm="Yakin hapus rilis {{ $rel->version }} ({{ $rel->platform }})?">
                                            @csrf @method('DELETE')
                                            <button class="btn btn-sm" type="submit">Hapus</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="7" class="empty-cell">Belum ada metadata rilis.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>

            <div id="release-edit-modal" class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="release-edit-title" aria-hidden="true">
                <div class="modal-dialog">
                    <div class="modal-head">
                        <h2 id="release-edit-title">Edit Metadata Rilis</h2>
                        <button type="button" id="release-edit-close" class="btn-sec btn-sm">Tutup</button>
                    </div>
                    <form id="release-edit-form" method="POST">
                        @csrf
                        @method('PUT')
                        <div class="form-row">
                            <div class="form-field">
                                <label for="edit-rel-version">Versi</label>
                                <input name="version" id="edit-rel-version" placeholder="Versi" required>
                            </div>
                            <div class="form-field">
                                <label for="edit-rel-build">Build Number</label>
                                <input name="build_number" id="edit-rel-build" type="number" placeholder="Build" required>
                            </div>
                            <div class="form-field">
                                <label for="edit-rel-platform">Platform</label>
                                <select name="platform" id="edit-rel-platform">
                                    <option value="android">android</option>
                                    <option value="android_tv">android_tv</option>
                                    <option value="windows">windows</option>
                                </select>
                            </div>
                            <div class="form-field">
                                <label for="edit-rel-abi">ABI</label>
                                <input name="abi" id="edit-rel-abi" placeholder="ABI" required>
                            </div>
                        </div>
                        <div class="form-field">
                            <label for="edit-rel-url">URL Unduhan</label>
                            <input name="download_url" id="edit-rel-url" placeholder="https://..." required>
                        </div>
                        <div class="form-row">
                            <div class="form-field">
                                <label for="edit-rel-min-version">Versi Minimum (Opsional)</label>
                                <input name="min_supported_version" id="edit-rel-min-version" placeholder="Versi minimum (opsional)">
                            </div>
                            <div class="form-field">
                                <label for="edit-rel-checksum">SHA-256 (Opsional)</label>
                                <input name="checksum_sha256" id="edit-rel-checksum" placeholder="SHA-256 (opsional)">
                            </div>
                        </div>
                        <label class="checkbox-field" for="edit-rel-enforce">
                            <input type="checkbox" name="enforce_min_version" id="edit-rel-enforce" value="1">
                            <span>Wajibkan update jika di bawah versi minimum (Force Update)</span>
                        </label>
                        <div class="form-field">
                            <label for="edit-rel-notes">Catatan Rilis</label>
                            <textarea name="release_notes" id="edit-rel-notes" rows="4" placeholder="Catatan rilis"></textarea>
                        </div>
                        <div class="modal-foot">
                            <button type="button" id="release-edit-cancel" class="btn-sec">Batal</button>
                            <button class="btn" type="submit">Simpan Perubahan</button>
                        </div>
                    </form>
                </div>
            </div>
        </section>

        <!-- Panel: Iklan Native -->
        <section id="panel-ads" class="panel">
            <div class="card">
                <h2>Analitik Performa Iklan</h2>
                <div class="grid grid-compact">
                    <div class="kpi-tile">
                        <div class="stat-label">Kampanye Aktif</div>
                        <div class="stat-val num">{{ $adAnalytics['active_campaigns'] }} / {{ $adAnalytics['total_campaigns'] }}</div>
                    </div>
                    <div class="kpi-tile">
                        <div class="stat-label">Total Tayangan</div>
                        <div class="stat-val num">{{ number_format($adAnalytics['total_impressions']) }}</div>
                        <div class="stat-sub num">24j: {{ number_format($adAnalytics['impressions_24h']) }}</div>
                    </div>
                    <div class="kpi-tile">
                        <div class="stat-label">Total Klik</div>
                        <div class="stat-val num">{{ number_format($adAnalytics['total_clicks']) }}</div>
                        <div class="stat-sub num">24j: {{ number_format($adAnalytics['clicks_24h']) }}</div>
                    </div>
                    <div class="kpi-tile">
                        <div class="stat-label">CTR Keseluruhan</div>
                        <div class="stat-val num">{{ $adAnalytics['overall_ctr'] }}%</div>
                        <div class="stat-sub num">Reach 7h: {{ number_format($adAnalytics['unique_reach_7d']) }} device</div>
                    </div>
                </div>

                <div class="form-row form-row-start">
                    <div class="sub-panel">
                        <h3>Performa per Lokasi (Placement)</h3>
                        <div class="table-wrap">
                            <table>
                                <thead><tr><th>Lokasi</th><th class="cell-num">Iklan</th><th class="cell-num">Tayang</th><th class="cell-num">Klik</th><th class="cell-num">CTR</th></tr></thead>
                                <tbody>
                                @foreach ($adAnalytics['by_placement'] as $pl => $row)
                                    <tr>
                                        <td>{{ $pl }}</td>
                                        <td class="cell-num">{{ $row['campaigns'] }}</td>
                                        <td class="cell-num">{{ number_format($row['impressions']) }}</td>
                                        <td class="cell-num">{{ number_format($row['clicks']) }}</td>
                                        <td class="cell-num"><strong>{{ $row['ctr'] }}%</strong></td>
                                    </tr>
                                @endforeach
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <div class="sub-panel">
                        <h3>Performa per Platform (7 Hari)</h3>
                        <div class="table-wrap">
                            <table>
                                <thead><tr><th>Platform</th><th class="cell-num">Tayang</th><th class="cell-num">Klik</th><th class="cell-num">CTR</th></tr></thead>
                                <tbody>
                                @forelse ($adAnalytics['by_platform'] as $plat => $row)
                                    <tr>
                                        <td>{{ strtoupper($plat) }}</td>
                                        <td class="cell-num">{{ number_format($row['impressions']) }}</td>
                                        <td class="cell-num">{{ number_format($row['clicks']) }}</td>
                                        <td class="cell-num"><strong>{{ $row['ctr'] }}%</strong></td>
                                    </tr>
                                @empty
                                    <tr><td colspan="4" class="empty-cell">Belum ada event iklan 7 hari terakhir.</td></tr>
                                @endforelse
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <div class="sub-panel sub-panel-mt">
                    <h3>Tren Tayangan &amp; Klik 7 Hari Terakhir</h3>
                    <div class="table-wrap">
                        <table>
                            <thead><tr><th>Tanggal</th><th class="cell-num">Tayangan</th><th class="cell-num">Klik</th><th class="cell-num">CTR (%)</th></tr></thead>
                            <tbody>
                            @foreach ($adAnalytics['daily_7d'] as $day)
                                <tr>
                                    <td class="mono">{{ $day['date'] }}</td>
                                    <td class="cell-num">{{ number_format($day['impressions']) }}</td>
                                    <td class="cell-num">{{ number_format($day['clicks']) }}</td>
                                    <td class="cell-num">{{ $day['ctr'] }}%</td>
                                </tr>
                            @endforeach
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div class="card">
                <h2>Tambah Iklan Native (Upload File atau URL Image / Video)</h2>
                <form method="POST" action="{{ route('admin.ads.store') }}" enctype="multipart/form-data">
                    @csrf
                    <div class="form-row">
                        <div class="form-field">
                            <label for="ad-title">Judul Iklan</label>
                            <input id="ad-title" name="title" value="{{ old('title', '') }}" placeholder="Judul Iklan" required>
                        </div>
                        <div class="form-field">
                            <label for="ad-media-type">Tipe Media</label>
                            <select id="ad-media-type" name="media_type">
                                <option value="image" @selected(old('media_type', 'image') === 'image')>Image (Banner / Poster)</option>
                                <option value="video" @selected(old('media_type', 'image') === 'video')>Video (MP4 / WebM / MOV)</option>
                            </select>
                        </div>
                        <div class="form-field">
                            <label for="ad-placement-select">Lokasi Penempatan</label>
                            <select name="placement" id="ad-placement-select">
                                @foreach (\App\Models\AdCampaign::PLACEMENTS as $plKey => $plLabel)
                                    @php $spec = \App\Models\AdCampaign::PLACEMENT_IMAGE_SPECS[$plKey] ?? '1200 × 675 px (16:9)'; @endphp
                                    <option value="{{ $plKey }}" data-spec="{{ $spec }}" @selected(old('placement') === $plKey)>{{ $plLabel }} — {{ $spec }}</option>
                                @endforeach
                            </select>
                        </div>
                    </div>
                    <div id="ad-placement-spec-hint" class="form-hint-box">
                        Ukuran gambar ideal: <strong id="ad-placement-spec-value">1200 × 675 px (Rasio 16:9, max 25MB)</strong> &bull; Format disarankan: JPG / PNG / WebP (tanpa teks terlalu mepet ke tepi).
                    </div>
                    <div class="form-field">
                        <label for="ad-media-file">
                            Upload File Iklan (Gambar: JPG/PNG/WebP/GIF atau Video: MP4/WebM/MOV, maks 25MB)
                        </label>
                        <input id="ad-media-file" type="file" name="media_file" accept="image/jpeg,image/png,image/webp,image/gif,video/mp4,video/webm,video/quicktime">
                    </div>
                    <div class="form-row">
                        <div class="form-field">
                            <label for="ad-media-url">URL Media Eksternal (Opsional)</label>
                            <input id="ad-media-url" name="media_url" value="{{ old('media_url', '') }}" placeholder="Atau URL Media Eksternal jika tidak upload file (https://...)">
                        </div>
                        <div class="form-field">
                            <label for="ad-target-url">URL Tujuan Klik (Opsional)</label>
                            <input id="ad-target-url" name="target_url" value="{{ old('target_url', '') }}" placeholder="URL Tujuan saat diklik (opsional, https://...)">
                        </div>
                    </div>
                    <div class="form-field">
                        <label for="ad-description">Deskripsi Singkat</label>
                        <textarea id="ad-description" name="description" rows="2" placeholder="Deskripsi singkat iklan">{{ old('description', '') }}</textarea>
                    </div>
                    <button class="btn" type="submit">Simpan Iklan</button>
                </form>
            </div>

            <div class="card">
                <h2>Daftar Iklan &amp; Statistik Detail ({{ $ads->count() }})</h2>
                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Preview &amp; Judul</th><th>Media</th><th>Lokasi</th><th class="cell-num">Tayang / Klik / CTR</th><th class="cell-num">Reach 7h / 24j</th><th>Status</th><th>Aksi</th></tr></thead>
                        <tbody>
                        @forelse ($ads as $ad)
                            @php
                                $adCtr = $ad->impressions_count > 0 ? round(($ad->clicks_count / $ad->impressions_count) * 100, 2) : 0;
                                $st = $adAnalytics['per_ad'][$ad->id] ?? ['reach_7d' => 0, 'impressions_24h' => 0, 'clicks_24h' => 0];
                            @endphp
                            <tr>
                                <td>
                                    <div class="ad-preview-cell">
                                        @if ($ad->media_type === 'image')
                                            <img class="ad-thumb" src="{{ $ad->media_url }}" alt="{{ $ad->title }}">
                                        @else
                                            <span class="pill pill--info">VIDEO</span>
                                        @endif
                                        <div>
                                            <strong>{{ $ad->title }}</strong>
                                            <div class="text-xs text-muted cell-truncate">
                                                <a href="{{ $ad->media_url }}" target="_blank" rel="noopener noreferrer">{{ $ad->media_url }}</a>
                                            </div>
                                        </div>
                                    </div>
                                </td>
                                <td>{{ strtoupper($ad->media_type) }}</td>
                                <td>{{ $ad->placement }}</td>
                                <td class="cell-num">
                                    <strong>{{ number_format($ad->impressions_count) }}</strong> / <strong>{{ number_format($ad->clicks_count) }}</strong>
                                    <div class="text-xs text-success">CTR: {{ $adCtr }}%</div>
                                </td>
                                <td class="cell-num text-sm">
                                    Reach: {{ $st['reach_7d'] }}<br>
                                    24j: {{ $st['impressions_24h'] }}t / {{ $st['clicks_24h'] }}k
                                </td>
                                <td>
                                    @php $approvalStatus = $ad->approval_status ?? 'approved'; @endphp
                                    <span class="pill {{ $ad->is_active && $approvalStatus === 'approved' ? 'pill--success' : ($approvalStatus === 'pending' ? 'pill--warning' : 'pill--danger') }}">
                                        {{ $ad->is_active ? 'Aktif' : 'Nonaktif' }} ({{ $approvalStatus }})
                                    </span>
                                </td>
                                <td>
                                    <div class="row-actions">
                                        @if (($ad->approval_status ?? 'approved') === 'pending')
                                            <form class="inline-form" method="POST" action="{{ route('admin.ads.approve', $ad) }}">@csrf<button class="btn-sec btn-sm btn-approve" type="submit">Approve</button></form>
                                            <form class="inline-form" method="POST" action="{{ route('admin.ads.reject', $ad) }}">@csrf<button class="btn-sec btn-sm btn-reject" type="submit">Reject</button></form>
                                        @else
                                            <form class="inline-form" method="POST" action="{{ route('admin.ads.toggle', $ad) }}">@csrf<button class="btn-sec btn-sm" type="submit">Toggle</button></form>
                                        @endif
                                        <form class="inline-form" method="POST" action="{{ route('admin.ads.delete', $ad) }}" data-confirm="Yakin hapus iklan {{ $ad->title }}?">@csrf @method('DELETE')<button class="btn btn-sm" type="submit">Hapus</button></form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="7" class="empty-cell">Belum ada iklan.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </section>
        @endif

        @if ($user->hasAdminRole(['analytics_admin']))
        <!-- Panel: Feedback -->
        <section id="panel-feedback" class="panel">
            <div class="card">
                <h2>Laporan Masalah, Permintaan Fitur &amp; Komunikasi 2 Arah</h2>
                @forelse ($feedbacks as $f)
                    @php
                        $fbStatusPill = $f->status === 'resolved' ? 'pill--success' : ($f->status === 'in_review' ? 'pill--info' : ($f->status === 'closed' ? '' : 'pill--warning'));
                    @endphp
                    <div class="feedback-item">
                        <div class="feedback-head">
                            <div class="feedback-meta">
                                <strong class="mono">#{{ $f->id }}</strong>
                                <span class="pill pill--info">{{ $f->category }}</span>
                                <span class="pill {{ $fbStatusPill }}">{{ $f->status }}</span>
                                <span class="text-sm text-muted">
                                    Pengirim: {{ $f->user?->name ?? 'Guest' }}
                                    @if($f->user?->email) ({{ $f->user->email }}) @endif
                                    &bull; {{ $f->platform }} {{ $f->app_version }}
                                    &bull; {{ $f->created_at?->format('d M Y H:i') }}
                                </span>
                            </div>
                            <form method="POST" action="{{ route('admin.feedback.status', $f) }}" class="inline-form">
                                @csrf
                                <select name="status" class="select-compact" aria-label="Status laporan {{ $f->id }}">
                                    @foreach (['open','in_review','resolved','closed'] as $st)
                                        <option value="{{ $st }}" @selected($f->status === $st)>{{ $st }}</option>
                                    @endforeach
                                </select>
                                <button class="btn-sec btn-sm" type="submit">Ubah Status</button>
                            </form>
                        </div>

                        <div class="feedback-initial">
                            <div class="text-xs text-muted">Pesan Awal:</div>
                            <div>{{ $f->message }}</div>
                        </div>

                        @if ($f->messages->isNotEmpty())
                            <div class="feedback-thread">
                                @foreach ($f->messages as $msg)
                                    <div class="feedback-msg {{ $msg->sender_type === 'admin' ? 'feedback-msg--admin' : 'feedback-msg--user' }}">
                                        <div class="feedback-msg-meta">
                                            <strong>{{ $msg->sender_type === 'admin' ? 'Admin' : ($msg->sender_name ?? 'Pengguna') }}</strong>
                                            &bull; {{ $msg->created_at?->format('d M Y H:i') }}
                                        </div>
                                        <div>{{ $msg->body }}</div>
                                    </div>
                                @endforeach
                            </div>
                        @endif

                        <form method="POST" action="{{ route('admin.feedback.reply', $f) }}" class="feedback-reply-form">
                            @csrf
                            <input type="text" name="body" class="feedback-reply-input" placeholder="Tulis balasan ke pengguna..." required minlength="2" maxlength="2000">
                            <select name="status" class="feedback-reply-select" aria-label="Ubah status setelah balas">
                                <option value="">Pertahankan status</option>
                                <option value="in_review">in_review</option>
                                <option value="resolved">resolved</option>
                                <option value="closed">closed</option>
                            </select>
                            <button class="btn" type="submit">Kirim Balasan</button>
                        </form>
                    </div>
                @empty
                    <p class="text-muted">Belum ada laporan atau permintaan fitur.</p>
                @endforelse
            </div>
        </section>
        @endif

        <!-- Panel: Audit & Users -->
        <section id="panel-audit" class="panel">
            @if ($user->role === 'super_admin')
            <div class="card">
                <h2>Manajemen Pengguna, Toko &amp; Produk ({{ $users->total() }})</h2>
                <form method="GET" action="{{ route('admin.dashboard') }}" class="filter-bar">
                    <input type="hidden" name="tab" value="audit">
                    <div class="field field-grow">
                        <label for="filter-user-q">Kata Kunci</label>
                        <input id="filter-user-q" name="user_q" value="{{ $userQ }}" placeholder="Cari nama, email, ID, atau nama/slug toko...">
                    </div>
                    <div class="field field-auto">
                        <label for="filter-user-status">Status</label>
                        <select id="filter-user-status" name="user_status">
                            <option value="all" @selected($userStatus === 'all')>Semua Status</option>
                            <option value="active" @selected($userStatus === 'active')>Aktif</option>
                            <option value="suspended" @selected($userStatus === 'suspended')>Suspend</option>
                        </select>
                    </div>
                    <div class="field field-auto">
                        <label for="filter-user-role">Role</label>
                        <select id="filter-user-role" name="user_role">
                            <option value="all" @selected($userRole === 'all')>Semua Role</option>
                            <option value="user" @selected($userRole === 'user')>User</option>
                            <option value="super_admin" @selected($userRole === 'super_admin')>Super Admin</option>
                            <option value="content_admin" @selected($userRole === 'content_admin')>Content Admin</option>
                            <option value="analytics_admin" @selected($userRole === 'analytics_admin')>Analytics Admin</option>
                        </select>
                    </div>
                    <div class="filter-actions">
                        <button class="btn" type="submit">Cari</button>
                        <a class="btn-sec" href="{{ route('admin.dashboard', ['tab' => 'audit']) }}">Reset</a>
                    </div>
                </form>
                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Pengguna</th><th>Toko &amp; Domain</th><th>Produk Dijual</th><th>Status</th><th>Aksi Suspend / Hapus</th></tr></thead>
                        <tbody>
                        @forelse ($users as $u)
                            <tr>
                                <td>
                                    <strong>#{{ $u->id }} {{ $u->name }}</strong>
                                    <div class="text-xs text-muted">{{ $u->email }} &bull; {{ $u->role }}</div>
                                </td>
                                <td>
                                    @if ($u->store)
                                        <strong>{{ $u->store->name }}</strong> ({{ $u->store->store_type }})
                                        <div class="text-xs text-muted mono">/{{ $u->store->slug }}</div>
                                    @else
                                        <span class="text-muted">Tidak punya toko</span>
                                    @endif
                                </td>
                                <td>
                                    @if ($u->store && $u->store->products->isNotEmpty())
                                        <span class="pill num">{{ $u->store->products->count() }} produk</span>
                                        <div class="text-xs text-muted mt-1">
                                            {{ $u->store->products->take(4)->pluck('name')->join(', ') }}
                                        </div>
                                    @else
                                        <span class="text-muted">-</span>
                                    @endif
                                </td>
                                <td>
                                    @if ($u->isSuspended())
                                        <span class="pill pill--danger">
                                            {{ !$u->is_active ? 'Suspend Permanen' : 'Suspend s/d ' . $u->suspended_until?->format('d/m H:i') }}
                                        </span>
                                    @else
                                        <span class="pill pill--success">Aktif</span>
                                    @endif
                                </td>
                                <td>
                                    @if ($u->id !== $user->id)
                                        <div class="row-actions">
                                            <form method="POST" action="{{ route('admin.users.suspend', $u) }}" data-confirm="Yakin terapkan perubahan status suspend untuk {{ $u->email }}?" class="inline-form">
                                                @csrf
                                                <select name="mode" class="select-compact" aria-label="Mode suspend {{ $u->email }}">
                                                    <option value="temporary">Suspend 7 Hari</option>
                                                    <option value="permanent">Suspend Permanen</option>
                                                    <option value="unsuspend">Aktifkan</option>
                                                </select>
                                                <input type="hidden" name="days" value="7">
                                                <button class="btn-sec btn-sm" type="submit">Terapkan</button>
                                            </form>
                                            <form method="POST" action="{{ route('admin.users.delete', $u) }}" data-confirm="PERINGATAN: Yakin hapus permanen user {{ $u->email }} beserta data tokonya?" class="inline-form">
                                                @csrf @method('DELETE')
                                                <button class="btn btn-sm" type="submit">Hapus User</button>
                                            </form>
                                        </div>
                                    @endif
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="5" class="empty-cell">Tidak ada pengguna yang cocok dengan filter.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
                @if ($users->lastPage() > 1)
                <div class="pagination-bar">
                    <span class="num">Halaman {{ $users->currentPage() }} dari {{ $users->lastPage() }} (Total {{ $users->total() }} pengguna)</span>
                    <div class="pagination-actions">
                        @if ($users->previousPageUrl())
                            <a class="btn-sec btn-sm" href="{{ $users->appends(['tab' => 'audit'])->previousPageUrl() }}">&larr; Sebelumnya</a>
                        @endif
                        @if ($users->nextPageUrl())
                            <a class="btn-sec btn-sm" href="{{ $users->appends(['tab' => 'audit'])->nextPageUrl() }}">Berikutnya &rarr;</a>
                        @endif
                    </div>
                </div>
                @endif
            </div>
            @endif

            <div class="card">
                <h2>Log Audit Admin ({{ $auditLogs->total() }})</h2>
                <form method="GET" action="{{ route('admin.dashboard') }}" class="filter-bar">
                    <input type="hidden" name="tab" value="audit">
                    <div class="field field-grow">
                        <label for="filter-log-q">Kata Kunci</label>
                        <input id="filter-log-q" name="log_q" value="{{ $logQ }}" placeholder="Cari admin, aksi, atau target...">
                    </div>
                    <div class="field field-auto">
                        <label for="filter-log-action">Aksi</label>
                        <select id="filter-log-action" name="log_action">
                            <option value="">Semua Aksi</option>
                            @foreach ($auditActions as $act)
                                <option value="{{ $act }}" @selected($logAction === $act)>{{ $act }}</option>
                            @endforeach
                        </select>
                    </div>
                    <div class="field field-auto">
                        <label for="filter-log-from">Dari Tanggal</label>
                        <input id="filter-log-from" type="date" name="log_date_from" value="{{ $logDateFrom }}" title="Dari tanggal">
                    </div>
                    <div class="field field-auto">
                        <label for="filter-log-to">Sampai Tanggal</label>
                        <input id="filter-log-to" type="date" name="log_date_to" value="{{ $logDateTo }}" title="Sampai tanggal">
                    </div>
                    <div class="filter-actions">
                        <button class="btn" type="submit">Filter</button>
                        <a class="btn-sec" href="{{ route('admin.dashboard', ['tab' => 'audit']) }}">Reset</a>
                    </div>
                </form>
                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Waktu</th><th>Admin</th><th>Aksi</th><th>Target</th><th>Detail</th></tr></thead>
                        <tbody>
                        @forelse ($auditLogs as $log)
                            <tr>
                                <td class="cell-nowrap mono">{{ $log->created_at }}</td>
                                <td>{{ $log->adminUser?->email ?? '-' }}</td>
                                <td><span class="pill mono">{{ $log->action }}</span></td>
                                <td class="mono">{{ $log->target_type }}#{{ $log->target_id }}</td>
                                <td class="text-xs text-muted cell-truncate-wide mono">
                                    {{ !empty($log->details) ? json_encode($log->details, JSON_UNESCAPED_SLASHES) : '-' }}
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="5" class="empty-cell">Belum ada log audit yang cocok.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
                @if ($auditLogs->lastPage() > 1)
                <div class="pagination-bar">
                    <span class="num">Halaman {{ $auditLogs->currentPage() }} dari {{ $auditLogs->lastPage() }} (Total {{ $auditLogs->total() }} log)</span>
                    <div class="pagination-actions">
                        @if ($auditLogs->previousPageUrl())
                            <a class="btn-sec btn-sm" href="{{ $auditLogs->appends(['tab' => 'audit'])->previousPageUrl() }}">&larr; Sebelumnya</a>
                        @endif
                        @if ($auditLogs->nextPageUrl())
                            <a class="btn-sec btn-sm" href="{{ $auditLogs->appends(['tab' => 'audit'])->nextPageUrl() }}">Berikutnya &rarr;</a>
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
            const sidebar = document.getElementById('admin-sidebar');
            const backdrop = document.getElementById('sidebar-backdrop');
            const menuToggle = document.getElementById('mobile-menu-toggle');
            const sidebarCloseBtn = document.getElementById('sidebar-close-btn');
            const mobileTitle = document.getElementById('mobile-panel-title');

            const mobileMq = window.matchMedia ? window.matchMedia('(max-width: 900px)') : null;

            function isMobileViewport() {
                return mobileMq ? mobileMq.matches : window.innerWidth <= 900;
            }

            function setDrawerOpen(open, options) {
                if (!sidebar || !backdrop || !menuToggle) return;
                const mobile = isMobileViewport();
                const shouldOpen = Boolean(open) && mobile;
                sidebar.classList.toggle('is-open', shouldOpen);
                backdrop.classList.toggle('is-open', shouldOpen);
                document.body.classList.toggle('drawer-open', shouldOpen);
                menuToggle.setAttribute('aria-expanded', shouldOpen ? 'true' : 'false');

                if (mobile) {
                    if (shouldOpen) {
                        sidebar.removeAttribute('inert');
                        sidebar.removeAttribute('aria-hidden');
                        if (options && options.moveFocus) {
                            const target = sidebarCloseBtn || sidebar.querySelector('.nav-btn');
                            if (target) target.focus();
                        }
                    } else {
                        sidebar.setAttribute('inert', '');
                        sidebar.setAttribute('aria-hidden', 'true');
                        if (options && options.restoreFocus && menuToggle.isConnected) {
                            menuToggle.focus();
                        }
                    }
                } else {
                    sidebar.removeAttribute('inert');
                    sidebar.removeAttribute('aria-hidden');
                }
            }

            function syncDrawerWithViewport() {
                if (!sidebar) return;
                if (!isMobileViewport()) {
                    setDrawerOpen(false);
                } else if (!sidebar.classList.contains('is-open')) {
                    sidebar.setAttribute('inert', '');
                    sidebar.setAttribute('aria-hidden', 'true');
                    if (menuToggle) menuToggle.setAttribute('aria-expanded', 'false');
                }
            }

            if (mobileMq) {
                if (typeof mobileMq.addEventListener === 'function') {
                    mobileMq.addEventListener('change', syncDrawerWithViewport);
                } else if (typeof mobileMq.addListener === 'function') {
                    mobileMq.addListener(syncDrawerWithViewport);
                }
            }
            window.addEventListener('resize', syncDrawerWithViewport);
            syncDrawerWithViewport();

            if (menuToggle) {
                menuToggle.addEventListener('click', () => {
                    const isOpen = sidebar && sidebar.classList.contains('is-open');
                    setDrawerOpen(!isOpen, isOpen ? { restoreFocus: true } : { moveFocus: true });
                });
            }
            if (backdrop) {
                backdrop.addEventListener('click', () => setDrawerOpen(false, { restoreFocus: true }));
            }
            if (sidebarCloseBtn) {
                sidebarCloseBtn.addEventListener('click', () => setDrawerOpen(false, { restoreFocus: true }));
            }

            function activate(key, syncUrl) {
                let activeLabel = '';
                buttons.forEach((b) => {
                    const isMatch = b.dataset.panel === key;
                    b.classList.toggle('active', isMatch);
                    if (isMatch) {
                        b.setAttribute('aria-current', 'page');
                        const lbl = b.querySelector('.nav-label');
                        if (lbl) activeLabel = lbl.textContent.trim();
                    } else {
                        b.removeAttribute('aria-current');
                    }
                });
                panels.forEach((p) => p.classList.toggle('active', p.id === 'panel-' + key));
                if (mobileTitle && activeLabel) {
                    mobileTitle.textContent = activeLabel;
                }
                try { sessionStorage.setItem('mc_admin_tab', key); } catch (_) {}
                if (syncUrl && window.history && typeof window.history.replaceState === 'function') {
                    try {
                        const url = new URL(window.location.href);
                        url.searchParams.set('tab', key);
                        window.history.replaceState(null, '', url.toString());
                    } catch (_) {}
                }
            }

            buttons.forEach((b) => {
                b.addEventListener('click', () => {
                    activate(b.dataset.panel, true);
                    setDrawerOpen(false);
                });
            });

            try {
                const urlTab = new URLSearchParams(window.location.search).get('tab');
                const saved = urlTab || sessionStorage.getItem('mc_admin_tab');
                if (saved && document.getElementById('panel-' + saved)) {
                    activate(saved, true);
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
            const relCancel = document.getElementById('release-edit-cancel');
            let lastTriggerBtn = null;

            function getFocusable(container) {
                return Array.from(
                    container.querySelectorAll('a[href], button:not([disabled]), input:not([disabled]):not([type="hidden"]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])')
                ).filter((el) => el.offsetParent !== null);
            }

            function closeReleaseModal() {
                if (!relModal) return;
                relModal.classList.remove('is-open');
                relModal.setAttribute('aria-hidden', 'true');
                document.body.classList.remove('modal-open');
                if (lastTriggerBtn && lastTriggerBtn.isConnected) {
                    lastTriggerBtn.focus();
                }
                lastTriggerBtn = null;
            }

            if (relModal && relForm) {
                document.querySelectorAll('.btn-edit-release').forEach((btn) => {
                    btn.addEventListener('click', () => {
                        lastTriggerBtn = btn;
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
                        relModal.classList.add('is-open');
                        relModal.setAttribute('aria-hidden', 'false');
                        document.body.classList.add('modal-open');
                        const verInput = document.getElementById('edit-rel-version');
                        if (verInput) verInput.focus();
                    });
                });

                if (relClose) relClose.addEventListener('click', closeReleaseModal);
                if (relCancel) relCancel.addEventListener('click', closeReleaseModal);
                relModal.addEventListener('click', (e) => {
                    if (e.target === relModal) closeReleaseModal();
                });
            }

            document.addEventListener('keydown', (e) => {
                if (e.key === 'Escape') {
                    if (relModal && relModal.classList.contains('is-open')) {
                        closeReleaseModal();
                        return;
                    }
                    if (sidebar && sidebar.classList.contains('is-open')) {
                        setDrawerOpen(false, { restoreFocus: true });
                    }
                } else if (e.key === 'Tab' && relModal && relModal.classList.contains('is-open')) {
                    const focusables = getFocusable(relModal);
                    if (focusables.length === 0) return;
                    const first = focusables[0];
                    const last = focusables[focusables.length - 1];
                    if (!relModal.contains(document.activeElement) || document.activeElement === relModal) {
                        e.preventDefault();
                        (e.shiftKey ? last : first).focus();
                    } else if (e.shiftKey && document.activeElement === first) {
                        e.preventDefault();
                        last.focus();
                    } else if (!e.shiftKey && document.activeElement === last) {
                        e.preventDefault();
                        first.focus();
                    }
                }
            });

            const srcSel = document.getElementById('m3u-source-type');
            const urlWrap = document.getElementById('m3u-url-wrap');
            const fileWrap = document.getElementById('m3u-file-wrap');
            const urlInput = document.getElementById('m3u-source-url');
            const fileInput = document.getElementById('m3u-source-file');
            if (srcSel && urlWrap && fileWrap && urlInput && fileInput) {
                const toggleInputs = () => {
                    const isFile = srcSel.value === 'file';
                    urlWrap.classList.toggle('is-hidden', isFile);
                    fileWrap.classList.toggle('is-hidden', !isFile);
                    urlInput.disabled = isFile;
                    urlInput.required = !isFile;
                    fileInput.disabled = !isFile;
                    fileInput.required = isFile;
                };
                srcSel.addEventListener('change', toggleInputs);
                toggleInputs();
            }

            const statusSel = document.getElementById('m3u-status-select');
            const schedWrap = document.getElementById('m3u-scheduled-wrap');
            const schedInput = document.getElementById('m3u-scheduled-at');
            if (statusSel && schedWrap && schedInput) {
                const toggleSchedule = () => {
                    const isSched = statusSel.value === 'scheduled';
                    schedWrap.classList.toggle('is-hidden', !isSched);
                    schedInput.disabled = !isSched;
                    schedInput.required = isSched;
                };
                statusSel.addEventListener('change', toggleSchedule);
                toggleSchedule();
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
    <script src="https://cdn.jsdelivr.net/npm/quill@2.0.2/dist/quill.min.js" crossorigin="anonymous"></script>
    <script>
        (function () {
            const annEl = document.getElementById('announcement-editor');
            const annInput = document.getElementById('announcement-body-input');
            const annFallback = document.getElementById('announcement-body-fallback');
            const annError = document.getElementById('announcement-body-error');
            const annForm = document.getElementById('announcement-form');

            const relEl = document.getElementById('release-notes-editor');
            const relInput = document.getElementById('release-notes-input');
            const relFallback = document.getElementById('release-notes-fallback');
            const relForm = document.getElementById('release-form');

            function showAnnError(show) {
                if (annError) annError.classList.toggle('is-hidden', !show);
                if (annEl) {
                    const container = annEl.classList.contains('ql-container') ? annEl : annEl.querySelector('.ql-container');
                    if (container) container.classList.toggle('is-invalid', show);
                }
            }

            if (typeof Quill === 'undefined') {
                if (annEl && annInput && annFallback && annForm) {
                    annEl.classList.add('is-hidden');
                    annInput.disabled = true;
                    annFallback.classList.remove('is-hidden');
                    annFallback.disabled = false;
                    annFallback.name = 'body';
                    annForm.addEventListener('submit', function (e) {
                        if (!annFallback.value.trim()) {
                            e.preventDefault();
                            showAnnError(true);
                            annFallback.focus();
                        } else {
                            showAnnError(false);
                        }
                    });
                    annFallback.addEventListener('input', function () {
                        if (annFallback.value.trim()) showAnnError(false);
                    });
                }
                if (relEl && relInput && relFallback) {
                    relEl.classList.add('is-hidden');
                    relInput.disabled = true;
                    relFallback.classList.remove('is-hidden');
                    relFallback.disabled = false;
                    relFallback.name = 'release_notes';
                }
                return;
            }

            const toolbar = [
                [{ header: [1, 2, 3, false] }],
                ['bold', 'italic', 'underline', 'strike'],
                [{ list: 'ordered' }, { list: 'bullet' }],
                ['blockquote', 'code-block', 'link'],
                ['clean']
            ];

            if (annEl && annInput && annForm) {
                const annQuill = new Quill(annEl, {
                    theme: 'snow',
                    placeholder: 'Tulis isi pengumuman (mendukung heading, tebal, miring, list, tautan)...',
                    modules: { toolbar }
                });
                if (annInput.value && annInput.value.trim() !== '') {
                    annQuill.clipboard.dangerouslyPasteHTML(annInput.value);
                }
                annQuill.on('text-change', function () {
                    if (annQuill.getText().trim()) showAnnError(false);
                });
                annForm.addEventListener('submit', function (e) {
                    const html = annQuill.root.innerHTML.trim();
                    const plain = annQuill.getText().trim();
                    if (!plain) {
                        e.preventDefault();
                        showAnnError(true);
                        annQuill.focus();
                        return;
                    }
                    showAnnError(false);
                    annInput.value = html;
                });
            }

            if (relEl && relInput && relForm) {
                const relQuill = new Quill(relEl, {
                    theme: 'snow',
                    placeholder: 'Tulis catatan rilis / changelog...',
                    modules: { toolbar }
                });
                if (relInput.value && relInput.value.trim() !== '') {
                    relQuill.clipboard.dangerouslyPasteHTML(relInput.value);
                }
                relForm.addEventListener('submit', function () {
                    const plain = relQuill.getText().trim();
                    relInput.value = plain ? relQuill.root.innerHTML.trim() : '';
                });
            }
        })();
    </script>
</body>
</html>
