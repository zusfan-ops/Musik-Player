<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ $store->name }} &mdash; MediaCenter Store</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg: #000000;
            --surface: #0e0e0e;
            --surface-2: #161616;
            --border: #242424;
            --border-hover: #3a3a3a;
            --text: #ffffff;
            --text-muted: #9a9a9e;
            --text-dim: #636366;
            --accent: #e50914;
            --accent-hover: #c80812;
            --success: #1db954;
            --success-text: #4ade80;
            --warning: #f59e0b;
            --warning-text: #fbbf24;
            --info: #38bdf8;
            --danger-text: #f87171;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        html {
            scroll-behavior: smooth;
            background: var(--bg);
            color: var(--text);
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Helvetica Neue', Arial, sans-serif;
            background: var(--bg);
            color: var(--text);
            font-size: 14px;
            line-height: 1.55;
            -webkit-font-smoothing: antialiased;
            padding-bottom: calc(108px + env(safe-area-inset-bottom, 0px));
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

        .icon-sm {
            width: 14px;
            height: 14px;
        }

        .icon-lg {
            width: 20px;
            height: 20px;
        }

        /* Top Editorial Bar */
        .topbar {
            position: sticky;
            top: 0;
            z-index: 40;
            background: rgba(0, 0, 0, 0.9);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
            border-bottom: 1px solid var(--border);
        }

        .topbar-inner {
            max-width: 920px;
            margin: 0 auto;
            padding: 0 16px;
            height: 54px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }

        .brand {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            color: var(--text);
            text-decoration: none;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            min-width: 0;
        }

        .brand-mark {
            width: 9px;
            height: 9px;
            background: var(--accent);
            display: inline-block;
            flex-shrink: 0;
        }

        .topbar-actions {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .topbar-link {
            color: var(--text-muted);
            text-decoration: none;
            font-size: 12.5px;
            font-weight: 600;
            min-height: 40px;
            display: inline-flex;
            align-items: center;
            padding: 6px 10px;
            border-radius: 6px;
            transition: color 0.15s ease, background 0.15s ease;
        }

        .topbar-link:hover {
            color: var(--text);
            background: var(--surface-2);
        }

        #top,
        #menu-section,
        #checkout-card,
        #reviews-section {
            scroll-margin-top: 72px;
        }

        /* Layout Container */
        .wrap {
            max-width: 920px;
            margin: 0 auto;
            padding: 20px 16px 0;
        }

        /* Surface Cards */
        .section-card,
        .hero {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 22px;
            margin-bottom: 20px;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .eyebrow {
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.07em;
            text-transform: uppercase;
            color: var(--text-dim);
            margin-bottom: 6px;
        }

        h1 {
            font-size: clamp(1.625rem, 3.6vw, 2.25rem);
            font-weight: 800;
            letter-spacing: -0.03em;
            line-height: 1.12;
            color: var(--text);
            margin: 12px 0 8px;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        h2 {
            font-size: 1.125rem;
            font-weight: 700;
            letter-spacing: -0.015em;
            line-height: 1.3;
            color: var(--text);
            margin: 0;
        }

        .section-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 14px;
        }

        .section-title-row {
            display: inline-flex;
            align-items: center;
            gap: 9px;
        }

        .section-title-row .icon {
            color: var(--text-muted);
        }

        .meta {
            color: var(--text-muted);
            font-size: 13.5px;
            line-height: 1.55;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        /* Badges */
        .badge-row {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            align-items: center;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            padding: 4px 10px;
            border-radius: 999px;
            background: var(--surface-2);
            color: var(--text-muted);
            border: 1px solid var(--border);
        }

        .badge-type {
            color: var(--text);
        }

        .badge-open {
            background: rgba(29, 185, 84, 0.14);
            color: var(--success-text);
            border-color: rgba(29, 185, 84, 0.35);
        }

        .badge-closed {
            background: rgba(229, 9, 20, 0.14);
            color: var(--danger-text);
            border-color: rgba(229, 9, 20, 0.35);
        }

        .badge-rating {
            background: rgba(245, 158, 11, 0.12);
            color: var(--warning-text);
            border-color: rgba(245, 158, 11, 0.32);
            text-transform: none;
            letter-spacing: 0;
        }

        /* Android App Banner (solid surface, zero gradients) */
        .android-banner {
            background: var(--surface);
            border: 1px solid var(--border);
            border-left: 3px solid var(--success);
            border-radius: 12px;
            padding: 18px 20px;
            margin-bottom: 20px;
            display: flex;
            flex-wrap: wrap;
            gap: 16px;
            align-items: center;
            justify-content: space-between;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .android-banner-copy {
            flex: 1 1 240px;
            min-width: 0;
        }

        .android-banner-kicker {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            color: var(--success-text);
            margin-bottom: 4px;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .android-banner-title {
            font-size: 15px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 4px;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .android-banner-desc {
            font-size: 12.5px;
            color: var(--text-muted);
            line-height: 1.5;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .android-banner-actions {
            display: flex;
            flex-direction: column;
            gap: 6px;
            min-width: 200px;
        }

        .btn-apk {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            min-height: 42px;
            background: var(--success);
            color: #041309;
            font-weight: 700;
            font-size: 13.5px;
            padding: 10px 16px;
            border-radius: 8px;
            text-decoration: none;
            text-align: center;
            transition: opacity 0.15s ease;
        }

        .btn-apk:hover {
            opacity: 0.9;
        }

        .link-subtle {
            color: var(--info);
            text-decoration: none;
            font-size: 12.5px;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .link-subtle:hover {
            text-decoration: underline;
        }

        .android-release-link {
            justify-content: center;
            font-size: 12px;
        }

        /* Hero Meta List */
        .hero-desc {
            margin-bottom: 14px;
            max-width: 660px;
        }

        .hero-meta-list {
            display: flex;
            flex-direction: column;
            gap: 7px;
            padding-top: 14px;
            border-top: 1px solid var(--border);
        }

        .hero-meta-item {
            display: flex;
            align-items: flex-start;
            gap: 8px;
            font-size: 13px;
            color: var(--text-muted);
            min-width: 0;
        }

        .hero-meta-item > span {
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .hero-meta-item .icon {
            margin-top: 2px;
            color: var(--text-dim);
        }

        .now-playing {
            margin-top: 16px;
            padding: 11px 14px;
            border-radius: 8px;
            background: var(--surface-2);
            border-left: 3px solid var(--info);
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 13px;
            color: var(--text);
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .now-playing > div {
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .now-playing .icon {
            color: var(--info);
        }

        /* Alerts */
        .alert {
            display: flex;
            align-items: flex-start;
            gap: 10px;
            padding: 13px 16px;
            border-radius: 10px;
            margin-bottom: 18px;
            font-size: 13.5px;
            line-height: 1.45;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .alert > span {
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .alert-ok {
            background: rgba(29, 185, 84, 0.12);
            border: 1px solid rgba(29, 185, 84, 0.45);
            color: var(--success-text);
            font-weight: 600;
        }

        .alert-err {
            background: rgba(229, 9, 20, 0.12);
            border: 1px solid rgba(229, 9, 20, 0.45);
            color: var(--danger-text);
            font-weight: 500;
        }

        /* Vouchers */
        .voucher-wrap {
            margin-bottom: 16px;
            padding: 14px 16px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 10px;
        }

        .voucher-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            flex-wrap: wrap;
            margin-bottom: 10px;
        }

        .voucher-label {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            font-size: 12.5px;
            font-weight: 600;
            color: var(--text-muted);
        }

        .voucher-label .icon {
            color: var(--warning-text);
        }

        .voucher-feedback {
            font-size: 12px;
            color: var(--success-text);
            font-weight: 600;
            min-height: 18px;
        }

        .voucher-list {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }

        .voucher-pill {
            width: auto;
            max-width: 100%;
            min-height: 40px;
            display: inline-flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 6px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 600;
            padding: 8px 13px;
            border-radius: 999px;
            background: rgba(245, 158, 11, 0.1);
            color: var(--warning-text);
            border: 1px solid rgba(245, 158, 11, 0.32);
            cursor: pointer;
            overflow-wrap: anywhere;
            text-align: left;
            transition: background 0.15s ease, border-color 0.15s ease, color 0.15s ease;
        }

        .voucher-pill:hover {
            background: rgba(245, 158, 11, 0.2);
            border-color: var(--warning);
        }

        .voucher-pill.active {
            background: var(--warning);
            color: #000000;
            border-color: var(--warning);
        }

        /* Category Filter Pills */
        .cat-tabs {
            display: flex;
            align-items: center;
            gap: 8px;
            overflow-x: auto;
            padding-bottom: 4px;
            margin-bottom: 16px;
            scrollbar-width: none;
            -ms-overflow-style: none;
        }

        .cat-tabs::-webkit-scrollbar {
            display: none;
        }

        .cat-tab {
            width: auto;
            min-height: 40px;
            flex-shrink: 0;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            background: var(--surface);
            color: var(--text-muted);
            border: 1px solid var(--border);
            border-radius: 999px;
            padding: 8px 14px;
            font-family: inherit;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.15s ease, color 0.15s ease, border-color 0.15s ease;
        }

        .cat-tab:hover {
            color: var(--text);
            border-color: var(--border-hover);
        }

        .cat-tab.active {
            background: var(--text);
            color: #000000;
            border-color: var(--text);
        }

        .cat-count {
            font-size: 11px;
            opacity: 0.72;
        }

        /* Menu Product Grid & Cards */
        .prod-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
            margin-bottom: 22px;
        }

        .prod-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 15px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            gap: 14px;
            overflow-wrap: anywhere;
            min-width: 0;
            transition: border-color 0.15s ease, background 0.15s ease;
        }

        .prod-card[hidden] {
            display: none;
        }

        .prod-card:hover {
            border-color: var(--border-hover);
        }

        .prod-card.has-qty {
            background: var(--surface-2);
            border-color: var(--border-hover);
        }

        .prod-top {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            min-width: 0;
        }

        .prod-thumb {
            width: 64px;
            height: 64px;
            border-radius: 8px;
            overflow: hidden;
            background: var(--surface-2);
            flex-shrink: 0;
        }

        .prod-thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .prod-info {
            flex: 1;
            min-width: 0;
        }

        .prod-cat {
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: var(--text-dim);
            margin-bottom: 3px;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .prod-name {
            font-size: 15px;
            font-weight: 700;
            color: var(--text);
            line-height: 1.3;
            margin-bottom: 4px;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .prod-desc {
            font-size: 12.5px;
            color: var(--text-muted);
            line-height: 1.45;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .prod-foot {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding-top: 10px;
            border-top: 1px solid var(--border);
        }

        .prod-price-wrap {
            min-width: 0;
        }

        .prod-price {
            font-size: 15px;
            font-weight: 700;
            color: var(--success-text);
            display: block;
            line-height: 1.25;
        }

        .prod-unit {
            font-size: 11.5px;
            color: var(--text-dim);
        }

        /* Touch-Friendly Quantity Stepper */
        .qty-stepper {
            display: inline-flex;
            align-items: center;
            background: var(--bg);
            border: 1px solid var(--border-hover);
            border-radius: 8px;
            overflow: hidden;
            flex-shrink: 0;
        }

        .qty-btn {
            width: 40px;
            height: 40px;
            padding: 0;
            border: 0;
            border-radius: 0;
            background: transparent;
            color: var(--text);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: background 0.15s ease;
        }

        .qty-btn:hover {
            background: var(--surface-2);
        }

        .qty-btn:active {
            background: var(--border);
        }

        .qty-input {
            width: 42px;
            height: 40px;
            margin: 0;
            padding: 0 4px;
            border: 0;
            border-left: 1px solid var(--border);
            border-right: 1px solid var(--border);
            border-radius: 0;
            background: transparent;
            color: var(--text);
            text-align: center;
            font-family: inherit;
            font-size: 13.5px;
            font-weight: 700;
            -moz-appearance: textfield;
        }

        .qty-input::-webkit-outer-spin-button,
        .qty-input::-webkit-inner-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }

        .empty-state {
            grid-column: 1 / -1;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            text-align: center;
            color: var(--text-muted);
        }

        /* Checkout Summary Panel */
        .checkout-summary {
            background: var(--surface-2);
            border-radius: 8px;
            padding: 14px 16px;
            margin-bottom: 18px;
        }

        .checkout-summary-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            font-size: 12.5px;
            font-weight: 600;
            color: var(--text-muted);
        }

        .checkout-summary-items {
            margin-top: 10px;
            padding-top: 10px;
            border-top: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .checkout-summary-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            font-size: 13px;
            color: var(--text);
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .checkout-summary-row > span {
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .checkout-summary-empty {
            font-size: 13px;
            color: var(--text-dim);
            margin-top: 6px;
        }

        /* Forms & Inputs */
        .field-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }

        .field-grid.field-grid-single {
            grid-template-columns: 1fr;
        }

        .field {
            margin-bottom: 12px;
        }

        .field-label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            margin-bottom: 6px;
        }

        input,
        select,
        textarea {
            width: 100%;
            background: var(--bg);
            color: var(--text);
            border: 1px solid var(--border);
            border-radius: 8px;
            padding: 10px 12px;
            font-family: inherit;
            font-size: 14px;
            transition: border-color 0.15s ease;
        }

        input:focus,
        select:focus,
        textarea:focus {
            outline: none;
            border-color: var(--text-muted);
        }

        input::placeholder,
        textarea::placeholder {
            color: var(--text-dim);
        }

        /* Buttons */
        .btn-primary {
            width: 100%;
            min-height: 44px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            background: var(--accent);
            color: #ffffff;
            border: 0;
            border-radius: 8px;
            padding: 13px 18px;
            font-family: inherit;
            font-size: 14.5px;
            font-weight: 700;
            cursor: pointer;
            text-decoration: none;
            transition: background 0.15s ease;
        }

        .btn-primary:hover {
            background: var(--accent-hover);
        }

        .btn-secondary {
            width: 100%;
            min-height: 42px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            background: var(--surface-2);
            color: var(--text);
            border: 1px solid var(--border-hover);
            border-radius: 8px;
            padding: 11px 16px;
            font-family: inherit;
            font-size: 13.5px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            transition: background 0.15s ease, border-color 0.15s ease;
        }

        .btn-secondary:hover {
            background: var(--border);
            border-color: var(--text-muted);
        }

        /* QRIS & QR Code */
        .qris-panel {
            margin: 6px 0 16px;
            padding: 16px;
            border-radius: 10px;
            background: var(--surface-2);
            text-align: center;
        }

        .qris-title {
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 10px;
            color: var(--text);
        }

        .qris-img {
            max-width: 210px;
            width: 100%;
            border-radius: 8px;
            background: #ffffff;
            padding: 8px;
            display: inline-block;
        }

        .two-col {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 20px;
        }

        .two-col.two-col-single {
            grid-template-columns: 1fr;
        }

        .two-col .section-card {
            margin-bottom: 0;
        }

        .section-sub {
            margin-bottom: 14px;
        }

        .section-title-center {
            justify-content: center;
        }

        .qr-desc {
            margin-top: 8px;
        }

        .qr-card {
            text-align: center;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: space-between;
        }

        .qr-box {
            background: #ffffff;
            padding: 10px;
            border-radius: 10px;
            display: inline-block;
            margin: 8px 0 14px;
        }

        .qr-box img {
            display: block;
        }

        /* Reviews */
        .review-form {
            padding-bottom: 18px;
            margin-bottom: 18px;
            border-bottom: 1px solid var(--border);
        }

        .review-list {
            display: flex;
            flex-direction: column;
        }

        .review-item {
            padding: 14px 0;
            border-top: 1px solid var(--border);
        }

        .review-item:first-child {
            border-top: 0;
            padding-top: 0;
        }

        .review-item:last-child {
            padding-bottom: 0;
        }

        .review-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
        }

        .review-author {
            font-size: 14px;
            font-weight: 700;
            color: var(--text);
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .review-stars {
            display: inline-flex;
            align-items: center;
            gap: 3px;
            color: var(--warning-text);
        }

        .star-empty {
            color: var(--border-hover);
        }

        .review-score {
            font-size: 12px;
            color: var(--text-muted);
            margin-left: 4px;
        }

        .verified-badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            font-size: 11.5px;
            font-weight: 600;
            color: var(--success-text);
            margin-top: 4px;
        }

        .review-comment {
            margin-top: 6px;
            font-size: 13.5px;
            color: var(--text-muted);
            line-height: 1.5;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        /* Sticky Bottom Cart / Order Bar */
        .sticky-cart-bar {
            position: fixed;
            left: 0;
            right: 0;
            bottom: 0;
            z-index: 50;
            background: rgba(14, 14, 14, 0.94);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
            border-top: 1px solid var(--border);
            padding: 12px 16px max(12px, env(safe-area-inset-bottom, 12px));
        }

        .sticky-cart-inner {
            max-width: 920px;
            margin: 0 auto;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }

        .sticky-cart-info {
            display: flex;
            align-items: center;
            gap: 11px;
            min-width: 0;
        }

        .sticky-cart-icon {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            background: var(--surface-2);
            border: 1px solid var(--border);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            color: var(--text-muted);
            flex-shrink: 0;
        }

        .sticky-cart-bar.has-items .sticky-cart-icon {
            color: var(--success-text);
            border-color: rgba(29, 185, 84, 0.4);
        }

        .sticky-cart-meta {
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .cart-count {
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            display: block;
            line-height: 1.25;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .cart-total {
            font-size: 15.5px;
            font-weight: 800;
            color: var(--text);
            display: block;
            line-height: 1.25;
            overflow-wrap: anywhere;
            min-width: 0;
        }

        .cart-checkout-btn {
            width: auto;
            min-height: 42px;
            flex-shrink: 0;
            padding: 11px 18px;
            white-space: nowrap;
            font-size: 13.5px;
        }

        @media (max-width: 680px) {
            .prod-grid,
            .two-col,
            .field-grid {
                grid-template-columns: 1fr;
            }

            .section-card {
                padding: 18px 16px;
            }

            .android-banner-actions {
                width: 100%;
            }

            .topbar-link-hide-sm {
                display: none;
            }
        }
    </style>
</head>
<body>
<header class="topbar">
    <div class="topbar-inner">
        <a href="#top" class="brand">
            <span class="brand-mark"></span>
            <span>MediaCenter Store</span>
        </a>
        <div class="topbar-actions">
            @if ($store->products->isNotEmpty())
                <a href="#menu-section" class="topbar-link">Menu</a>
                <a href="#checkout-card" class="topbar-link topbar-link-hide-sm">Checkout</a>
            @endif
            <a href="#reviews-section" class="topbar-link">Ulasan</a>
        </div>
    </div>
</header>

<main id="top" class="wrap">
    @if (!empty($isAndroid) && !empty($androidRelease))
        <div id="android-app-banner" class="android-banner">
            <div class="android-banner-copy">
                <div class="android-banner-kicker">
                    <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <rect x="7" y="2" width="10" height="20" rx="2" ry="2"></rect>
                        <line x1="12" y1="18" x2="12.01" y2="18"></line>
                    </svg>
                    <span>Aplikasi Android MediaCenter {{ $androidRelease['version'] }}</span>
                </div>
                <div class="android-banner-title">Install Aplikasi Android untuk Pengalaman Lebih Lengkap</div>
                <div class="android-banner-desc">
                    Pesan menu lebih cepat, ikuti lirik karaoke lagu yang sedang diputar toko, dan akses pemutar musik langsung dari HP Android Anda.
                </div>
            </div>
            <div class="android-banner-actions">
                <a href="{{ $androidRelease['download_url'] }}" target="_blank" rel="noopener noreferrer" class="btn-apk">
                    <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                        <polyline points="7 10 12 15 17 10"></polyline>
                        <line x1="12" y1="15" x2="12" y2="3"></line>
                    </svg>
                    <span>Download APK {{ $androidRelease['version'] }}@if(!empty($androidRelease['size'])) ({{ $androidRelease['size'] }})@endif</span>
                </a>
                <a href="{{ $androidRelease['html_url'] }}" target="_blank" rel="noopener noreferrer" class="link-subtle android-release-link">
                    Lihat Rilis di GitHub
                </a>
            </div>
        </div>
    @endif

    <section class="section-card hero">
        <div class="badge-row">
            <span class="badge badge-type">{{ strtoupper($store->store_type) }}</span>
            <span class="badge {{ $store->is_open ? 'badge-open' : 'badge-closed' }}">{{ $store->is_open ? 'BUKA' : 'TUTUP' }}</span>
            @if ($store->rating_count > 0)
                <span class="badge badge-rating num">
                    <svg class="icon icon-sm" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon>
                    </svg>
                    <span>{{ number_format($store->rating_avg, 1) }} ({{ $store->rating_count }} ulasan)</span>
                </span>
            @endif
        </div>

        <h1>{{ $store->name }}</h1>

        @if ($store->description)
            <p class="meta hero-desc">{{ $store->description }}</p>
        @endif

        @if ($store->address || $store->opening_hours || ($store->latitude && $store->longitude))
            <div class="hero-meta-list">
                @if ($store->address)
                    <div class="hero-meta-item">
                        <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                            <circle cx="12" cy="10" r="3"></circle>
                        </svg>
                        <span>Alamat: {{ $store->address }}</span>
                    </div>
                @endif
                @if ($store->opening_hours)
                    <div class="hero-meta-item">
                        <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <circle cx="12" cy="12" r="10"></circle>
                            <polyline points="12 6 12 12 16 14"></polyline>
                        </svg>
                        <span class="num">Jam Operasional: {{ $store->opening_hours }}</span>
                    </div>
                @endif
                @if ($store->latitude && $store->longitude)
                    <div class="hero-meta-item">
                        <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <polygon points="3 11 22 2 13 21 11 13 3 11"></polygon>
                        </svg>
                        <a class="link-subtle" target="_blank" rel="noopener noreferrer" href="https://maps.google.com/?q={{ $store->latitude }},{{ $store->longitude }}">Buka Lokasi GPS di Google Maps</a>
                    </div>
                @endif
            </div>
        @endif

        @if ($store->now_playing_title)
            <div class="now-playing">
                <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M9 18V5l12-2v13"></path>
                    <circle cx="6" cy="18" r="3"></circle>
                    <circle cx="18" cy="16" r="3"></circle>
                </svg>
                <div>
                    <strong>Sedang Diputar di Toko:</strong> {{ $store->now_playing_title }}
                    @if ($store->now_playing_artist) &mdash; {{ $store->now_playing_artist }} @endif
                </div>
            </div>
        @endif
    </section>

    @if (session('order_success'))
        <div class="alert alert-ok" role="status">
            <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                <polyline points="22 4 12 14.01 9 11.01"></polyline>
            </svg>
            <span>{{ session('order_success') }}</span>
        </div>
    @endif

    @if ($errors->any())
        <div class="alert alert-err" role="alert">
            <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <circle cx="12" cy="12" r="10"></circle>
                <line x1="12" y1="8" x2="12" y2="12"></line>
                <line x1="12" y1="16" x2="12.01" y2="16"></line>
            </svg>
            <span>{{ $errors->first() }}</span>
        </div>
    @endif

    @php
        $categoryMap = [];
        foreach ($store->products as $prodItem) {
            $catLabel = trim((string) ($prodItem->category ?? ''));
            if ($catLabel === '') {
                $catLabel = 'Lainnya';
            }
            $catKey = mb_strtolower($catLabel, 'UTF-8');
            if (!isset($categoryMap[$catKey])) {
                $categoryMap[$catKey] = [
                    'key' => $catKey,
                    'label' => $catLabel,
                    'count' => 0,
                ];
            }
            $categoryMap[$catKey]['count']++;
        }
        $categories = array_values($categoryMap);
    @endphp

    <form id="order-form" method="POST" action="{{ url('/' . $store->slug . '/order') }}">
        @csrf

        <section id="menu-section">
            <div class="section-head">
                <div>
                    <div class="eyebrow">Katalog &amp; Pemesanan</div>
                    <h2>Menu &amp; Produk (<span class="num">{{ $store->products->count() }}</span>)</h2>
                </div>
            </div>

            @if ($store->vouchers->isNotEmpty())
                <div class="voucher-wrap">
                    <div class="voucher-header">
                        <div class="voucher-label">
                            <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2Z"></path>
                                <path d="M13 5v2"></path>
                                <path d="M13 17v2"></path>
                                <path d="M13 11v2"></path>
                            </svg>
                            <span>Voucher Promo Tersedia (klik untuk terapkan):</span>
                        </div>
                        <span id="voucher-feedback" class="voucher-feedback" aria-live="polite"></span>
                    </div>
                    <div class="voucher-list">
                        @foreach ($store->vouchers as $v)
                            <button type="button" class="voucher-pill" data-voucher="{{ $v->code }}">
                                <strong>{{ $v->code }}</strong>
                                <span>&bull;</span>
                                <span class="num">{{ $v->discount_type === 'percent' ? $v->discount_value . '%' : 'Rp ' . number_format($v->discount_value, 0, ',', '.') }}</span>
                                @if ($v->min_order > 0)
                                    <span class="num">(Min. Rp {{ number_format($v->min_order, 0, ',', '.') }})</span>
                                @endif
                            </button>
                        @endforeach
                    </div>
                </div>
            @endif

            @if (count($categories) > 1)
                <div class="cat-tabs" role="tablist" aria-label="Filter Kategori Menu">
                    <button type="button" class="cat-tab active" data-category="all" aria-pressed="true">
                        <span>Semua</span>
                        <span class="cat-count num">{{ $store->products->count() }}</span>
                    </button>
                    @foreach ($categories as $catInfo)
                        <button type="button" class="cat-tab" data-category="{{ $catInfo['key'] }}" aria-pressed="false">
                            <span>{{ $catInfo['label'] }}</span>
                            <span class="cat-count num">{{ $catInfo['count'] }}</span>
                        </button>
                    @endforeach
                </div>
            @endif

            <div class="prod-grid">
                @forelse ($store->products as $p)
                    @php
                        $pCategoryRaw = trim((string) ($p->category ?? ''));
                        if ($pCategoryRaw === '') {
                            $pCategoryRaw = 'Lainnya';
                        }
                        $pCatKey = mb_strtolower($pCategoryRaw, 'UTF-8');
                        $pCatLabel = $categoryMap[$pCatKey]['label'] ?? $pCategoryRaw;
                    @endphp
                    <article class="prod-card" data-category="{{ $pCatKey }}" data-product-id="{{ $p->id }}">
                        <div class="prod-top">
                            @if ($p->image_url)
                                <div class="prod-thumb">
                                    <img src="{{ $p->image_url }}" alt="{{ $p->name }}" loading="lazy" onerror="this.parentElement.style.display='none'">
                                </div>
                            @endif
                            <div class="prod-info">
                                <div class="prod-cat">{{ $pCatLabel }}</div>
                                <h3 class="prod-name">{{ $p->name }}</h3>
                                @if ($p->description)
                                    <p class="prod-desc">{{ $p->description }}</p>
                                @endif
                            </div>
                        </div>

                        <div class="prod-foot">
                            <div class="prod-price-wrap">
                                <span class="prod-price num">Rp {{ number_format($p->price, 0, ',', '.') }}</span>
                                <span class="prod-unit">/ {{ $p->unit }}</span>
                            </div>
                            <div class="qty-stepper">
                                <button type="button" class="qty-btn qty-dec" aria-label="Kurangi {{ $p->name }}">
                                    <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <line x1="5" y1="12" x2="19" y2="12"></line>
                                    </svg>
                                </button>
                                <input
                                    class="qty-input num"
                                    type="number"
                                    min="0"
                                    max="100"
                                    step="1"
                                    inputmode="numeric"
                                    name="quantities[{{ $p->id }}]"
                                    value="{{ old('quantities.' . $p->id, 0) }}"
                                    data-price="{{ (float) $p->price }}"
                                    data-name="{{ $p->name }}"
                                    aria-label="Jumlah {{ $p->name }}"
                                >
                                <button type="button" class="qty-btn qty-inc" aria-label="Tambah {{ $p->name }}">
                                    <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                        <line x1="12" y1="5" x2="12" y2="19"></line>
                                        <line x1="5" y1="12" x2="19" y2="12"></line>
                                    </svg>
                                </button>
                            </div>
                        </div>
                    </article>
                @empty
                    <div class="empty-state">Belum ada produk tersedia.</div>
                @endforelse
            </div>
        </section>

        @if ($store->products->isNotEmpty())
            <section id="checkout-card" class="section-card">
                <div class="section-head">
                    <div>
                        <div class="eyebrow">Checkout &amp; Antrean Kasir</div>
                        <div class="section-title-row">
                            <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"></path>
                                <line x1="3" y1="6" x2="21" y2="6"></line>
                                <path d="M16 10a4 4 0 0 1-8 0"></path>
                            </svg>
                            <h2>Verifikasi Pemesan &amp; Kirim ke Antrean POS</h2>
                        </div>
                    </div>
                </div>

                <div id="checkout-summary" class="checkout-summary" aria-live="polite">
                    <div class="checkout-summary-head">
                        <span>Ringkasan Pesanan</span>
                        <span id="checkout-summary-total" class="num">Rp 0</span>
                    </div>
                    <div id="checkout-summary-list" class="checkout-summary-empty">
                        Belum ada item dipilih. Tambahkan menu di atas untuk memesan.
                    </div>
                </div>

                <div class="field-grid">
                    <div class="field">
                        <label class="field-label" for="customer_name">Nama Lengkap</label>
                        <input id="customer_name" name="customer_name" placeholder="Nama Lengkap Anda" value="{{ old('customer_name') }}" required>
                    </div>
                    <div class="field">
                        <label class="field-label" for="customer_whatsapp">Nomor WhatsApp</label>
                        <input id="customer_whatsapp" name="customer_whatsapp" placeholder="Nomor WhatsApp Aktif (mis. 08123456789)" value="{{ old('customer_whatsapp') }}" required>
                    </div>
                </div>

                @php
                    $showTableSelect = $store->store_type === 'coffeeshop' || $store->tables_count > 0;
                @endphp
                <div class="field-grid{{ $showTableSelect ? '' : ' field-grid-single' }}">
                    @if ($showTableSelect)
                        <div class="field">
                            <label class="field-label" for="table_number">Nomor Meja / Takeaway</label>
                            <select id="table_number" name="table_number">
                                <option value="">-- Pilih Nomor Meja / Takeaway --</option>
                                @for ($m = 1; $m <= max(1, (int) $store->tables_count); $m++)
                                    <option value="Meja {{ $m }}" @selected($selectedTable === (string) $m || old('table_number') === "Meja $m")>Meja {{ $m }}</option>
                                @endfor
                            </select>
                        </div>
                    @endif
                    <div class="field">
                        <label class="field-label" for="voucher_code">Kode Voucher Promo (opsional)</label>
                        <input id="voucher_code" name="voucher_code" placeholder="Kode Voucher Promo (opsional)" value="{{ old('voucher_code') }}">
                    </div>
                </div>

                <div class="field">
                    <label class="field-label" for="order_notes">Catatan Pesanan (opsional)</label>
                    <textarea id="order_notes" name="notes" rows="2" placeholder="Catatan pesanan (opsional)">{{ old('notes') }}</textarea>
                </div>

                @if ($store->qris_image_url)
                    <div class="qris-panel">
                        <div class="qris-title">Pembayaran QRIS Toko</div>
                        <img class="qris-img" src="{{ $store->qris_image_url }}" alt="QRIS {{ $store->name }}">
                    </div>
                @endif

                <button type="submit" class="btn-primary">Kirim Pesanan ke Kasir (POS)</button>
            </section>
        @endif
    </form>

    <div class="two-col{{ $store->google_maps_review_url ? '' : ' two-col-single' }}">
        <!-- Cafe Jukebox: Request Lagu -->
        <section class="section-card">
            <div class="section-head">
                <div>
                    <div class="eyebrow">Musik Toko</div>
                    <div class="section-title-row">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <circle cx="12" cy="12" r="10"></circle>
                            <circle cx="12" cy="12" r="3"></circle>
                        </svg>
                        <h2>Cafe Jukebox &mdash; Request Lagu</h2>
                    </div>
                </div>
            </div>
            <p class="meta section-sub">Ingin lagu favorit Anda diputar di toko? Kirim request ke pemutar musik kasir.</p>
            <form method="POST" action="{{ url('/' . $store->slug . '/jukebox') }}">
                @csrf
                <div class="field">
                    <input name="requester_name" placeholder="Nama Anda" required>
                </div>
                <div class="field">
                    <input name="table_number" placeholder="Nomor Meja (opsional)" value="{{ old('table_number', $selectedTable ? 'Meja ' . $selectedTable : '') }}">
                </div>
                <div class="field">
                    <input name="song_title" placeholder="Judul Lagu yang Diminta" required>
                </div>
                <div class="field">
                    <input name="artist_name" placeholder="Nama Penyanyi / Band (opsional)">
                </div>
                <button type="submit" class="btn-secondary">Kirim Request Lagu</button>
            </form>
        </section>

        <!-- Google Maps Rating QR Code -->
        @if ($store->google_maps_review_url)
            <section class="section-card qr-card">
                <div>
                    <div class="eyebrow">Ulasan Lokasi</div>
                    <div class="section-title-row section-title-center">
                        <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon>
                        </svg>
                        <h2>Beri Rating di Google Maps</h2>
                    </div>
                    <p class="meta qr-desc">Scan QR Code di bawah ini atau klik tombol untuk memberi ulasan di Google Maps.</p>
                </div>
                <div class="qr-box">
                    <img src="https://api.qrserver.com/v1/create-qr-code/?size=180x180&data={{ urlencode($store->google_maps_review_url) }}" alt="QR Rating Google Maps {{ $store->name }}" width="180" height="180">
                </div>
                <a class="btn-secondary" href="{{ $store->google_maps_review_url }}" target="_blank" rel="noopener noreferrer">
                    <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path>
                        <polyline points="15 3 21 3 21 9"></polyline>
                        <line x1="10" y1="14" x2="21" y2="3"></line>
                    </svg>
                    <span>Buka Google Maps Review</span>
                </a>
            </section>
        @endif
    </div>

    <!-- Verified Reviews -->
    <section id="reviews-section" class="section-card">
        <div class="section-head">
            <div>
                <div class="eyebrow">Masukan Pengunjung</div>
                <h2>Ulasan Pelanggan (<span class="num">{{ $store->rating_count }}</span>)</h2>
            </div>
        </div>

        <form class="review-form" method="POST" action="{{ url('/' . $store->slug . '/review') }}">
            @csrf
            <div class="field-grid">
                <div class="field">
                    <input name="reviewer_name" placeholder="Nama Anda" required>
                </div>
                <div class="field">
                    <input name="reviewer_whatsapp" placeholder="No. WhatsApp (untuk badge Terverifikasi)">
                </div>
            </div>
            <div class="field">
                <select name="rating" required aria-label="Rating Toko">
                    <option value="5">5 / 5 - Sangat Puas</option>
                    <option value="4">4 / 5 - Puas</option>
                    <option value="3">3 / 5 - Cukup</option>
                    <option value="2">2 / 5 - Kurang</option>
                    <option value="1">1 / 5 - Buruk</option>
                </select>
            </div>
            <div class="field">
                <textarea name="comment" rows="2" placeholder="Tulis ulasan Anda tentang toko ini..."></textarea>
            </div>
            <button type="submit" class="btn-secondary">Kirim Ulasan</button>
        </form>

        <div class="review-list">
            @forelse ($store->reviews as $rev)
                <article class="review-item">
                    <div class="review-head">
                        <span class="review-author">{{ $rev->reviewer_name }}</span>
                        <span class="review-stars" aria-label="Rating {{ $rev->rating }} dari 5">
                            @for ($s = 1; $s <= 5; $s++)
                                <svg class="icon icon-sm {{ $s <= (int) $rev->rating ? '' : 'star-empty' }}" viewBox="0 0 24 24" fill="{{ $s <= (int) $rev->rating ? 'currentColor' : 'none' }}" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon>
                                </svg>
                            @endfor
                            <span class="review-score num">{{ $rev->rating }}/5</span>
                        </span>
                    </div>
                    @if ($rev->is_verified_order)
                        <div class="verified-badge">
                            <svg class="icon icon-sm" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                                <polyline points="22 4 12 14.01 9 11.01"></polyline>
                            </svg>
                            <span>Pelanggan Terverifikasi</span>
                        </div>
                    @endif
                    @if ($rev->comment)
                        <p class="review-comment">{{ $rev->comment }}</p>
                    @endif
                </article>
            @empty
                <p class="meta">Belum ada ulasan. Jadilah yang pertama mengulas!</p>
            @endforelse
        </div>
    </section>
</main>

@if ($store->products->isNotEmpty())
    <div id="sticky-cart-bar" class="sticky-cart-bar" role="region" aria-label="Ringkasan Keranjang">
        <div class="sticky-cart-inner">
            <div class="sticky-cart-info">
                <div class="sticky-cart-icon">
                    <svg class="icon icon-lg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"></path>
                        <line x1="3" y1="6" x2="21" y2="6"></line>
                        <path d="M16 10a4 4 0 0 1-8 0"></path>
                    </svg>
                </div>
                <div class="sticky-cart-meta">
                    <span id="cart-count" class="cart-count num">0 item</span>
                    <span id="cart-total" class="cart-total num">Rp 0</span>
                </div>
            </div>
            <button type="button" id="cart-checkout-btn" class="btn-primary cart-checkout-btn">Lanjut Pesan</button>
        </div>
    </div>
@endif

<script>
document.addEventListener('DOMContentLoaded', function () {
    const orderForm = document.getElementById('order-form');
    const qtyInputs = Array.from(document.querySelectorAll('.qty-input'));
    const catTabs = Array.from(document.querySelectorAll('.cat-tab'));
    const prodCards = Array.from(document.querySelectorAll('.prod-card'));
    const voucherPills = Array.from(document.querySelectorAll('.voucher-pill'));
    const voucherInput = document.querySelector('input[name="voucher_code"]');
    const voucherFeedback = document.getElementById('voucher-feedback');
    const stickyBar = document.getElementById('sticky-cart-bar');
    const cartCountEl = document.getElementById('cart-count');
    const cartTotalEl = document.getElementById('cart-total');
    const cartCheckoutBtn = document.getElementById('cart-checkout-btn');
    const checkoutCard = document.getElementById('checkout-card');
    const checkoutSummaryTotal = document.getElementById('checkout-summary-total');
    const checkoutSummaryList = document.getElementById('checkout-summary-list');
    const customerNameInput = document.querySelector('input[name="customer_name"]');

    function formatRupiah(amount) {
        const rounded = Math.max(0, Math.round(Number(amount) || 0));
        return 'Rp ' + rounded.toLocaleString('id-ID');
    }

    function clampQty(raw) {
        const parsed = parseInt(raw, 10);
        if (Number.isNaN(parsed) || parsed < 0) return 0;
        if (parsed > 100) return 100;
        return parsed;
    }

    function syncCartState(shouldNormalize) {
        const normalize = shouldNormalize === true;
        let totalItems = 0;
        let totalAmount = 0;
        const selected = [];

        qtyInputs.forEach(function (input) {
            const rawTrimmed = String(input.value).trim();
            const qty = rawTrimmed === '' ? 0 : clampQty(rawTrimmed);
            if (normalize && String(qty) !== String(input.value)) {
                input.value = String(qty);
            }
            const price = Number(input.dataset.price || 0);
            const name = input.dataset.name || 'Produk';
            const card = input.closest('.prod-card');
            if (card) {
                card.classList.toggle('has-qty', qty > 0);
            }
            if (qty > 0) {
                totalItems += qty;
                const subtotal = qty * price;
                totalAmount += subtotal;
                selected.push({ name: name, qty: qty, subtotal: subtotal });
            }
        });

        const formattedTotal = formatRupiah(totalAmount);

        if (cartCountEl) {
            cartCountEl.textContent = totalItems + ' item';
        }
        if (cartTotalEl) {
            cartTotalEl.textContent = formattedTotal;
        }
        if (stickyBar) {
            stickyBar.classList.toggle('has-items', totalItems > 0);
        }
        if (checkoutSummaryTotal) {
            checkoutSummaryTotal.textContent = formattedTotal;
        }
        if (checkoutSummaryList) {
            while (checkoutSummaryList.firstChild) {
                checkoutSummaryList.removeChild(checkoutSummaryList.firstChild);
            }
            if (selected.length === 0) {
                checkoutSummaryList.className = 'checkout-summary-empty';
                checkoutSummaryList.textContent = 'Belum ada item dipilih. Tambahkan menu di atas untuk memesan.';
            } else {
                checkoutSummaryList.className = 'checkout-summary-items';
                selected.forEach(function (item) {
                    const row = document.createElement('div');
                    row.className = 'checkout-summary-row';

                    const label = document.createElement('span');
                    label.textContent = item.qty + 'x ' + item.name;

                    const val = document.createElement('span');
                    val.className = 'num';
                    val.textContent = formatRupiah(item.subtotal);

                    row.appendChild(label);
                    row.appendChild(val);
                    checkoutSummaryList.appendChild(row);
                });
            }
        }
    }

    // Stepper buttons (+/-)
    document.querySelectorAll('.qty-stepper').forEach(function (stepper) {
        const input = stepper.querySelector('.qty-input');
        const decBtn = stepper.querySelector('.qty-dec');
        const incBtn = stepper.querySelector('.qty-inc');
        if (!input) return;

        if (decBtn) {
            decBtn.addEventListener('click', function () {
                const next = Math.max(0, clampQty(input.value) - 1);
                input.value = String(next);
                syncCartState(true);
            });
        }
        if (incBtn) {
            incBtn.addEventListener('click', function () {
                const next = Math.min(100, clampQty(input.value) + 1);
                input.value = String(next);
                syncCartState(true);
            });
        }
        input.addEventListener('input', function () {
            syncCartState(false);
        });
        input.addEventListener('change', function () {
            syncCartState(true);
        });
        input.addEventListener('blur', function () {
            syncCartState(true);
        });
    });

    if (orderForm) {
        orderForm.addEventListener('submit', function () {
            syncCartState(true);
        });
    }

    // Category filter tabs (hide cards via CSS/hidden only; never disable inputs)
    catTabs.forEach(function (tab) {
        tab.addEventListener('click', function () {
            const targetCat = tab.dataset.category || 'all';
            catTabs.forEach(function (btn) {
                const active = btn === tab;
                btn.classList.toggle('active', active);
                btn.setAttribute('aria-pressed', active ? 'true' : 'false');
            });
            prodCards.forEach(function (card) {
                const cardCat = card.dataset.category || '';
                const visible = targetCat === 'all' || cardCat === targetCat;
                card.hidden = !visible;
            });
        });
    });

    // Clickable voucher pills
    function syncVoucherPills() {
        const current = voucherInput ? voucherInput.value.trim().toUpperCase() : '';
        voucherPills.forEach(function (pill) {
            const code = (pill.dataset.voucher || '').trim().toUpperCase();
            pill.classList.toggle('active', current !== '' && code === current);
        });
    }

    voucherPills.forEach(function (pill) {
        pill.addEventListener('click', function () {
            const code = (pill.dataset.voucher || '').trim();
            if (!voucherInput || !code) return;
            voucherInput.value = code;
            syncVoucherPills();
            if (voucherFeedback) {
                voucherFeedback.textContent = 'Voucher ' + code + ' diterapkan';
            }
        });
    });

    if (voucherInput) {
        voucherInput.addEventListener('input', function () {
            syncVoucherPills();
            if (voucherFeedback) {
                voucherFeedback.textContent = '';
            }
        });
    }

    // Sticky bottom cart bar CTA
    if (cartCheckoutBtn && checkoutCard) {
        cartCheckoutBtn.addEventListener('click', function () {
            checkoutCard.scrollIntoView({ behavior: 'smooth', block: 'start' });
            if (customerNameInput) {
                setTimeout(function () {
                    customerNameInput.focus({ preventScroll: true });
                }, 300);
            }
        });
    }

    // Initial sync on load (handles old('quantities.*') and old('voucher_code') after validation errors)
    syncCartState(true);
    syncVoucherPills();
});
</script>
</body>
</html>
