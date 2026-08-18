-- =============================================================================
-- Sallah-Ha (صلّحها) Production Database Schema
-- Platform: PostgreSQL 15+ with PostGIS Extension
-- Description: Complete schema for Sudan Home Maintenance & Skilled Trades Platform
-- =============================================================================

-- Enable PostGIS and UUID Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- -----------------------------------------------------------------------------
-- ENUMS
-- -----------------------------------------------------------------------------

CREATE TYPE user_role AS ENUM ('CUSTOMER', 'TECHNICIAN', 'B2B_CLIENT', 'ADMIN', 'DISPATCHER');
CREATE TYPE user_status AS ENUM ('PENDING_VERIFICATION', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED');
CREATE TYPE tech_vetting_status AS ENUM ('REGISTERED', 'DOCUMENTS_SUBMITTED', 'UNDER_REVIEW', 'APPROVED', 'REJECTED');
CREATE TYPE service_category_type AS ENUM ('PLUMBING', 'ELECTRICAL', 'HVAC_AC', 'APPLIANCE_REPAIR', 'CARPENTRY', 'GENERAL_MAINTENANCE');
CREATE TYPE booking_status AS ENUM (
    'REQUEST_SUBMITTED',
    'TECHNICIAN_ASSIGNED',
    'EN_ROUTE',
    'IN_PROGRESS',
    'WAITING_PARTS',
    'COMPLETED',
    'CANCELLED_BY_USER',
    'CANCELLED_BY_TECH',
    'DISPUTED'
);
CREATE TYPE payment_method AS ENUM ('BANKAK', 'OCASH', 'FAWRY', 'DIRECT_CARD', 'COD', 'WALLET');
CREATE TYPE payment_status AS ENUM ('PENDING', 'HELD_IN_ESCROW', 'RELEASED_TO_TECH', 'REFUNDED_TO_USER', 'FAILED');
CREATE TYPE media_type AS ENUM ('VOICE_NOTE', 'IMAGE', 'SHORT_VIDEO', 'DOCUMENT');
CREATE TYPE warranty_status AS ENUM ('IN_WARRANTY', 'CLAIMED', 'EXPIRED', 'VOIDED');

-- -----------------------------------------------------------------------------
-- 1. USERS & PROFILES
-- -----------------------------------------------------------------------------

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    phone_number VARCHAR(20) UNIQUE NOT NULL, -- e.g., +249912345678
    email VARCHAR(255) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    role user_role NOT NULL DEFAULT 'CUSTOMER',
    status user_status NOT NULL DEFAULT 'PENDING_VERIFICATION',
    preferred_language VARCHAR(10) NOT NULL DEFAULT 'ar_SD', -- ar_SD, ar, en
    default_address_id UUID,
    avatar_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_locations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    label VARCHAR(50) NOT NULL, -- Home, Office, Parents
    state VARCHAR(100) NOT NULL, -- Khartoum, Red Sea, Gezira
    city_district VARCHAR(100) NOT NULL, -- Amarat, Riyadh, Hai Al-Matar
    street_landmark TEXT,
    coordinates GEOGRAPHY(Point, 4326) NOT NULL, -- PostGIS Point (Lng, Lat)
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Foreign key reference for default_address_id
ALTER TABLE users ADD CONSTRAINT fk_default_address
    FOREIGN KEY (default_address_id) REFERENCES user_locations(id) ON DELETE SET NULL;

-- -----------------------------------------------------------------------------
-- 2. TECHNICIAN PROFILES & VETTING
-- -----------------------------------------------------------------------------

CREATE TABLE technician_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    vetting_status tech_vetting_status NOT NULL DEFAULT 'REGISTERED',
    years_experience INT DEFAULT 0,
    is_online BOOLEAN DEFAULT FALSE,
    current_location GEOGRAPHY(Point, 4326),
    last_location_update TIMESTAMPTZ,
    rating_avg NUMERIC(3, 2) DEFAULT 5.00,
    total_ratings_count INT DEFAULT 0,
    total_jobs_completed INT DEFAULT 0,
    commission_rate NUMERIC(5, 2) NOT NULL DEFAULT 15.00, -- e.g., 15.00%
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE technician_vetting_documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    technician_id UUID NOT NULL REFERENCES technician_profiles(id) ON DELETE CASCADE,
    national_id_number VARCHAR(50) NOT NULL,
    national_id_front_url TEXT NOT NULL,
    national_id_back_url TEXT NOT NULL,
    police_clearance_fish_url TEXT NOT NULL, -- كشف الفيش
    residential_guarantee_url TEXT NOT NULL, -- ضامن سكن / كفالة
    verified_by_admin_id UUID REFERENCES users(id),
    verification_notes TEXT,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- 3. SERVICES & CATEGORIES
-- -----------------------------------------------------------------------------

CREATE TABLE service_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_code service_category_type UNIQUE NOT NULL,
    name_ar VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    icon_url TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    display_order INT DEFAULT 0
);

CREATE TABLE services (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID NOT NULL REFERENCES service_categories(id) ON DELETE CASCADE,
    service_code VARCHAR(50) UNIQUE NOT NULL, -- PLUMB_LEAK_01
    title_ar VARCHAR(150) NOT NULL,
    title_en VARCHAR(150) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    base_price_sdg NUMERIC(12, 2) NOT NULL, -- Base inspection/repair price in SDG
    emergency_surcharge_sdg NUMERIC(12, 2) DEFAULT 0.00,
    estimated_duration_minutes INT DEFAULT 60,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE technician_skills (
    technician_id UUID NOT NULL REFERENCES technician_profiles(id) ON DELETE CASCADE,
    service_id UUID NOT NULL REFERENCES services(id) ON DELETE CASCADE,
    PRIMARY KEY (technician_id, service_id)
);

-- -----------------------------------------------------------------------------
-- 4. BOOKINGS & MULTI-MODAL ISSUE MEDIA
-- -----------------------------------------------------------------------------

CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_number VARCHAR(20) UNIQUE NOT NULL, -- e.g. SH-202607-00012
    customer_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    technician_id UUID REFERENCES technician_profiles(id) ON DELETE SET NULL,
    service_id UUID NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
    status booking_status NOT NULL DEFAULT 'REQUEST_SUBMITTED',

    -- Location & Delivery details
    location_id UUID REFERENCES user_locations(id),
    service_coordinates GEOGRAPHY(Point, 4326) NOT NULL,
    district_name VARCHAR(100) NOT NULL,

    -- Schedule
    is_emergency BOOLEAN DEFAULT FALSE,
    scheduled_time TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,

    -- Description & Multi-modal
    text_description TEXT,

    -- Pricing & Financial Snapshot
    estimated_amount_sdg NUMERIC(12, 2) NOT NULL,
    final_amount_sdg NUMERIC(12, 2),
    commission_amount_sdg NUMERIC(12, 2),
    payment_method payment_method NOT NULL DEFAULT 'COD',
    payment_status payment_status NOT NULL DEFAULT 'PENDING',

    -- Timestamps state machine
    accepted_at TIMESTAMPTZ,
    en_route_at TIMESTAMPTZ,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    cancellation_reason TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE booking_media (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    media_type media_type NOT NULL,
    media_url TEXT NOT NULL,
    duration_seconds INT, -- For Voice notes or short videos
    file_size_bytes INT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- 5. ESCROW, WALLET & FINANCIAL TRANSACTIONS
-- -----------------------------------------------------------------------------

CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    balance_sdg NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    locked_balance_sdg NUMERIC(12, 2) NOT NULL DEFAULT 0.00, -- For COD platform fee locks
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE payment_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES bookings(id) ON DELETE SET NULL,
    wallet_id UUID REFERENCES wallets(id) ON DELETE SET NULL,
    gateway_reference VARCHAR(100), -- Bankak transaction ID or Ocash ref
    amount_sdg NUMERIC(12, 2) NOT NULL,
    payment_method payment_method NOT NULL,
    status payment_status NOT NULL DEFAULT 'PENDING',
    is_escrow BOOLEAN DEFAULT TRUE,
    escrow_released_at TIMESTAMPTZ,
    transaction_metadata JSONB, -- Stores gateway callbacks/proof screenshots
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- 6. TRUST, RATINGS & WARRANTY
-- -----------------------------------------------------------------------------

CREATE TABLE service_warranties (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID UNIQUE NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    status warranty_status NOT NULL DEFAULT 'IN_WARRANTY',
    start_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    end_date TIMESTAMPTZ NOT NULL, -- start_date + 7 days
    claim_reason TEXT,
    claimed_at TIMESTAMPTZ,
    reinspection_booking_id UUID REFERENCES bookings(id)
);

CREATE TABLE reviews_ratings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID UNIQUE NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    customer_id UUID NOT NULL REFERENCES users(id),
    technician_id UUID NOT NULL REFERENCES technician_profiles(id),

    -- Ratings (1 to 5)
    customer_rating_quality INT CHECK (customer_rating_quality BETWEEN 1 AND 5),
    customer_rating_punctuality INT CHECK (customer_rating_punctuality BETWEEN 1 AND 5),
    customer_comment TEXT,

    tech_rating_customer INT CHECK (tech_rating_customer BETWEEN 1 AND 5),
    tech_comment TEXT,

    is_flagged BOOLEAN DEFAULT FALSE,
    flag_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- SPATIAL & PERFORMANCE INDEXES
-- -----------------------------------------------------------------------------

-- Spatial PostGIS GIST Indexes
CREATE INDEX idx_user_locations_coords ON user_locations USING GIST (coordinates);
CREATE INDEX idx_tech_profiles_location ON technician_profiles USING GIST (current_location);
CREATE INDEX idx_bookings_coords ON bookings USING GIST (service_coordinates);

-- Core Query B-Tree Indexes
CREATE INDEX idx_users_phone ON users(phone_number);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_customer ON bookings(customer_id);
CREATE INDEX idx_bookings_technician ON bookings(technician_id);
CREATE INDEX idx_bookings_payment_status ON bookings(payment_status);
CREATE INDEX idx_transactions_booking ON payment_transactions(booking_id);
CREATE INDEX idx_warranties_status ON service_warranties(status);
