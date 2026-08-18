# Sallah-Ha (صلّحها) - Flutter Project Architecture

## 1. Overview & Clean Architecture Principles

The **Sallah-Ha** mobile client is structured using **Clean Architecture** with a **Feature-First** directory layout. This isolates domain logic from data sources and UI presentation, making the app highly testable, resilient to API changes, and capable of operating offline seamlessly.

```
sallah_ha_flutter/
├── assets/
│   ├── icons/
│   ├── images/
│   └── translations/           # ar_SD.json (Sudanese Arabic) & en.json
├── lib/
│   ├── main.dart               # App entrypoint & Localization config
│   ├── core/                   # Shared kernel & services
│   │   ├── constants/          # Colors, API endpoints, Sudan District Enums
│   │   ├── network/            # Dio Client, Socket.IO, Connectivity Interceptor
│   │   ├── services/           # Offline Sync Manager, Audio Recorder, Location Engine
│   │   ├── theme/              # RTL/LTR Material 3 Theme Configuration
│   │   └── widgets/            # Reusable UI widgets (WarrantyBadge, MultiModalInput)
│   └── features/               # Feature Modules
│       ├── auth/               # Phone OTP, National ID Vetting Uploads
│       ├── booking/            # Smart Booking, Audio Recording, Tracking State Machine
│       ├── technician/         # Tech Mode, Proximity Map, Job Acceptance
│       ├── wallet/             # Bankak / Ocash Escrow & COD Commission Locker
│       ├── warranty/           # 7-Day Warranty Claim & Re-inspection
│       └── chat/               # Voice Note Chat & Real-time Location Sharing
└── pubspec.yaml                # Project manifest & dependency lock
```

---

## 2. Feature Module Layout (Clean Architecture)

Each feature folder inside `lib/features/` adheres to 3 strict layers:

```
feature_name/
├── domain/                     # Pure Dart (No Flutter dependency)
│   ├── entities/               # Core domain objects (e.g. Booking, Wallet)
│   ├── repositories/           # Abstract repository contracts
│   └── usecases/               # Isolated business rules (e.g. SubmitMultiModalBooking)
├── data/                       # Data manipulation & serialization
│   ├── models/                 # JSON / Hive serialization models
│   ├── datasources/            # Remote REST/WebSocket & Local Hive/Sqflite DB
│   └── repositories/           # Repository implementations with offline cache strategy
└── presentation/               # Flutter UI layer
    ├── bloc/                   # BLoC / Riverpod state handlers
    ├── pages/                  # Screen views
    └── widgets/                # Feature-specific UI components
```

---

## 3. Core Modules & Hardware Integration

### 3.1 Multi-Modal Input Handler (`core/services/audio_media_service.dart`)
* **Voice Notes**: Uses `record` and `audioplayers` packages to encode audio into compact Opus / AAC format.
* **Photo & Video Compression**: Integrates `image_picker` with automatic resolution downsizing (max 1080p, WebP compression < 100KB) to perform reliably over weak Sudanese 2G/3G mobile networks.

### 3.2 Offline Sync & SMS Fallback Engine (`core/services/offline_sync_manager.dart`)
* When network connectivity drops, new service requests are serialized into local **Hive** boxes with `SyncStatus.pending`.
* If data connectivity remains unavailable, the user can trigger the **SMS Fallback Engine** which generates a compressed string:
  `SH#BOOK#<SERVICE_CODE>#<DISTRICT_ID>#<LAT>,<LNG>`
  This is dispatched directly to Sallah-Ha's backend SMS receiver.

### 3.3 RTL & Sudanese Arabic Localization (`assets/translations/ar_SD.json`)
* Native support for Sudanese Arabic dialect (`ar_SD`), Modern Standard Arabic (`ar`), and English (`en`).
* Uses Flutter's `Directionality` widgets for seamless Right-to-Left (RTL) mirroring across all screens.

---

## 4. State Machine for Live Booking & Order Tracking

```
[ REQUEST_SUBMITTED ] ──(Tech Accepts)──> [ TECHNICIAN_ASSIGNED ]
                                                  │
                                          (Tech Navigates)
                                                  │
                                                  v
[ IN_PROGRESS ] <──(Job Commences)── [ EN_ROUTE ]
       │
       ├──(Parts Needed)──> [ WAITING_PARTS ] ──(Resume)──> [ IN_PROGRESS ]
       │
       └──(Job Finished)──> [ COMPLETED ] ──(Auto-triggers)──> [ 7-DAY WARRANTY ACTIVE ]
```
