# Sallah-Ha (صلّحها) - Database Schema Documentation

## 1. Overview & Spatial Extensions

The **Sallah-Ha** database is designed for **PostgreSQL 15+** with the **PostGIS** extension enabled to support fast, accurate geospatial queries (finding nearby plumbers, electricians, or AC specialists within Khartoum, Port Sudan, and other cities).

### Key Architectural Database Features
* **PostGIS Proximity Search**: Uses `GEOGRAPHY(Point, 4326)` for spatial columns, indexed with spatial GIST indexes. Proximity queries like `ST_DWithin(tech_location, user_location, radius_meters)` run in under 5ms.
* **ACID Financial Escrow Ledger**: Financial transactions, escrow holds, and technician wallet deductions use strict double-entry style status checks and atomic locking.
* **Sudan Specific Custom Enums**: Native support for Bankak, Ocash, Fawry, Direct Card Transfers, and Cash on Delivery (COD) with commission locks.

---

## 2. Entity Relationship Diagram (Textual Representation)

```
 [ USERS ] <1---1> [ WALLETS ]
    ^
    | (1:N)
    +---> [ USER_LOCATIONS ] (Coordinates - PostGIS Point)
    |
    | (1:1)
    +---> [ TECHNICIAN_PROFILES ] <1---1> [ TECHNICIAN_VETTING_DOCUMENTS ]
                ^                              (National ID + Police Fish + Guarantee)
                | (N:M)
                +-----> [ TECHNICIAN_SKILLS ] <-----> [ SERVICES ] <---- [ SERVICE_CATEGORIES ]
                |                                         ^
                | (1:N)                                   |
                +-----------------+                       |
                                  v                       |
                             [ BOOKINGS ] <---------------+
                             ^    ^    ^
                 (1:N)       |    |    | (1:1)
  [ BOOKING_MEDIA ] ---------+    |    +--------> [ SERVICE_WARRANTIES ] (7-Day Guarantee Engine)
  (Voice / Photo / Video)         |
                                  | (1:1)
                                  +-------------> [ REVIEWS_RATINGS ] (Two-way mutual feedback)
```

---

## 3. Core Tables & Field Descriptions

### 3.1 `users` & `user_locations`
* **`users`**: Stores user core credentials, phone numbers (`+249...`), role (`CUSTOMER`, `TECHNICIAN`, `B2B_CLIENT`, `ADMIN`), status (`PENDING_VERIFICATION`, `ACTIVE`, `SUSPENDED`), and localized UI language (`ar_SD`, `ar`, `en`).
* **`user_locations`**: Stores saved addresses with district names and `coordinates GEOGRAPHY(Point, 4326)`.

### 3.2 `technician_profiles` & `technician_vetting_documents`
* **`technician_profiles`**: Tracks availability (`is_online`), real-time PostGIS GPS location (`current_location`), aggregate rating (`rating_avg`), and commission rate (10% - 15%).
* **`technician_vetting_documents`**: Enforces strict trust & safety requirements prior to account activation:
  * Sudanese National ID (`national_id_front_url`, `national_id_back_url`).
  * Police Clearance Certificate / Fish (`police_clearance_fish_url`).
  * Local Residential Guarantee (`residential_guarantee_url`).

### 3.3 `service_categories`, `services`, & `technician_skills`
* Pre-configured trade categories (`PLUMBING`, `ELECTRICAL`, `HVAC_AC`, `APPLIANCE_REPAIR`, `CARPENTRY`, `GENERAL_MAINTENANCE`).
* Multi-lingual service titles/descriptions (`title_ar`, `title_en`) and base pricing in SDG (`base_price_sdg`, `emergency_surcharge_sdg`).

### 3.4 `bookings` & `booking_media`
* **`bookings`**: Central state machine tracking order status:
  `REQUEST_SUBMITTED` $\rightarrow$ `TECHNICIAN_ASSIGNED` $\rightarrow$ `EN_ROUTE` $\rightarrow$ `IN_PROGRESS` $\rightarrow$ `COMPLETED` / `CANCELLED_BY_USER` / `DISPUTED`.
* **`booking_media`**: Handles multi-modal issue attachments:
  * Audio Voice Notes (Opus / AAC-LC format with duration in seconds).
  * High-compression photos and short video clips.

### 3.5 `wallets` & `payment_transactions`
* **`wallets`**: Tracks user and technician in-app SDG balances.
* **`locked_balance_sdg`**: When a technician accepts a COD (Cash on Delivery) order, the platform commission (10%–15%) is moved to `locked_balance_sdg` until the customer confirms completion and pays cash. If the technician's available balance is lower than the required commission, the COD order cannot be accepted.
* **`payment_transactions`**: Maintains escrow status (`HELD_IN_ESCROW`, `RELEASED_TO_TECH`, `REFUNDED_TO_USER`). Supports Bankak, Ocash, Fawry, and card payments.

### 3.6 `service_warranties` & `reviews_ratings`
* **`service_warranties`**: Automatically generated upon booking completion. Grants a 7-day warranty window (`start_date` to `end_date = start_date + 7 days`). If claimed, links to a re-inspection booking.
* **`reviews_ratings`**: Two-way feedback mechanism (Customer rates technician on quality & punctuality; Technician rates customer). Ratings < 3 stars trigger automatic flag for admin review.

---

## 4. Key Spatial & Database Queries

### Proximity Search: Find Vetted Technicians within 10km Radius
```sql
SELECT
    tp.id AS technician_id,
    u.full_name,
    u.phone_number,
    tp.rating_avg,
    ST_Distance(tp.current_location, ST_MakePoint(32.5599, 15.5007)::geography) / 1000.0 AS distance_km
FROM technician_profiles tp
JOIN users u ON tp.user_id = u.id
WHERE tp.is_online = TRUE
  AND tp.vetting_status = 'APPROVED'
  AND ST_DWithin(
        tp.current_location,
        ST_MakePoint(32.5599, 15.5007)::geography, -- Example Khartoum Coordinates (Lng, Lat)
        10000 -- 10,000 meters = 10km
      )
ORDER BY distance_km ASC;
```

### Escrow Completion & Wallet Release Transaction
```sql
BEGIN;

-- 1. Update Booking Status to Completed
UPDATE bookings
SET status = 'COMPLETED', completed_at = CURRENT_TIMESTAMP, payment_status = 'RELEASED_TO_TECH'
WHERE id = 'booking-uuid-here' AND payment_status = 'HELD_IN_ESCROW';

-- 2. Release Escrow Amount to Technician Wallet (- 15% Platform Commission)
UPDATE wallets
SET balance_sdg = balance_sdg + (8500.00 * 0.85) -- Net 85% to Tech
WHERE user_id = 'tech-user-uuid-here';

-- 3. Log Escrow Transaction
UPDATE payment_transactions
SET status = 'RELEASED_TO_TECH', escrow_released_at = CURRENT_TIMESTAMP
WHERE booking_id = 'booking-uuid-here';

COMMIT;
```
