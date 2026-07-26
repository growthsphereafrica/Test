# BUSINESS PADI — Laravel 12 Backend Architecture

> **Product:** Business Padi (Chatty Kasa Expenses)  
> **Frontend:** Flutter (Android, iOS, Web)  
> **Backend:** Laravel 12 + PostgreSQL 16  
> **Status:** Architecture Design — Pre-Implementation  

---

## 1. SYSTEM OVERVIEW

Business Padi is a bilingual (Twi/English) voice-first expense tracker for Ghanaian micro-businesses. Users record sales and costs via voice or typed input, manage inventory, generate receipts, share referrals, and optionally subscribe to a paid plan that includes pension & insurance contributions.

### Core Domains

| Domain | Description |
|--------|-------------|
| **Auth** | Phone-based authentication (phone = password), session management |
| **Transactions** | Sales & cost recording with categories, voice/manual sources |
| **Inventory** | Stock items, stock in/out moves, on-hand balance |
| **Subscriptions** | Free/Paid tiers, 3-month trial, billing cycles, payment |
| **Pension** | Monthly contribution tracking for paid users |
| **Notifications** | In-app notifications (info, warning, payment, reminder) |
| **Referrals** | Referral codes, tracking, share links |
| **Profiles** | User profiles (phone, MoMo, language preference) |
| **Voice/NLP** | GhanaNLP integration (TTS, ASR, Translation) |
| **Media (Dwomu)** | Image/video uploads for receipts or profile |
| **Admin** | Role-based admin access, data export (CSV/Excel) |

---

## 2. FOLDER STRUCTURE

```
business-padi-api/
├── app/
│   ├── Console/
│   │   └── Commands/
│   │       ├── SendScheduledNotifications.php
│   │       ├── AccumulatePensionContributions.php
│   │       ├── ExpireTrials.php
│   │       └── GenerateReferralCodes.php
│   ├── Exceptions/
│   │   ├── Handler.php
│   │   └── ApiException.php
│   ├── Http/
│   │   ├── Controllers/
│   │   │   └── Api/
│   │   │       ├── V1/
│   │   │       │   ├── AuthController.php
│   │   │       │   ├── ProfileController.php
│   │   │       │   ├── TransactionController.php
│   │   │       │   ├── InventoryController.php
│   │   │       │   ├── StockMoveController.php
│   │   │       │   ├── SubscriptionController.php
│   │   │       │   ├── PensionController.php
│   │   │       │   ├── NotificationController.php
│   │   │       │   ├── ReferralController.php
│   │   │       │   ├── NlpController.php
│   │   │       │   ├── MediaController.php
│   │   │       │   └── AdminController.php
│   │   │       └── Controller.php
│   │   ├── Middleware/
│   │   │   ├── EnsureApiKey.php
│   │   │   ├── EnsureAdmin.php
│   │   │   ├── LogApiRequest.php
│   │   │   └── Cors.php
│   │   ├── Requests/
│   │   │   ├── Auth/
│   │   │   │   ├── PhoneSignupRequest.php
│   │   │   │   └── PhoneSigninRequest.php
│   │   │   ├── Transaction/
│   │   │   │   ├── StoreTransactionRequest.php
│   │   │   │   └── BulkStoreTransactionRequest.php
│   │   │   ├── Inventory/
│   │   │   │   ├── UpsertItemRequest.php
│   │   │   │   └── StoreStockMoveRequest.php
│   │   │   ├── Subscription/
│   │   │   │   ├── UpdatePlanRequest.php
│   │   │   │   └── UpdateBillingCycleRequest.php
│   │   │   ├── Profile/
│   │   │   │   └── UpdateProfileRequest.php
│   │   │   ├── Nlp/
│   │   │   │   ├── TtsRequest.php
│   │   │   │   ├── TranslateRequest.php
│   │   │   │   └── AsrRequest.php
│   │   │   └── Admin/
│   │   │       ├── ExportTransactionsRequest.php
│   │   │       └── AssignRoleRequest.php
│   │   └── Resources/
│   │       ├── TransactionResource.php
│   │       ├── TransactionCollection.php
│   │       ├── InventoryItemResource.php
│   │       ├── ProfileResource.php
│   │       ├── NotificationResource.php
│   │       ├── SubscriptionResource.php
│   │       ├── ReferralStatsResource.php
│   │       └── UserResource.php
│   ├── Models/
│   │   ├── User.php
│   │   ├── Profile.php
│   │   ├── Transaction.php
│   │   ├── InventoryItem.php
│   │   ├── StockMove.php
│   │   ├── Subscription.php
│   │   ├── PensionContribution.php
│   │   ├── Notification.php
│   │   ├── Referral.php
│   │   ├── UserRole.php
│   │   └── Media.php
│   ├── Observers/
│   │   ├── UserObserver.php
│   │   └── TransactionObserver.php
│   ├── Policies/
│   │   ├── TransactionPolicy.php
│   │   ├── InventoryPolicy.php
│   │   └── ProfilePolicy.php
│   ├── Services/
│   │   ├── GhanaNlpService.php
│   │   ├── NotificationService.php
│   │   ├── ReferralService.php
│   │   ├── SubscriptionService.php
│   │   ├── PensionService.php
│   │   └── SmsService.php
│   ├── Enums/
│   │   ├── TransactionType.php
│   │   ├── TxCategory.php
│   │   ├── SubscriptionPlan.php
│   │   ├── BillingCycle.php
│   │   ├── NotificationType.php
│   │   ├── AppRole.php
│   │   ├── UserRole.php
│   │   └── PaymentStatus.php
│   └── Traits/
│       ├── HasUuid.php
│       ├── ApiResponse.php
│       └── Auditable.php
├── config/
│   ├── app.php
│   ├── auth.php
│   ├── ghannanlp.php
│   ├── sms.php
│   ├── payment.php
│   └── media.php
├── database/
│   ├── migrations/
│   │   ├── 0001_01_01_000001_create_users_table.php
│   │   ├── 0001_01_01_000002_create_profiles_table.php
│   │   ├── 0001_01_01_000003_create_user_roles_table.php
│   │   ├── 0001_01_01_000004_create_transactions_table.php
│   │   ├── 0001_01_01_000005_create_inventory_items_table.php
│   │   ├── 0001_01_01_000006_create_stock_moves_table.php
│   │   ├── 0001_01_01_000007_create_subscriptions_table.php
│   │   ├── 0001_01_01_000008_create_pension_contributions_table.php
│   │   ├── 0001_01_01_000009_create_notifications_table.php
│   │   ├── 0001_01_01_000010_create_referrals_table.php
│   │   └── 0001_01_01_000011_create_media_table.php
│   ├── seeders/
│   │   ├── DatabaseSeeder.php
│   │   ├── RoleSeeder.php
│   │   └── AdminSeeder.php
│   └── factories/
│       ├── UserFactory.php
│       ├── TransactionFactory.php
│       └── InventoryItemFactory.php
├── routes/
│   ├── api.php
│   ├── console.php
│   └── web.php
├── tests/
│   ├── Feature/
│   │   ├── Auth/
│   │   ├── Transactions/
│   │   ├── Inventory/
│   │   ├── Subscriptions/
│   │   └── Admin/
│   └── Unit/
│       ├── Services/
│       └── Models/
├── storage/
│   └── app/
│       └── private/
│           └── media/
├── .env
├── composer.json
├── artisan
└── README.md
```

---

## 3. DATABASE SCHEMA

### 3.1 users

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK, gen_random_uuid() |
| phone | varchar(20) | UNIQUE, NOT NULL |
| email | varchar(255) | Nullable (generated: `{phone}@businesspadi.com`) |
| password | varchar(255) | Hashed — for phone auth, equals the phone digits |
| name | varchar(255) | Nullable |
| email_verified_at | timestamp | Nullable |
| remember_token | varchar(100) | Nullable |
| created_at | timestamp | |
| updated_at | timestamp | |

**Indexes:** `phone` (unique), `email` (unique, nullable)

### 3.2 profiles

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, UNIQUE |
| phone | varchar(20) | Nullable, user's business phone |
| momo | varchar(20) | Nullable, MoMo number |
| referral_code | varchar(20) | UNIQUE, nullable, auto-generated |
| user_code | varchar(20) | UNIQUE, NOT NULL, sequential (100001+) |
| language_pref | enum('twi','en','both') | Default: 'both' |
| sound_enabled | boolean | Default: true |
| speaker_gender | enum('female','male') | Default: 'female' |
| speech_rate | decimal(3,1) | Default: 1.0, range 0.5-2.0 |
| speech_pitch | decimal(3,1) | Default: 1.0, range 0.5-2.0 |
| avatar_url | varchar(500) | Nullable |
| created_at | timestamp | |
| updated_at | timestamp | |

**Indexes:** `user_id` (unique), `referral_code` (unique, nullable), `user_code` (unique)

**Sequence:** `user_code_seq` START 100001

### 3.3 user_roles

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id |
| role | enum('admin','user') | NOT NULL |
| created_at | timestamp | |

**Indexes:** `user_id_role` (unique composite)

### 3.4 transactions

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, ON DELETE CASCADE |
| type | enum('sale','cost') | NOT NULL |
| amount | decimal(12,2) | NOT NULL |
| description | text | Nullable |
| category | enum('food','logistics','rent','utilities','inventory','other') | Default: 'other' |
| source | enum('voice','manual') | Default: 'manual' |
| raw_text | text | Nullable, original voice/type text |
| created_at | timestamp | |

**Indexes:** `user_id_created_at` (composite DESC)

### 3.5 inventory_items

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, ON DELETE CASCADE |
| name | varchar(255) | NOT NULL |
| unit | varchar(50) | Default: 'pcs' |
| cost_per_unit | decimal(12,2) | Nullable |
| created_at | timestamp | |

**Indexes:** `user_id_name` (composite, unique per user)

### 3.6 stock_moves

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, ON DELETE CASCADE |
| item_id | uuid | FK → inventory_items.id, ON DELETE CASCADE |
| qty_delta | decimal(12,2) | NOT NULL (+in / -out) |
| created_at | timestamp | |

**Indexes:** `user_id_item_id` (composite)

### 3.7 subscriptions

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, UNIQUE, ON DELETE CASCADE |
| plan | enum('free','paid') | Default: 'free' |
| billing_cycle | enum('monthly','yearly') | Default: 'monthly' |
| trial_started_at | timestamp | NOT NULL, default now() |
| paid_at | timestamp | Nullable |
| price_monthly | decimal(12,2) | Default: 200.00 (GHS) |
| price_yearly | decimal(12,2) | Default: 2000.00 (GHS) |
| payment_reference | varchar(255) | Nullable, external payment ID |
| next_billing_date | date | Nullable |
| created_at | timestamp | |
| updated_at | timestamp | |

**Business Rule:** 3-month free trial from `trial_started_at`.

### 3.8 pension_contributions

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, ON DELETE CASCADE |
| amount | decimal(12,2) | Default: 500.00 (GHS) |
| month_year | varchar(7) | Format: 'YYYY-MM' |
| created_at | timestamp | |

**Indexes:** `user_id_month_year` (unique composite)

**Business Rule:** Only paid users auto-accumulate. Amount = 500 GHS/month.

### 3.9 notifications

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, ON DELETE CASCADE |
| title | varchar(500) | NOT NULL |
| body | text | NOT NULL |
| type | enum('info','warning','payment','reminder') | Default: 'info' |
| read | boolean | Default: false |
| metadata | json | Nullable, extra data |
| created_at | timestamp | |

**Indexes:** `user_id_created_at` (composite DESC)

### 3.10 referrals

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| referrer_user_id | uuid | FK → users.id, Nullable |
| referred_user_id | uuid | FK → users.id, UNIQUE |
| referral_code | varchar(20) | NOT NULL |
| created_at | timestamp | |

**Indexes:** `referrer_user_id` (for lookup), `referred_user_id` (unique)

### 3.11 media

| Column | Type | Notes |
|--------|------|-------|
| id | uuid | PK |
| user_id | uuid | FK → users.id, ON DELETE CASCADE |
| name | varchar(255) | Default: 'Untitled' |
| path | varchar(500) | Storage path |
| mime_type | varchar(100) | e.g., image/jpeg, video/mp4 |
| size | integer | Bytes |
| kind | enum('image','video') | NOT NULL |
| created_at | timestamp | |

---

## 4. USER ROLES & PERMISSIONS

### Roles

| Role | Description |
|------|-------------|
| `admin` | Full system access — can view all users' data, export, manage roles |
| `user` | Standard user — CRUD own data only |

### Permission Matrix

| Action | user | admin |
|--------|------|-------|
| View own transactions | ✅ | ✅ |
| Create transactions | ✅ | ✅ |
| Delete own transactions | ✅ | ✅ |
| View all transactions | ❌ | ✅ |
| View own inventory | ✅ | ✅ |
| View all inventory | ❌ | ✅ |
| Export all data (CSV/Excel) | ❌ | ✅ |
| Manage user roles | ❌ | ✅ |
| View all profiles | ❌ | ✅ |
| Manage subscriptions | Own only | ✅ |
| Insert notifications | ❌ | ✅ (via system) |

### Authorization Strategy

- Laravel Policies for resource-level authorization
- `EnsureAdmin` middleware for admin-only routes
- Row-level scoping: every query scoped to `auth:id` unless admin
- UUIDs used as PKs to prevent enumeration

---

## 5. AUTHENTICATION STRATEGY

### Flow: Phone-Based Auth

```
Flutter App                         Laravel API
    |                                    |
    |--- POST /auth/signup ------------->|  { phone, referral_code? }
    |                                    |
    |    1. Validate phone format        |
    |    2. Generate email from phone    |
    |    3. Create user (Hash(phone))    |
    |    4. Create profile + sub         |
    |    5. Track referral if code       |
    |    6. Return JWT tokens            |
    |<-- 200 { access, refresh } --------|
    |                                    |
    |--- POST /auth/signin ------------->|  { phone }
    |                                    |
    |    1. Find user by phone           |
    |    2. Verify password (phone)      |
    |    3. Return JWT tokens            |
    |<-- 200 { access, refresh } --------|
```

### Token Strategy: Laravel Sanctum (SPA + API)

- **Access Token:** 15-minute expiry, scoped
- **Refresh Token:** 30-day expiry, stored server-side
- **Token Guard:** `sanctum` guard for API tokens
- **Device Support:** Multi-device sessions

### Auth Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/auth/signup` | Phone signup (optional referral code) |
| POST | `/api/v1/auth/signin` | Phone sign-in |
| POST | `/api/v1/auth/refresh` | Refresh access token |
| POST | `/api/v1/auth/logout` | Invalidate current token |
| GET | `/api/v1/auth/me` | Get authenticated user |

### Password Policy

- Phone number = password (digits only, 9+ digits)
- Stored as bcrypt hash
- No password reset needed (phone is the credential)

---

## 6. API ARCHITECTURE

### Base URL

```
https://api.businesspadi.com/api/v1/
```

### Versioning

- URL-based: `/api/v1/...`
- Future versions: `/api/v2/...`

### Response Format (Standard JSON)

```json
// Success
{
  "success": true,
  "data": { ... },
  "meta": {
    "current_page": 1,
    "per_page": 25,
    "total": 150
  }
}

// Error
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The given data was invalid.",
    "details": {
      "amount": ["The amount field is required."]
    }
  }
}
```

### Full Endpoint Map

#### Auth

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/auth/signup` | No | Phone registration |
| POST | `/auth/signin` | No | Phone login |
| POST | `/auth/refresh` | No | Refresh token |
| POST | `/auth/logout` | Yes | Logout |
| GET | `/auth/me` | Yes | Current user |

#### Profile

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/profile` | Yes | Get own profile |
| PUT | `/profile` | Yes | Update profile fields |
| PUT | `/profile/sound` | Yes | Update sound preferences |
| POST | `/profile/avatar` | Yes | Upload avatar |

#### Transactions

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/transactions` | Yes | List own (paginated, filterable) |
| POST | `/transactions` | Yes | Create one transaction |
| POST | `/transactions/bulk` | Yes | Create multiple transactions |
| GET | `/transactions/{id}` | Yes | Get single transaction |
| DELETE | `/transactions/{id}` | Yes | Delete transaction |
| GET | `/transactions/summary` | Yes | Totals for period |
| GET | `/transactions/daily` | Yes | Today's transactions |

**Query Params:** `?type=sale&category=food&from=2026-01-01&to=2026-07-31&period=month|year|all`

#### Inventory

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/inventory` | Yes | List items with stock balance |
| POST | `/inventory` | Yes | Create or upsert item |
| PUT | `/inventory/{id}` | Yes | Update item |
| DELETE | `/inventory/{id}` | Yes | Delete item + cascade moves |
| GET | `/inventory/{id}/moves` | Yes | Stock move history |
| POST | `/inventory/moves` | Yes | Record stock in/out |
| GET | `/inventory/totals` | Yes | Total value & item count |

#### Subscriptions

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/subscription` | Yes | Get current subscription |
| PUT | `/subscription/plan` | Yes | Upgrade/downgrade |
| PUT | `/subscription/billing` | Yes | Change billing cycle |
| GET | `/subscription/trial` | Yes | Trial status & days remaining |

#### Pension

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/pension` | Yes | Get contribution summary |
| GET | `/pension/contributions` | Yes | List all contributions |
| POST | `/pension/ensure-month` | Yes | Ensure current month exists |

#### Notifications

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/notifications` | Yes | List (paginated, last 50) |
| GET | `/notifications/unread-count` | Yes | Unread badge count |
| PUT | `/notifications/{id}/read` | Yes | Mark one as read |
| PUT | `/notifications/read-all` | Yes | Mark all as read |

#### Referrals

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/referral/code` | Yes | Get own referral code |
| GET | `/referral/stats` | Yes | Referral count & list |
| GET | `/referral/share-link` | Yes | Full share URL |

#### NLP (Voice Services)

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/nlp/tts` | Yes | Text-to-Speech (returns audio) |
| POST | `/nlp/translate` | Yes | Text translation |
| POST | `/nlp/asr` | Yes | Speech-to-Text (accepts audio) |

#### Media (Dwomu)

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/media/upload` | Yes | Upload image/video |
| GET | `/media` | Yes | List own media |
| DELETE | `/media/{id}` | Yes | Delete media |

#### Admin

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/admin/users` | Admin | List all users with profiles |
| GET | `/admin/transactions` | Admin | All transactions (export) |
| GET | `/admin/inventory` | Admin | All inventory data |
| GET | `/admin/stock-moves` | Admin | All stock moves |
| GET | `/admin/export/transactions` | Admin | CSV/Excel export |
| GET | `/admin/export/inventory` | Admin | CSV/Excel export |
| POST | `/admin/roles` | Admin | Assign role to user |
| GET | `/admin/stats` | Admin | Dashboard metrics |

---

## 7. SECURITY

### Authentication & Authorization

- **Sanctum Tokens** for stateless API auth
- **UUID primary keys** — prevents ID enumeration attacks
- **Row-level scoping** — every query filtered by `auth:id`
- **Policy-based authorization** — Laravel Policies on all resources
- **Admin middleware** — `EnsureAdmin` on all admin routes

### Input Validation

- **Form Request classes** on every endpoint
- **Strict type casting** — all amounts cast to `decimal(12,2)`
- **Max length limits** — phone (20), description (1000), name (255)
- **Regex validation** — phone numbers (`^[+0-9\s-]+$`)

### Rate Limiting

| Endpoint Group | Limit | Window |
|---------------|-------|--------|
| Auth (signup/signin) | 10 req | 1 minute |
| General API | 60 req | 1 minute |
| NLP endpoints | 30 req | 1 minute |
| File uploads | 10 req | 1 minute |
| Admin endpoints | 120 req | 1 minute |

### Other Security Measures

- **HTTPS enforced** — redirect all HTTP to HTTPS
- **CORS** — whitelist only Flutter web origins
- **CSRF** — not needed for API (stateless tokens)
- **XSS protection** — JSON responses only, no HTML rendering
- **SQL injection** — Eloquent/Query Builder parameterized queries
- **File upload validation** — MIME type, max size (10MB images, 50MB video)
- **Sensitive data** — phone numbers masked in logs, passwords never returned
- **API key header** — optional `X-API-Key` for edge function auth

---

## 8. FILE STORAGE

### Strategy: Laravel Storage (S3-compatible)

```
storage/app/
├── private/
│   └── media/
│       └── {user_uuid}/
│           ├── avatars/
│           │   └── {uuid}.jpg
│           ├── receipts/
│           │   └── {uuid}.png
│           └── uploads/
│               └── {uuid}.{ext}
└── public/
    └── receipts/
        └── {uuid}.png   (shared receipt images)
```

### Configuration

```php
// config/media.php
return [
    'disk' => env('MEDIA_DISK', 'local'), // 'local' | 's3' | 'digitalocean'
    'max_image_size' => 10 * 1024 * 1024,  // 10MB
    'max_video_size' => 50 * 1024 * 1024,  // 50MB
    'allowed_image_types' => ['image/jpeg', 'image/png', 'image/webp'],
    'allowed_video_types' => ['video/mp4', 'video/quicktime', 'video/webm'],
    'thumbnail_width' => 300,
];
```

### Production Recommendation

- **DigitalOcean Spaces** or **AWS S3** for production
- **Laravel Flysystem** for abstraction
- **CDN** for shared receipt images (public)
- Presigned URLs for private media access

---

## 9. PAYMENT ARCHITECTURE

### Payment Provider: Paystack (Ghana)

Paystack is recommended for Ghana due to:
- Mobile Money (MTN MoMo, Vodafone Cash, AirtelTigo)
- Card payments
- Bank transfers
- Native GHS support

### Payment Flow

```
Flutter App                       Laravel API                     Paystack
    |                                  |                             |
    |--- PUT /subscription/plan ------>|                             |
    |    { plan: "paid" }             |                             |
    |                                  |--- Initialize Transaction -->|
    |                                  |<-- reference + auth_url ----|
    |<-- 200 { authorization_url } ---|                             |
    |                                  |                             |
    |--- User completes payment ------|--------------------------->|
    |                                  |                             |
    |                                  |<-- Webhook callback --------|
    |                                  |   (POST /webhooks/paystack) |
    |                                  |                             |
    |                                  |--- Verify transaction ----->|
    |                                  |<-- verified! ---------------|
    |                                  |                             |
    |                                  |--- Update subscription ---->|
    |                                  |   plan=paid, paid_at=now    |
    |                                  |                             |
    |--- GET /subscription ----------->|                             |
    |<-- { plan: "paid", paid_at } ---|                             |
```

### Webhook Endpoint

```
POST /webhooks/paystack
```

- Verify Paystack signature
- Process `charge.success` event
- Update subscription: `plan=paid`, `paid_at=now`, `payment_reference=ref`
- Idempotent: check `payment_reference` before processing

### Subscription States

```
FREE ──(trial_active)──> FREE (trial_expired) ──(payment)──> PAID
  ^                                                           |
  └─────────────────(downgrade)───────────────────────────────┘
```

### Pension Auto-Accumulation

- **Trigger:** Scheduled command (`AccumulatePensionContributions`)
- **Frequency:** Daily at midnight (cron)
- **Logic:** For each paid user, ensure current month has a 500 GHS contribution
- **Upsert:** `ON CONFLICT (user_id, month_year) DO NOTHING`

---

## 10. NOTIFICATIONS

### In-App Notifications

All notifications stored in `notifications` table, delivered via:
- **Polling:** Flutter polls `/notifications/unread-count` every 30 seconds
- **Push:** Firebase Cloud Messaging (FCM) for mobile
- **Real-time:** WebSocket (Laravel Reverb) for instant delivery

### Scheduled Notification Types

| Time | Type | Content (Twi / English) |
|------|------|------------------------|
| 9:00 AM | reminder | "Record your costs & sales today" |
| 5:00 PM | reminder | "Record today's remaining transactions" |
| Monday 9 AM (month 2-3) | warning | "Trial ending in X days" |
| Day 60 of trial | payment | "1 month left in trial" |
| 7/3/1 days before billing | payment | "Payment due in X days" |

### Implementation

```php
// App\Console\Commands\SendScheduledNotifications.php
// Runs: every hour via Scheduler

// Checks current UTC hour (Ghana = UTC+0)
// For each user:
//   - 9 AM: morning reminder
//   - 5 PM: evening reminder
//   - Trial phase: weekly warning notices
//   - Payment phase: billing countdown
```

### Push Notifications (FCM)

- Firebase Admin SDK for Laravel
- Token stored in `device_tokens` pivot table
- Title/body in Twi + English
- Payload: `{ type: "reminder", route: "/record" }`

---

## 11. QUEUES & BACKGROUND JOBS

### Queue Driver: Redis (recommended) or Database

### Queued Jobs

| Job | Trigger | Description |
|-----|---------|-------------|
| `SendWelcomeNotification` | User signup | Welcome message |
| `TrackReferral` | User signup with code | Insert referral record |
| `EnsureSubscription` | User signup | Create free subscription |
| `GenerateProfileDefaults` | User signup | Set user_code, referral_code |
| `ProcessStockDeduction` | Sale recorded | Auto-deduct inventory if matched |
| `SendScheduledNotifications` | Cron (hourly) | Batch notification delivery |
| `AccumulatePension` | Cron (daily) | Auto-create pension records |
| `ProcessPaystackWebhook` | Webhook received | Verify & update subscription |
| `ExportDataToCsv` | Admin request | Generate CSV for download |

### Job Architecture

```
┌─────────────────────────────────────────┐
│              LARAVEL QUEUE              │
│                                         │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐│
│  │ Auth    │  │ Payment │  │ Notif   ││
│  │ Jobs    │  │ Jobs    │  │ Jobs    ││
│  └────┬────┘  └────┬────┘  └────┬────┘│
│       │            │            │       │
│       └────────┬───┘────────────┘       │
│                │                        │
│         ┌──────▼──────┐                 │
│         │   Redis     │                 │
│         │   Queue     │                 │
│         └──────┬──────┘                 │
│                │                        │
│         ┌──────▼──────┐                 │
│         │   Worker    │                 │
│         │   Process   │                 │
│         └─────────────┘                 │
└─────────────────────────────────────────┘
```

---

## 12. LOGGING & OBSERVABILITY

### Log Channels

| Channel | Driver | Purpose |
|---------|--------|---------|
| `stack` | multiple | Default combined |
| `daily` | file | Daily rotating (90 days) |
| `api` | file | API request/response logging |
| `payment` | file | Paystack transactions |
| `slack` | slack | Critical errors only |
| `database` | database | Audit trail |

### API Request Logging

```php
// App\Http\Middleware\LogApiRequest.php
// Logs: method, path, user_id, status, duration, ip
// Stores in: api_logs table or daily file
```

### Audit Trail

Every mutation logged with:
- `user_id`
- `action` (created, updated, deleted)
- `model` (Transaction, InventoryItem, etc.)
- `old_values` / `new_values`
- `ip_address` / `user_agent`

### Monitoring

- **Laravel Telescope** (development)
- **Sentry** or **Bugsnag** (production error tracking)
- **Health endpoint:** `GET /api/v1/health` → 200 OK

---

## 13. ERROR HANDLING

### Global Exception Handler

```php
// App\Exceptions\Handler.php

// Returns consistent JSON for all exceptions:
// - 400: BadRequest / ValidationException
// - 401: Unauthenticated
// - 403: Forbidden
// - 404: NotFound
// - 409: Conflict (duplicate referral, etc.)
// - 422: ValidationException (with field errors)
// - 429: TooManyRequests
// - 500: InternalServerError (generic message, log full error)
```

### Custom Exception: ApiException

```php
// Used throughout services for business logic errors:
throw ApiException::notFound('Transaction not found');
throw ApiException::forbidden('Cannot delete another user\'s transaction');
throw ApiException::unprocessable('Insufficient stock');
throw ApiException::conflict('Referral code already exists');
```

### Frontend Handling (Flutter)

```dart
// Flutter intercepts:
// - 401 → redirect to login
// - 429 → show retry timer
// - 500 → show generic error, log to Sentry
// - Validation errors → show field-level messages
```

---

## 14. GHANNALP INTEGRATION

### Service: GhanaNlpService

Wraps three GhanaNLP APIs behind Laravel routes, replacing Supabase Edge Functions:

| API | Laravel Endpoint | Upstream URL |
|-----|-----------------|--------------|
| TTS | `POST /api/v1/nlp/tts` | `https://translation-api.ghananlp.org/tts/v1/tts` |
| Translation | `POST /api/v1/nlp/translate` | `https://translation-api.ghananlp.org/v1/translate` |
| ASR | `POST /api/v1/nlp/asr` | `https://translation-api.ghananlp.org/asr/v1/transcribe` |

### Features

- **Primary/Secondary key fallback** — if primary key fails, try secondary
- **Timeout handling** — 25-second upstream timeout, return fallback signal
- **Quota management** — track usage per key, auto-switch on quota exhaustion
- **Caching** — cache frequent translations (Redis, 1-hour TTL)
- **Audio streaming** — TTS returns audio/wav, streamed directly to Flutter

### Config

```php
// config/ghannanlp.php
return [
    'api_key' => env('GHANANLP_API_KEY'),
    'api_key_secondary' => env('GHANANLP_API_KEY_SECONDARY'),
    'timeout' => 25,
    'base_url' => 'https://translation-api.ghananlp.org',
    'cache_ttl' => 3600,
];
```

---

## 15. ADMIN DASHBOARD ARCHITECTURE

### Admin-Only Endpoints

All under `/api/v1/admin/`, protected by `EnsureAdmin` middleware.

### Features

| Feature | Endpoint | Description |
|---------|----------|-------------|
| User List | `GET /admin/users` | All users with profiles, roles |
| Transaction Export | `GET /admin/export/transactions` | CSV/Excel with filters |
| Inventory Export | `GET /admin/export/inventory` | All items + stock moves |
| Role Management | `POST /admin/roles` | Assign admin/user role |
| System Stats | `GET /admin/stats` | Total users, transactions, revenue |
| Pension Overview | `GET /admin/pension` | All contributions summary |

### Export Implementation

```php
// Uses Laravel Excel (Maatwebsite) for Excel
// Uses League\Csv for CSV streaming
// Returns: downloadable file URL (presigned S3 URL)
// For large datasets: queued job, notify when ready
```

### Admin Dashboard (Future Web)

- Separate Laravel Breeze/Volt admin panel
- Real-time stats via Laravel Reverb WebSocket
- Charts: daily active users, revenue, trial conversions

---

## 16. THIRD-PARTY INTEGRATIONS

| Service | Purpose | Laravel Package |
|---------|---------|----------------|
| **Paystack** | Payments (MoMo, card) | `unicodeveloper/paystack` |
| **GhanaNLP** | TTS, ASR, Translation | Custom `GhanaNlpService` |
| **Firebase** | Push notifications (FCM) | `laravel-notification-channels/fcm` |
| **Twilio / Hubtel** | SMS (OTP, notifications) | Custom `SmsService` |
| **Redis** | Queue, cache, sessions | `predis/predis` |
| **S3 / DigitalOcean Spaces** | File storage | `league/flysystem-s3` |
| **Sentry** | Error tracking | `sentry/sentry-laravel` |
| **Laravel Reverb** | WebSockets (real-time) | `laravel/reverb` |
| **Laravel Telescope** | Debugging (dev) | `laravel/telescope` |

---

## 17. FLUTTER ↔ LARAVEL INTEGRATION NOTES

### Data Sync Strategy

| Data | Strategy |
|------|----------|
| Transactions | Write-through to API, optimistic local cache |
| Inventory | Write-through to API, local cache with TTL |
| Profile | API-first, cached locally |
| Subscription | API-only (never cached) |
| Notifications | FCM push + periodic poll (30s) |
| Voice (NLP) | Direct API calls (streaming for TTS) |

### Flutter Packages to Use

| Package | Purpose |
|---------|---------|
| `dio` | HTTP client with interceptors |
| `riverpod` / `bloc` | State management |
| `hive` | Local cache for offline support |
| `flutter_secure_storage` | Token storage |
| `firebase_messaging` | Push notifications |
| `go_router` | Navigation |
| `speech_to_text` | On-device speech recognition |
| `flutter_tts` | On-device TTS fallback |

### Auth Interceptor (Flutter)

```dart
// Dio interceptor:
// 1. Attach Authorization: Bearer {access_token}
// 2. On 401: attempt refresh token
// 3. On refresh failure: redirect to login
// 4. Log all requests in debug mode
```

---

## 18. RECOMMENDED BUILD MODULES (Execution Order)

### Phase 1: Foundation (Week 1-2)

| # | Module | Effort | Description |
|---|--------|--------|-------------|
| 1 | **Project Setup** | 1 day | Laravel 12 fresh install, PostgreSQL config, Sanctum, folder structure |
| 2 | **Database Schema** | 1 day | All migrations, indexes, foreign keys, UUIDs |
| 3 | **Enums & Types** | 0.5 day | All PHP enums (TransactionType, TxCategory, etc.) |
| 4 | **Models & Relationships** | 1 day | All Eloquent models, casts, relations |
| 5 | **Base API Response Trait** | 0.5 day | `ApiResponse` trait for consistent JSON |
| 6 | **Auth System** | 2 days | Phone signup/signin, Sanctum tokens, refresh, logout |

### Phase 2: Core Business (Week 3-4)

| # | Module | Effort | Description |
|---|--------|--------|-------------|
| 7 | **Profile Management** | 1 day | CRUD profile, sound preferences, user_code |
| 8 | **Transactions CRUD** | 2 days | Full CRUD, bulk create, summary, daily, filters |
| 9 | **Inventory CRUD** | 2 days | Items, upsert, stock moves, balance calculation |
| 10 | **Policies & Authorization** | 1 day | TransactionPolicy, InventoryPolicy, row scoping |

### Phase 3: Business Features (Week 5-6)

| # | Module | Effort | Description |
|---|--------|--------|-------------|
| 11 | **Subscriptions** | 2 days | Plan management, trial logic, billing cycle |
| 12 | **Pension** | 1 day | Contribution tracking, auto-accumulate command |
| 13 | **Notifications** | 2 days | CRUD, unread count, mark read, scheduled sends |
| 14 | **Referrals** | 1 day | Code generation, tracking, stats |

### Phase 4: Integrations (Week 7-8)

| # | Module | Effort | Description |
|---|--------|--------|-------------|
| 15 | **Paystack Payment** | 3 days | Initialize, webhook, verify, subscription update |
| 16 | **GhanaNLP Proxy** | 2 days | TTS, ASR, Translation with key fallback |
| 17 | **Media Upload** | 1 day | Image/video upload, S3 storage, thumbnails |
| 18 | **Push Notifications (FCM)** | 1 day | Token registration, send push on notification |

### Phase 5: Admin & Quality (Week 9-10)

| # | Module | Effort | Description |
|---|--------|--------|-------------|
| 19 | **Admin Endpoints** | 2 days | User list, data export (CSV/Excel), stats |
| 20 | **Scheduled Commands** | 1 day | Notifications cron, pension cron, trial expiry |
| 21 | **Logging & Monitoring** | 1 day | API logging, audit trail, Sentry integration |
| 22 | **Rate Limiting** | 0.5 day | Throttle middleware per endpoint group |
| 23 | **Tests** | 3 days | Feature tests for all modules, unit tests for services |
| 24 | **API Documentation** | 1 day | OpenAPI/Swagger spec or README docs |

### Phase 6: Production (Week 11-12)

| # | Module | Effort | Description |
|---|--------|--------|-------------|
| 25 | **Performance** | 1 day | Query optimization, eager loading, caching |
| 26 | **Security Audit** | 1 day | Pen testing, input sanitization review |
| 27 | **Deployment** | 1 day | Laravel Forge / Railway / DigitalOcean setup |
| 28 | **Flutter Integration** | 3 days | API client, auth flow, offline cache sync |

---

## 19. ENVIRONMENT CONFIGURATION

```env
# Database
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=business_padi
DB_USERNAME=secret
DB_PASSWORD=secret

# Auth
SANCTUM_STATEFUL_DOMAINS=yourapp.com
SESSION_DRIVER=redis

# Payment
PAYSTACK_SECRET_KEY=sk_test_xxx
PAYSTACK_PUBLIC_KEY=pk_test_xxx
PAYSTACK_WEBHOOK_SECRET=whsec_xxx

# GhanaNLP
GHANANLP_API_KEY=xxx
GHANANLP_API_KEY_SECONDARY=xxx

# Firebase (FCM)
FIREBASE_PROJECT_ID=xxx
FIREBASE_CREDENTIALS=path/to/firebase.json

# Storage
MEDIA_DISK=s3
AWS_ACCESS_KEY_ID=xxx
AWS_SECRET_ACCESS_KEY=xxx
AWS_DEFAULT_REGION=us-east-1
AWS_BUCKET=business-padi-media

# Queue
QUEUE_CONNECTION=redis
REDIS_HOST=127.0.0.1

# SMS (Hubtel or Twilio)
SMS_PROVIDER=hubtel
SMS_API_KEY=xxx
SMS_API_SECRET=xxx

# Sentry
SENTRY_DSN=https://xxx@sentry.io/xxx
```

---

## 20. KEY DESIGN DECISIONS

| Decision | Choice | Rationale |
|----------|--------|-----------|
| **UUID PKs** | All tables | Prevents enumeration, safer for distributed systems |
| **Phone as password** | Auth design | Target users (Ghanaian market traders) — simplicity |
| **Paystack** | Payment provider | Best Ghana coverage (MoMo, card, bank) |
| **Sanctum** | Auth tokens | Native Laravel, lightweight, mobile-friendly |
| **PostgreSQL** | Database | JSON support, full-text search, performance |
| **Redis** | Queue + cache | Fast, reliable, supports Laravel Horizon |
| **GhanaNLP proxy** | Voice services | Key fallback, timeout handling, quota management |
| **S3-compatible** | File storage | Scalable, CDN-ready for receipt images |
| **Form Requests** | Validation | Reusable, testable, clean controllers |
| **API Resources** | Response shaping | Consistent JSON, hides internal IDs |
| **Observer pattern** | Side effects | Auto-create profile/subscription on user signup |
| **Service classes** | Business logic | Decouple from controllers, testable |

---

*This document is the complete backend architecture for Business Padi. All modules listed in Section 18 will be implemented sequentially following this specification.*
