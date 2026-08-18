# Sallah-Ha (صلّحها) - Detailed System Architecture

## 1. Executive Summary & Architectural Overview

**Sallah-Ha (صلّحها)** is an enterprise-grade home maintenance and skilled trades platform tailored specifically for the Sudanese operational landscape (Khartoum, Port Sudan, and key state capitals). The platform bridges homeowners and businesses with vetted technicians across plumbing, electrical, HVAC/AC, and appliance repair sectors.

### Architectural Philosophy
1. **Offline-First & Connectivity Resilience**: Designed to operate smoothly under fluctuating network bandwidth (2G/3G/4G/Wi-Fi outages) using local offline storage, transactional syncing, and SMS fallback protocols.
2. **Local Financial Integration**: Built to natively handle Sudanese digital banking ecosystems (Bankak by Bank of Khartoum, Ocash, Fawry, direct card transfers) alongside Cash on Delivery (COD) supported by a technician wallet lock system.
3. **Escrow & Trust First**: Built-in 7-day warranty handling, multi-stage technician identity vetting (National ID + Police Clearance "Fish" + Residential Guarantees), and automated escrow holds.

---

## 2. High-Level System Architecture

```
                                  +---------------------------------------+
                                  |            FLUTTER APP                |
                                  |  (Homeowners, Businesses, Techs)     |
                                  +-------------------+-------------------+
                                                      |
                                   REST / WebSockets  |  SMS Fallback
                                                      v
                                  +-------------------+-------------------+
                                  |       API GATEWAY / NGINX / ALB       |
                                  |   Rate Limiting | JWT Auth | SSL      |
                                  +-------------------+-------------------+
                                                      |
        +---------------------------------------------+---------------------------------------------+
        |                                             |                                             |
        v                                             v                                             v
+-------+--------------------+              +---------+------------------+              +-------------+------------------+
|   BOOKING & DISPATCH SVC   |              |  FINANCIAL & ESCROW SVC   |              |   VETTING & DISPUTE SVC      |
| - Spatial Radius Matching  |              | - Bankak / Ocash / Fawry  |              | - Nat. ID & Fish Verification    |
| - State Machine Pipeline   |              | - Wallet & COD Lock System|              | - 7-Day Warranty Engine          |
| - Geofencing & Tracking    |              | - Escrow Release Engine   |              | - Two-Way Rating & Flags         |
+-------+--------------------+              +---------+------------------+              +-------------+------------------+
        |                                             |                                             |
        +---------------------------------------------+---------------------------------------------+
                                                      |
                                                      v
                                  +-------------------+-------------------+
                                  |   CORE STORAGE & DATA LAYER           |
                                  |                                       |
                                  |  - PostgreSQL 15 + PostGIS            |
                                  |  - Redis 7 (Location & Sessions)      |
                                  |  - MinIO / AWS S3 (Media & Voice)     |
                                  +---------------------------------------+
```

---

## 3. Core Subsystems & Components

### 3.1 Mobile Frontend Layer (Flutter)
* **Single Cross-Platform Codebase**: Target Android (API 21+) and iOS (iOS 12+).
* **Architecture**: Clean Architecture + BLoC (Business Logic Component) / Riverpod.
* **Offline Database**: Hive / Sqflite for local caching of draft bookings, active job states, and service catalogs.
* **Multi-Modal Recorder**: Native audio recording for Sudanese Arabic voice notes, video clipping (up to 15 seconds), and image optimization/compression before upload.

### 3.2 API Gateway & Backend Services
* **Language & Framework**: Python (FastAPI) or Node.js (Express with TypeScript) for high-throughput asynchronous execution.
* **Real-time Engine**: Socket.IO / WebSockets for live technician tracking (`En Route` and `In Progress`) with graceful fallback to short polling over HTTPS.
* **Push Notifications**: Firebase Cloud Messaging (FCM) + Local Push Notification Manager.

### 3.3 Database & Spatial Layer
* **Primary DB**: PostgreSQL 15 with **PostGIS** extension.
  * Spatial Indexing (`GIST` indexes on `geography(Point, 4326)`) for instant proximity searching of available technicians within a 5km–15km radius.
  * Transactional ACID guarantees for escrow payments and ledger calculations.
* **Caching & Ephemeral Store**: Redis 7.
  * Real-time technician location coordinates (GEO spatial data structure).
  * JWT session revocation lists and rate-limiting buckets.

---

## 4. Key Workflows & Sequence Diagrams

### 4.1 Multi-Modal Booking & Spatial Technician Matching

```
User (App)                 API Gateway               PostGIS DB               Technician App
    |                           |                        |                           |
    |-- 1. Create Request ------>|                        |                           |
    |   (Text, Photos, Voice,   |                        |                           |
    |    GPS / District)        |                        |                           |
    |                           |-- 2. Query Radius ---->|                           |
    |                           |   (ST_DWithin < 10km)  |                           |
    |                           |<-- 3. Return Techs ----|                           |
    |                           |                        |                           |
    |                           |-- 4. Dispatch Alert (Push/WebSocket) ------------->|
    |                           |                                                    |-- 5. Accept Job
    |<-- 6. Tech Accepted ------|<---------------------------------------------------|
    |    & Live Coordinates     |                        |                           |
```

### 4.2 Financial Settlement, COD & Escrow Mechanism

```
                            +-----------------------------------+
                            |        Service Request Created    |
                            +-----------------+-----------------+
                                              |
                     +------------------------+------------------------+
                     |                                                 |
             [ Digital Payment ]                                [ Cash on Delivery ]
       (Bankak / Ocash / Fawry Transfer)                        (COD with Safety Lock)
                     |                                                 |
                     v                                                 v
    +----------------------------------+             +-----------------------------------+
    | Hold Payment in Platform Escrow  |             | Check Tech In-App Wallet Balance  |
    | Wallet until Job Completed       |             | (Min Balance >= Commission Fee)   |
    +----------------+-----------------+             +-----------------+-----------------+
                     |                                                 |
                     |                                                 v
                     |                               +-----------------------------------+
                     |                               | Lock Commission (10%-15%) in      |
                     |                               | Tech Wallet as Pending Deduction  |
                     |                               +-----------------+-----------------+
                     |                                                 |
                     +------------------------+------------------------+
                                              |
                                              v
                            +-----------------------------------+
                            |     Technician Completes Job      |
                            +-----------------+-----------------+
                                              |
                                              v
                            +-----------------------------------+
                            | Customer Confirms & Rates Service |
                            +-----------------+-----------------+
                                              |
                     +------------------------+------------------------+
                     |                                                 |
                     v                                                 v
    +----------------------------------+             +-----------------------------------+
    | Release Escrow Funds to Tech     |             | Finalize Commission Deduction from|
    | Account (- 10%-15% Platform Fee) |             | Tech Wallet                       |
    +----------------------------------+             +-----------------------------------+
```

---

## 5. Offline-First & Network Degradation Strategy

In Sudan, internet connectivity may degrade from high-speed mobile data to slow 2G, or disconnect completely. Sallah-Ha handles this through a 4-tier resilience strategy:

1. **Tier 1 (Optimal - Wi-Fi / 4G)**: Real-time WebSockets, high-resolution media upload, live GPS map streaming.
2. **Tier 2 (Degraded - 2G / 3G)**: Client-side heavy image compression (WebP, < 100KB), audio compression (Opus / AAC-LC < 64kbps), REST polling fallback instead of WebSockets.
3. **Tier 3 (Offline Draft)**: Requests created offline are saved locally in Hive DB with status `PENDING_SYNC`. Background sync engine (WorkManager on Android / BGAppRefresh on iOS) attempts sync upon reconnection.
4. **Tier 4 (Critical Fallback - SMS Gateway)**: If data connectivity fails, users can send an encoded SMS string to Sallah-Ha SMS Gateway (`+249...`), parsing:
   `SH#BOOK#<SERVICE_CODE>#<DISTRICT_ID>#<LAT>,<LNG>`
   The backend creates the job request and notifies nearby technicians via SMS/Push.

---

## 6. Trust, Safety & Warranty Operations

1. **Vetting Gate**: Technician status transitions: `REGISTERED` -> `DOCUMENTS_SUBMITTED` -> `UNDER_BACKGROUND_CHECK` -> `ACTIVE`. Account activation requires approval of:
   * Sudanese National ID.
   * Police Clearance Certificate (Fish / كشف الفيش).
   * Local Residential Guarantee (Kafeel / Sponsor or Neighborhood Admin declaration).
2. **7-Day Warranty Pipeline**:
   * Every completed job automatically opens a 7-day guarantee window.
   * Customer can click "Claim Warranty" on completed order.
   * Dispatches a free re-inspection job assigned to original or senior technician.
   * Disputes are mediated by Platform Administrators via Admin Panel.
3. **Two-Way Rating Engine**:
   * Customer rates technician on Quality, Timeliness, and Cleanliness (1–5 Stars).
   * Technician rates customer on Respect and Payment Reliability.
   * Ratings < 3.5 trigger automatic operational review and temporary queue de-prioritization.

---

## 7. Scalability & Deployment Specs

* **Containerization**: Docker containers managed via Kubernetes or AWS ECS / DigitalOcean Kubernetes.
* **Object Storage**: S3-compatible storage (MinIO on-premise or Cloud S3) for audio voice notes, inspection photos, and identity documents with client-side encryption for sensitive IDs.
* **Localization Setup**: Native Flutter i18n support for Sudanese Arabic (`ar_SD`), Modern Standard Arabic (`ar`), and English (`en`). Supports instant RTL/LTR switching.
