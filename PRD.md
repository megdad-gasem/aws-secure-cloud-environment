# Product Requirement Document (PRD): "Sallah-Ha" Web Platform

A Comprehensive Execution Plan & PRD for a Web-Based Home Maintenance & On-Demand Services Platform in Sudan.

---

## 1. Executive Summary & Vision

* **Project Name:** Sallah-Ha (صلّحها)
* **Vision:** Transform the home maintenance and skilled trades sector in Sudan from an informal, word-of-mouth market into a secure, reliable, and digitized web platform connecting homeowners and businesses with verified professionals via any browser without requiring app store installation.
* **Target Market:** Sudan (Khartoum, Port Sudan, and key state capitals).

---

## 2. Target User Personas

1. **Homeowners & Businesses (B2C & B2B Web App):**
   * Access via mobile or desktop browsers for fast booking, transparent pricing, and post-service guarantees.
2. **Technicians & Skilled Workers (Technician Web Portal / PWA):**
   * Plumbers, electricians, HVAC specialists, and appliance repairmen managing job requests and earnings through a lightweight, offline-capable Progressive Web App.
3. **Platform Administrators (Admin Dashboard):**
   * Web-based management portal for order dispatches, financial settlements, dispute resolutions, and quality control.

---

## 3. Key Features & Functional Requirements

### A. Smart Web Booking & Scheduling System
* **Multi-Modal Issue Reporting:** Native HTML5 audio recorder for voice notes, drag-and-drop file upload for photos/videos, and text input fields.
* **Browser Geolocation & District Picker:** HTML5 Geolocation API with fallback manual Neighborhood/District dropdown selector for local map inaccuracies.
* **Real-Time Web Tracking:** WebSockets-based order status pipeline (`Request Submitted` $\rightarrow$ `Technician Accepted` $\rightarrow$ `En Route` $\rightarrow$ `In Progress` $\rightarrow$ `Completed`) with Web Push Notifications and SMS alerts.

### B. Local Financial Integration (Sudan Ecosystem)
* **Local Payment Gateways:** Direct API integration with Sudanese payment options (Bankak, Ocash, Fawry, and direct card transfers).
* **Cash on Delivery (COD) Support:** Supported via a technician web-wallet deduction system to guarantee platform commissions.
* **Escrow Mechanism:** Service payments held securely and released upon online customer job completion confirmation.
* **In-App Web Wallet:** Web-accessible wallet for refunds, credits, and instant checkout.

### C. Trust, Safety & Quality Assurance
* **Technician Onboarding Portal:** Web submission form for National ID, Police Clearance (Fish), and local residential guarantees.
* **7-Day Guarantee:** Standard 7-day service warranty managed and tracked through customer account order history.
* **Two-Way Rating System:** Web-based mutual feedback with automated system flags for low ratings or safety violations.

### D. Local Market Adaptations
* **Responsive RTL/LTR Layouts:** Native Tailwind CSS / HTML5 responsive layout for Mobile Browsers, Tablets, and Desktops with full support for Sudanese Arabic and English.
* **Progressive Web App (PWA) & Low-Bandwidth Optimizations:** Service Worker caching for offline-first capabilities in poor connectivity zones, fast DOM rendering, and ultra-lightweight assets.

---

## 4. Recommended Technical Architecture (100% Web Native)

* **Web Frontend:** Next.js (React) or Vue.js / Nuxt (Optimized for Server-Side Rendering, fast load times, and PWA integration).
* **Styling & UI:** Tailwind CSS + Shadcn UI (Ultra-lightweight, native RTL support).
* **Backend API:** Node.js (Express / NestJS) or Python (FastAPI).
* **Database:** PostgreSQL + PostGIS (For spatial queries and location filtering).
* **Caching & Real-Time Layer:** Redis + WebSockets (Socket.io for instant order updates).

---

## 5. Monetization Strategy

* **Transaction Commission:** 10% – 15% fee deducted per completed service order.
* **B2B Contracts:** Subscription plans for residential complexes, offices, and commercial hubs managed via a dedicated B2B Web Portal.
* **Emergency Request Surcharges:** Convenience fees for off-hours or urgent service calls.

---

## 6. Execution Roadmap (MVP)

* **Phase 1 (Months 1–2):** UI/UX Responsive Web Design (Figma), Database Schema Setup, and Next.js Foundation.
* **Phase 2 (Months 3–4):** Core Web Platform & PWA Implementation, Bankak/Ocash Payment Integration, Booking Pipeline.
* **Phase 3 (Month 5):** Beta Launch with 50 vetted technicians using the Web Portal in a targeted geographical zone.
* **Phase 4 (Month 6+):** Full Commercial Web Launch, B2B Module Expansion, and Regional Scaling.
