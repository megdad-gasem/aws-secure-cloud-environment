# Sallah-Ha (صلّحها) - Home Maintenance & On-Demand Services Platform

[![Sudan Localized](https://img.shields.io/badge/Market-Sudan%20%28Khartoum%20%7C%20Port%20Sudan%29-green.svg)](#)
[![Flutter Web](https://img.shields.io/badge/Frontend-Flutter%203.x%20%28Mobile%20%2B%20Web%29-blue.svg)](#)
[![Database](https://img.shields.io/badge/Database-PostgreSQL%2015%20%2B%20PostGIS-blue.svg)](#)
[![Escrow](https://img.shields.io/badge/Payments-Bankak%20%7C%20Ocash%20%7C%20Escrow%20%7C%20COD-orange.svg)](#)
[![Warranty](https://img.shields.io/badge/Trust-7--Day%20Service%20Guarantee-brightgreen.svg)](#)

> **Sallah-Ha (صلّحها)** is an enterprise-grade home maintenance and skilled trades platform designed specifically for the Sudanese operational ecosystem. It transforms an informal, word-of-mouth skilled labor market into a secure, digitized, and trusted ecosystem connecting homeowners and B2B clients with verified, background-checked technicians (plumbers, electricians, HVAC/AC specialists, appliance repairmen).

---

## 🌐 Web Application & Live Preview

The platform includes a responsive **Flutter Web Portal** supporting both homeowners and platform operations dispatchers with full Arabic RTL/LTR dialect toggling.

### Running the Web Application
```bash
# Navigate to the Flutter project
cd sallah_ha_flutter

# Build release web bundle
flutter build web --release

# Serve locally
cd build/web
python3 -m http.server 8080
```
Then open `http://localhost:8080` in your browser.

---

## 📄 Key Documentation Quick Links

* 📐 **[Detailed System Architecture](docs/ARCHITECTURE.md)**: Architectural blueprints, component diagrams, offline-first sync engine, Bankak/Ocash/COD escrow workflows, and warranty pipelines.
* 🗄️ **[Database Schema SQL Script](docs/DATABASE_SCHEMA.sql)**: Production-ready PostgreSQL 15 + PostGIS SQL script defining tables, spatial GIST indexes, enums, foreign keys, and constraints.
* 📑 **[Database Schema Documentation](docs/DATABASE_SCHEMA.md)**: Comprehensive ERD diagrams, entity explanations, spatial proximity search queries, and escrow transaction flows.
* 📱 **[Flutter Project Architecture](docs/FLUTTER_STRUCTURE.md)**: Feature-first Clean Architecture Flutter project design, state machines, hardware integration (audio voice notes, photo/video compression), and Sudanese Arabic localization.
* 🏗️ **[Flutter Application Codebase](sallah_ha_flutter/)**: Modular scaffold containing `pubspec.yaml`, web platform configuration (`web/index.html`), localization assets (`ar_SD`, `en`), main entrypoint (`lib/main.dart`), offline sync manager, and feature folders.

---

## 🛡️ Core Platform Differentiators

### 1. Multi-Modal Issue Reporting
To accommodate all literacy and language levels in Sudan, users can create service requests using:
* 🎙️ **Voice Notes**: Compact Opus/AAC audio recordings in Sudanese Arabic dialect.
* 📸 **Photos & Short Video Clips**: Heavy client-side compression (WebP / H.264) for weak network zones.
* ✍️ **Text & District Picker**: GPS auto-detection paired with manual state/district selection.

### 2. Local Financial Integration & Safety Mechanisms
* **Sudanese Digital Gateways**: Direct payment integration with Bankak (Bank of Khartoum), Ocash, Fawry, and card transfers.
* **Platform Escrow Hold**: Customer payments are held securely in escrow and only released to the technician after the customer confirms satisfactory job completion.
* **COD Commission Lock**: Cash on Delivery is fully supported via a technician wallet deduction system. The platform commission (10%–15%) is locked in the technician's wallet upon job acceptance.

### 3. Low Bandwidth & Offline-First Strategy
* **4-Tier Network Resilience**: Real-time WebSockets on high-speed internet $\rightarrow$ Heavy compression polling on 2G/3G $\rightarrow$ Local Hive offline queue $\rightarrow$ Compressed SMS Gateway Fallback string:
  `SH#BOOK#<SERVICE_CODE>#<DISTRICT_ID>#<LAT>,<LNG>`

### 4. Trust, Vetting & 7-Day Warranty
* **Strict Technician Vetting**: Mandatory submission of Sudanese National ID, Police Clearance Certificate (*Fish / كشف الفيش*), and Local Residential Guarantee prior to account activation.
* **7-Day Guarantee**: Standard 7-day warranty on all completed services with automated free re-inspection dispatch.

---

## 🚀 Execution & Implementation Roadmap (MVP)

| Phase | Timeline | Major Milestones |
| :--- | :--- | :--- |
| **Phase 1** | Months 1–2 | System Architecture & Database Schema, Flutter Clean Architecture & Web Scaffold, Localization (`ar_SD`/`en`). |
| **Phase 2** | Months 3–4 | Backend REST & WebSockets, Bankak/Ocash API integration, Multi-modal upload pipeline, Core booking state machine. |
| **Phase 3** | Month 5 | Targeted Beta Launch with 50 vetted technicians in Khartoum / Port Sudan. |
| **Phase 4** | Month 6+ | Full Commercial Rollout, B2B Maintenance Contract Subscription module, Regional state expansion. |

---

## 🛠️ Project Directory Layout

```
.
├── README.md                          # Master Project Overview & Blueprint
├── docs/
│   ├── ARCHITECTURE.md                # System Architecture & Flowcharts
│   ├── DATABASE_SCHEMA.md             # ERD & Database Documentation
│   ├── DATABASE_SCHEMA.sql            # PostgreSQL 15 + PostGIS SQL Schema Script
│   └── FLUTTER_STRUCTURE.md           # Flutter Clean Architecture Guide
└── sallah_ha_flutter/                 # Flutter Mobile & Web Source
    ├── assets/
    │   └── translations/              # Localized JSON strings (ar_SD.json & en.json)
    ├── lib/
    │   ├── main.dart                  # App & Web Portal Entrypoint
    │   ├── core/                      # Shared kernel (theme, network, offline sync, audio)
    │   └── features/                  # Features (auth, booking, technician, wallet, warranty, chat)
    ├── web/                           # Web Platform Configuration (index.html, manifest)
    └── pubspec.yaml                   # Flutter Dependencies Configuration
```
