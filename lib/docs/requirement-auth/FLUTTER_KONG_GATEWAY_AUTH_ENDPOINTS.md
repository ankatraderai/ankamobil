# 📱 Flutter Kong Gateway - Auth & Delivery Endpoints

**Version:** 3.0 - PASSKEY AUTHENTICATION
**Date:** 2026-01-15
**Status:** ✅ PRODUCTION READY
**Kong Gateway:** `http://localhost:10000`

---

## 🆕 What's New in v3.0

- **Passkey Authentication (WebAuthn/FIDO2)** - Passwordless login with Face ID/Touch ID
- **PIN Backup Authentication** - 6-8 digit backup for passkey users
- **Magic Link Recovery** - Email-based account recovery
- **Backup Codes** - One-time use codes for emergencies

> 📚 **IMPORTANT:** For complete Passkey implementation guide, see:
> **[FLUTTER_PASSKEY_AUTHENTICATION.md](./FLUTTER_PASSKEY_AUTHENTICATION.md)**

---

## 📋 Table of Contents

1. [Authentication Methods Overview](#authentication-methods-overview)
2. [Authentication Flow](#authentication-flow)
3. [Auth Service Endpoints](#auth-service-endpoints)
4. [Passkey Endpoints (NEW)](#passkey-endpoints)
5. [Delivery Service Endpoints](#delivery-service-endpoints)
6. [Required Headers](#required-headers)
7. [Progressive Authentication Levels](#progressive-authentication-levels)
8. [Blockchain Integration](#blockchain-integration-overview)
9. [Error Handling](#error-handling)

---

## 🔐 Authentication Methods Overview

RantiPay supports multiple authentication methods:

| Method | Security | UX | Best For |
|--------|----------|----|---------|
| **Passkey** ⭐ | Highest | Fastest | All users (recommended) |
| Phone + OTP | High | Medium | Users without biometrics |
| Email + Password | Medium | Slow | Legacy support |
| Social OAuth | High | Fast | Quick onboarding |
| PIN (backup) | Medium | Fast | Passkey fallback |

---

## 🔐 Authentication Flow

### Complete User Journey

```
Authentication Methods
├── PRIMARY (Choose One)
│   ├── Passkey (RECOMMENDED)    → Biometric → JWT Tokens
│   ├── Phone + OTP              → SMS/WhatsApp → JWT Tokens
│   ├── Email + Password         → Password → JWT Tokens
│   └── Social OAuth             → Google/TikTok → JWT Tokens
│
├── BACKUP (For Passkey Users)
│   ├── PIN (6-8 digits)         → Fallback authentication
│   ├── Backup Codes             → Emergency access
│   └── Magic Link               → Email recovery
│
└── After Authentication
    ├── Level 1: Basic access
    ├── Level 2: Enhanced (profile complete)
    ├── Level 3: Financial (KYC verified)
    └── Level 4: Enterprise (EDD complete)
```

---

## 🔑 Auth Service Endpoints

**Base URL:** `http://localhost:10000/api/v1`

### 1. Registration Endpoints

#### 1.1 Register with Phone
```http
POST /auth/register/phone
Content-Type: application/json

{
  "phone_number": "+593983606090",
  "accept_terms": true,
  "accept_privacy": true
}
```

**Response:**
```json
{
  "success": true,
  "session_id": "uuid-session-id",
  "expires_in": 300,
  "message": "OTP sent to +593983606090"
}
```

#### 1.2 Verify Phone Registration
```http
POST /auth/register/phone/verify
Content-Type: application/json

{
  "session_id": "uuid-from-previous-step",
  "otp_code": "123456",
  "phone_number": "+593983606090"
}
```

**Response:**
```json
{
  "success": true,
  "user": {
    "id": "user-uuid",
    "phone_number": "+593983606090",
    "level": 1,
    "tenant_id": "tenant-uuid",
    "company_id": "company-uuid"
  },
  "tokens": {
    "access_token": "eyJhbGci...",
    "refresh_token": "eyJhbGci...",
    "expires_in": 900
  }
}
```

#### 1.3 Register with Email
```http
POST /auth/register/email
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "first_name": "John",
  "accept_terms": true,
  "accept_privacy": true
}
```

#### 1.4 Register with Social (OAuth)
```http
POST /auth/register/social
Content-Type: application/json

{
  "provider": "google",
  "id_token": "google-id-token",
  "accept_terms": true,
  "accept_privacy": true
}
```

---

### 2. Login Endpoints

#### 2.1 Login with Phone
```http
POST /auth/login/phone
Content-Type: application/json

{
  "phone_number": "+593983606090"
}
```

**Response:**
```json
{
  "success": true,
  "session_id": "uuid-session-id",
  "expires_in": 300,
  "message": "OTP sent to +593983606090"
}
```

#### 2.2 Verify Phone Login
```http
POST /auth/login/phone/verify
Content-Type: application/json

{
  "session_id": "uuid-from-previous-step",
  "otp_code": "123456",
  "phone_number": "+593983606090"
}
```

**Response:**
```json
{
  "success": true,
  "user": {
    "id": "user-uuid",
    "phone_number": "+593983606090",
    "email": "user@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "level": 2,
    "profile_progress": 0.75,
    "tenant_id": "tenant-uuid",
    "company_id": "company-uuid"
  },
  "tokens": {
    "access_token": "eyJhbGci...",
    "refresh_token": "eyJhbGci...",
    "expires_in": 900
  }
}
```

#### 2.3 Login with Email
```http
POST /auth/login/email
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePassword123!"
}
```

#### 2.4 Login with Social (OAuth)
```http
POST /auth/login/social
Content-Type: application/json

{
  "provider": "google",
  "id_token": "google-id-token"
}
```

---

### 3. OAuth Endpoints

#### 3.1 Get OAuth Authorization URL
```http
GET /auth/oauth/{provider}/authorize?tenant_id=tenant-uuid
```

**Providers:** `google`, `tiktok`

**Response:**
```json
{
  "authorization_url": "https://accounts.google.com/o/oauth2/v2/auth?client_id=...",
  "state": "secure-random-state",
  "provider": "google"
}
```

#### 3.2 OAuth Native Authentication (Flutter)
```http
POST /auth/oauth/{provider}/native
Content-Type: application/json

{
  "id_token": "google-or-tiktok-id-token",
  "access_token": "optional-access-token",
  "tenant_id": "tenant-uuid"
}
```

**Response:**
```json
{
  "success": true,
  "user": {
    "id": "user-uuid",
    "email": "user@gmail.com",
    "first_name": "John",
    "level": 1,
    "tenant_id": "tenant-uuid"
  },
  "tokens": {
    "access_token": "eyJhbGci...",
    "refresh_token": "eyJhbGci...",
    "expires_in": 900
  },
  "is_new_user": true
}
```

#### 3.3 OAuth Callback (Web)
```http
GET /auth/callback/{provider}?code=auth-code&state=state-value
```

---

### 4. Token Management

#### 4.1 Refresh Access Token
```http
POST /auth/refresh
Content-Type: application/json

{
  "refresh_token": "eyJhbGci..."
}
```

**Response:**
```json
{
  "access_token": "new-eyJhbGci...",
  "refresh_token": "new-refresh-token",
  "expires_in": 900
}
```

#### 4.2 Logout
```http
POST /auth/logout
Authorization: Bearer {access_token}
```

**Response:**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

### 5. Profile Management

#### 5.1 Get User Profile
```http
GET /auth/profile
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "id": "user-uuid",
  "tenant_id": "tenant-uuid",
  "company_id": "company-uuid",
  "phone_number": "+593983606090",
  "email": "user@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "level": 2,
  "profile_progress": 0.75,
  "company_name": "Mi Empresa",
  "industry": "Technology",
  "kyc_status": "pending",
  "is_verified": true,
  "created_at": "2025-10-01T10:00:00Z",
  "updated_at": "2025-10-02T15:30:00Z"
}
```

#### 5.2 Update Profile (Progressive Auth)
```http
PUT /auth/profile
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "first_name": "Juan",
  "last_name": "Pérez",
  "email": "juan@empresa.com",
  "company_name": "Mi Empresa SA",
  "industry": "Technology",
  "address": "Av. 6 de Diciembre, Quito",
  "tax_identification": "1234567890001"
}
```

**Response:**
```json
{
  "success": true,
  "user": {
    "id": "user-uuid",
    "first_name": "Juan",
    "last_name": "Pérez",
    "email": "juan@empresa.com",
    "company_name": "Mi Empresa SA",
    "level": 2,
    "profile_progress": 0.85,
    "tenant_id": "tenant-uuid",
    "company_id": "company-uuid"
  },
  "level_upgraded": false,
  "next_level_requirements": ["government_id", "income_source", "occupation"]
}
```

**⚡ Important:** This endpoint automatically syncs with Tenant and Company services. No additional calls needed.

#### 5.3 Update Financial Profile
```http
PUT /auth/profile/financial
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "full_legal_name": "Juan Carlos Pérez Mendoza",
  "government_id": "1234567890",
  "tax_id": "1234567890001",
  "income_source": "employment",
  "monthly_income": 3000,
  "occupation": "Software Engineer",
  "address": "Av. 6 de Diciembre N34-234, Quito"
}
```

#### 5.4 Data Integrity Diagnostics
```http
GET /auth/profile/diagnose
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "user_id": "user-uuid",
  "issues": [],
  "status": "healthy",
  "checks": {
    "tenant_sync": true,
    "company_sync": true,
    "level_consistency": true
  }
}
```

---

### 6. Social Connections Management

#### 6.1 Link Social Account
```http
POST /auth/profile/link-social
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "provider": "google",
  "id_token": "google-id-token"
}
```

#### 6.2 Unlink Social Account
```http
DELETE /auth/profile/unlink-social/{provider}
Authorization: Bearer {access_token}
```

#### 6.3 Get Social Connections
```http
GET /auth/profile/social-connections
Authorization: Bearer {access_token}
```

**Response:**
```json
{
  "connections": [
    {
      "provider": "google",
      "email": "user@gmail.com",
      "is_primary": true,
      "connected_at": "2025-10-01T10:00:00Z"
    }
  ]
}
```

---

### 7. Progressive Authentication

#### 7.1 Get Profile Completion
```http
GET /auth/progressive/profile-completion
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "current_level": 2,
  "profile_progress": 0.75,
  "completion_percentage": 75,
  "missing_fields": ["government_id", "income_source", "occupation"],
  "completed_fields": ["first_name", "last_name", "email", "phone_number", "company_name"],
  "next_level": 3,
  "can_upgrade": false
}
```

#### 7.2 Get Available Upgrades
```http
GET /auth/progressive/available-upgrades
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "current_level": 2,
  "available_upgrades": [
    {
      "target_level": 3,
      "level_name": "Financial",
      "can_upgrade": false,
      "missing_requirements": ["government_id", "income_source", "occupation"],
      "estimated_time": "5-10 minutes",
      "benefits": ["Higher transaction limits", "Access to credit"]
    }
  ]
}
```

#### 7.3 Get Upgrade Progress
```http
GET /auth/progressive/upgrade-progress
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "current_level": 2,
  "target_level": 3,
  "progress_percentage": 60,
  "completed_steps": ["personal_info", "business_info"],
  "pending_steps": ["financial_info", "kyc_documents"],
  "estimated_completion": "2025-10-03T10:00:00Z"
}
```

#### 7.4 Check Compliance
```http
POST /auth/progressive/check-compliance
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "action": "transfer",
  "amount": 5000,
  "currency": "USD"
}
```

**Response:**
```json
{
  "allowed": true,
  "reason": "User level sufficient",
  "required_level": 3,
  "current_level": 3
}
```

#### 7.5 Initiate Upgrade
```http
POST /auth/progressive/upgrade/initiate
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "target_level": 3
}
```

**Response:**
```json
{
  "session_id": "upgrade-session-uuid",
  "target_level": 3,
  "required_steps": ["financial_info", "kyc_documents"],
  "expires_at": "2025-10-02T20:00:00Z"
}
```

#### 7.6 Get Upgrade Session
```http
GET /auth/progressive/upgrade/{sessionId}
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

#### 7.7 Get Upgrade Session Status
```http
GET /auth/progressive/upgrade/{sessionId}/status
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "session_id": "upgrade-session-uuid",
  "status": "in_progress",
  "target_level": 3,
  "current_step": "kyc_documents",
  "progress_percentage": 75,
  "expires_at": "2025-10-02T20:00:00Z"
}
```

#### 7.8 Process Upgrade Step
```http
POST /auth/progressive/upgrade/{sessionId}/step
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "step": "financial_info",
  "data": {
    "income_source": "employment",
    "monthly_income": 3000,
    "occupation": "Software Engineer"
  }
}
```

#### 7.9 Cancel Upgrade
```http
POST /auth/progressive/upgrade/{sessionId}/cancel
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

#### 7.10 Get Upgrade Prompts
```http
GET /auth/progressive/prompts
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "prompts": [
    {
      "type": "level_upgrade",
      "message": "Complete your profile to unlock higher limits",
      "target_level": 3,
      "priority": "high"
    }
  ]
}
```

#### 7.11 Get Progressive Limits
```http
GET /auth/progressive/limits
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "current_level": 2,
  "limits": {
    "max_transaction_amount": 500,
    "daily_limit": 1000,
    "monthly_limit": 5000,
    "requires_mfa": false
  }
}
```

#### 7.12 Get Unlocked Features
```http
GET /auth/progressive/features/unlocked
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "current_level": 2,
  "unlocked_features": [
    "basic_transfers",
    "marketplace_access",
    "taxi_rides"
  ],
  "locked_features": [
    "international_transfers",
    "credit_products",
    "investment_products"
  ]
}
```

#### 7.13 Upgrade User Level
```http
PUT /auth/profile/upgrade-level
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "target_level": 3
}
```

---

### 8. KYC Endpoints

#### 8.1 Upload KYC Document
```http
POST /auth/kyc/upload-document
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: multipart/form-data

document_type: government_id
document_file: [binary file data]
```

#### 8.2 Verify KYC Document
```http
POST /auth/kyc/verify-document
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "document_id": "doc-uuid"
}
```

#### 8.3 Verify Identity
```http
POST /auth/kyc/verify-identity
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "full_legal_name": "Juan Carlos Pérez",
  "government_id": "1234567890",
  "date_of_birth": "1990-05-15"
}
```

#### 8.4 Get Verification Status
```http
GET /auth/kyc/verification-status/{verificationId}
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "verification_id": "verification-uuid",
  "status": "approved",
  "verified_at": "2025-10-02T12:00:00Z",
  "kyc_level": "enhanced"
}
```

#### 8.5 Perform AML Check
```http
POST /auth/kyc/aml-check
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "full_name": "Juan Pérez",
  "government_id": "1234567890"
}
```

#### 8.6 Get User Risk Score
```http
GET /auth/kyc/risk-score
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "risk_score": "low",
  "score_value": 25,
  "last_updated": "2025-10-02T10:00:00Z",
  "factors": ["verified_identity", "clean_aml_check"]
}
```

---

### 9. KYC Progressive Routes (Temp Session)

#### 9.1 Get KYC Temp Session Information
```http
GET /auth/progressive/kyc/temp-session/information
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

#### 9.2 Create KYC Temp Session
```http
POST /auth/progressive/kyc/temp-session/create
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "session_id": "kyc-session-uuid",
  "expires_at": "2025-10-02T18:00:00Z",
  "required_fields": ["full_legal_name", "government_id", "address"]
}
```

#### 9.3 Update KYC Session Fields
```http
PUT /auth/progressive/kyc/temp-session/fields
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "session_id": "kyc-session-uuid",
  "full_legal_name": "Juan Carlos Pérez",
  "government_id": "1234567890",
  "address": "Av. 6 de Diciembre, Quito"
}
```

#### 9.4 Upload KYC Session Document
```http
POST /auth/progressive/kyc/temp-session/upload
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: multipart/form-data

session_id: kyc-session-uuid
document_type: government_id
document_file: [binary file data]
```

#### 9.5 Get KYC Session Status
```http
GET /auth/progressive/kyc/temp-session/{sessionId}/status
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

#### 9.6 Submit KYC for Processing
```http
POST /auth/progressive/kyc/temp-session/submit
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "session_id": "kyc-session-uuid"
}
```

**Response:**
```json
{
  "success": true,
  "verification_id": "verification-uuid",
  "status": "pending",
  "estimated_completion": "2025-10-03T10:00:00Z"
}
```

---

### 10. Financial Progressive Routes (Level 3→4)

#### 10.1 Get Financial Temp Session Information
```http
GET /auth/progressive/financial/temp-session/information
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

#### 10.2 Get Financial Available Fields
```http
GET /auth/progressive/financial/temp-session/fields
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "available_fields": [
    "source_of_funds",
    "estimated_monthly_volume",
    "max_transaction_amount",
    "beneficial_ownership",
    "regulatory_licenses"
  ]
}
```

#### 10.3 Submit Financial for Processing
```http
POST /auth/progressive/financial/temp-session/submit
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "source_of_funds": "business",
  "estimated_monthly_volume": 50000,
  "max_transaction_amount": 10000,
  "beneficial_ownership": "Juan Pérez (100%)"
}
```

#### 10.4 Get Financial Session Status
```http
GET /auth/progressive/financial/temp-session/{sessionId}/status
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

#### 10.5 Cancel Financial Session
```http
POST /auth/progressive/financial/temp-session/cancel
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "session_id": "financial-session-uuid"
}
```

---

## 11. Blockchain & Compliance Endpoints

### 11.1 Get KYC History from Blockchain

Obtiene el historial inmutable de cambios de nivel KYC desde Hyperledger Fabric.

```http
GET /api/v1/auth/blockchain/kyc-history?limit=10
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Query Parameters:**
- `limit` (optional): Number of records to fetch (default: 10, max: 100)

**Response (200 OK):**
```json
{
  "success": true,
  "user_id": "59aba5a9-0f82-4292-b64b-e0b17a672f2b",
  "tenant_id": "4658c40f-deae-4846-afcf-ce34b0bd28ef",
  "records": [
    {
      "level": 2,
      "level_name": "enhanced",
      "data_hash": "a3f5c8e9d2b1f4a6c7e8d9b0a1f2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0",
      "timestamp": "2025-11-23T15:30:00Z",
      "document_hashes": [],
      "metadata": {
        "source": "auth-service",
        "upgrade_method": "progressive_session",
        "old_level": 1,
        "old_level_name": "basic",
        "session_id": "abc-123-def"
      },
      "block_number": 1247,
      "transaction_id": "tx-uuid"
    },
    {
      "level": 1,
      "level_name": "basic",
      "data_hash": "b2c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4",
      "timestamp": "2025-11-20T10:00:00Z",
      "document_hashes": [],
      "metadata": {
        "source": "auth-service",
        "upgrade_method": "phone_registration"
      },
      "block_number": 1201,
      "transaction_id": "tx-uuid-2"
    }
  ],
  "has_more": false,
  "bookmark": "",
  "fetched_at": "2025-11-23T16:00:00Z",
  "blockchain_status": "healthy"
}
```

**Error Response - Blockchain Unavailable (503):**
```json
{
  "error": "blockchain_unavailable",
  "message": "Blockchain service is temporarily unavailable. KYC data is stored in the database.",
  "code": "503"
}
```

**Use Cases:**
- **Audit Trail**: Display immutable history of user KYC level changes
- **Compliance Reports**: Generate compliance reports with blockchain-verified data
- **User Transparency**: Show users their verification history
- **Dispute Resolution**: Provide tamper-proof evidence of verification timeline

**Notes for Flutter:**
- This endpoint is **optional** - if blockchain is down, users can still use the app
- Cache the response and show "last updated" timestamp
- Display blockchain status indicator (green = healthy, yellow = unavailable)
- Implement pull-to-refresh for latest blockchain data
- Handle 503 errors gracefully with user-friendly message

**Flutter Implementation Example:**
```dart
// Get blockchain KYC history
Future<BlockchainKYCHistory> getKYCHistory({int limit = 10}) async {
  final response = await dio.get(
    '/api/v1/auth/blockchain/kyc-history',
    queryParameters: {'limit': limit},
    options: Options(
      headers: {
        'Authorization': 'Bearer $accessToken',
        'X-Tenant-ID': tenantId,
      },
    ),
  );

  if (response.statusCode == 200) {
    return BlockchainKYCHistory.fromJson(response.data);
  } else if (response.statusCode == 503) {
    // Blockchain unavailable - handle gracefully
    throw BlockchainUnavailableException(response.data['message']);
  } else {
    throw ApiException('Failed to fetch KYC history');
  }
}
```

---

## 🔗 Blockchain Integration Overview

### What is Automatically Recorded?

Every user level upgrade (1→2, 2→3, 3→4) is **automatically recorded** in Hyperledger Fabric blockchain with:

| Field | Description | Example |
|-------|-------------|---------|
| **User ID** | Unique user identifier | `59aba5a9-...` |
| **Tenant ID** | Multi-tenant isolation | `4658c40f-...` |
| **Level** | New KYC level (1-4) | `2` |
| **Level Name** | Human-readable level | `enhanced` |
| **Data Hash** | SHA256 integrity hash | `a3f5c8e9...` |
| **Timestamp** | ISO 8601 format | `2025-11-23T15:30:00Z` |
| **Metadata** | Upgrade context | `{upgrade_method, old_level, session_id}` |
| **Document Hashes** | Future: KYC documents | `[]` |

### When Does Blockchain Recording Happen?

**Registration (Level 1):**
```
User → POST /auth/register/phone → Auth Service
                                        ↓
                                   1. Create user in PostgreSQL
                                        ↓
                                   2. Record in blockchain (async)
                                        ↓
                                   ← Return success to user
```

**Level Upgrades (2, 3, 4):**
```
User → PUT /auth/profile/upgrade-level → Auth Service
                                             ↓
                                        1. Validate requirements
                                             ↓
                                        2. Update user level in PostgreSQL
                                             ↓
                                        3. Record in blockchain (async)
                                             ↓
                                        ← Return success to user
```

**⚡ Important Notes:**
- Blockchain recording is **asynchronous** - it doesn't block the API response
- User level upgrade **always succeeds** even if blockchain is temporarily unavailable
- Failed blockchain writes are **automatically retried** in the background
- The `data_hash` is computed from: `SHA256(user_id + tenant_id + level + timestamp + metadata)`

### Benefits for Users

- ✅ **Transparency**: Complete, immutable history of all verifications
- ✅ **Security**: Tamper-proof record that cannot be altered
- ✅ **Compliance**: Automatic regulatory compliance (SOX, GDPR, LOPDP)
- ✅ **Portability**: Future feature - export verified credentials
- ✅ **Dispute Resolution**: Cryptographic proof of verification timeline

### Technical Architecture

```
Flutter App → Kong :10000 → Auth Service :8100 → Blockchain Service
                                                        ↓
                                                 Hyperledger Fabric
                                                        ↓
                                              UserRegistry Chaincode
                                                        ↓
                                                   CouchDB State
```

**Technical Details:**
- **Blockchain**: Hyperledger Fabric 2.5.0
- **Chaincode**: UserRegistry (KYC level tracking)
- **State DB**: CouchDB (queryable with rich queries)
- **Consensus**: RAFT (3 orderers for high availability)
- **Multi-tenant**: Full tenant isolation in blockchain ledger
- **Integrity**: SHA256 hashing for data verification

### Graceful Degradation Strategy

The system is designed to **never block users** even if blockchain is unavailable:

| Scenario | User Impact | Data Storage | Query Behavior |
|----------|-------------|--------------|----------------|
| **Blockchain Healthy** | ✅ Normal | PostgreSQL + Blockchain | Returns blockchain data |
| **Blockchain Down** | ✅ Normal | PostgreSQL only | Returns 503 error |
| **Blockchain Recovering** | ✅ Normal | PostgreSQL + retroactive sync | Eventually consistent |

**Important:** Level upgrades **always work** regardless of blockchain status. The blockchain is for **audit trail only**, not for business logic.

### Complete Flutter Integration Workflow

#### Step 1: User Registration
```dart
// User registers with phone
final registerResponse = await dio.post('/auth/register/phone/verify', data: {
  'session_id': sessionId,
  'otp_code': '123456',
  'phone_number': '+593999123456',
});

// Response includes Level 1 user
{
  "success": true,
  "user": {
    "id": "user-uuid",
    "level": 1,  // ✅ Blockchain record created automatically
    "tenant_id": "tenant-uuid"
  },
  "tokens": {...}
}
```

#### Step 2: Profile Completion (Level 1→2)
```dart
// User completes profile
final upgradeResponse = await dio.put('/auth/profile', data: {
  'first_name': 'Juan',
  'last_name': 'Pérez',
  'email': 'juan@example.com',
});

// Response shows level upgrade
{
  "success": true,
  "user": {
    "level": 2,  // ✅ Blockchain record created automatically
    "profile_progress": 0.85
  },
  "level_upgraded": true
}
```

#### Step 3: View Blockchain History
```dart
// Query blockchain history
final historyResponse = await dio.get('/api/v1/auth/blockchain/kyc-history?limit=10');

// Display in UI
{
  "success": true,
  "records": [
    {
      "level": 2,
      "level_name": "enhanced",
      "timestamp": "2025-11-23T15:30:00Z",
      "block_number": 1247,  // Show this for verification
      "metadata": {
        "upgrade_method": "profile_completion",
        "old_level": 1
      }
    },
    {
      "level": 1,
      "level_name": "basic",
      "timestamp": "2025-11-20T10:00:00Z",
      "block_number": 1201
    }
  ],
  "blockchain_status": "healthy"
}
```

### Flutter UI Recommendations

#### 1. KYC History Screen

```
┌─────────────────────────────┐
│  Your Verification History  │
│  🟢 Blockchain Verified     │
├─────────────────────────────┤
│                             │
│  ✓ Enhanced User (Level 2)  │
│    Nov 23, 2025 at 15:30    │
│    📊 Block #1247           │
│    🔐 Hash: a3f5c8e9...     │
│    Method: Profile Complete │
│                             │
│  ✓ Basic User (Level 1)     │
│    Nov 20, 2025 at 10:00    │
│    📊 Block #1201           │
│    🔐 Hash: b2c4d5e6...     │
│    Method: Phone Registration│
│                             │
│  [Load More]                │
└─────────────────────────────┘
```

#### 2. Blockchain Status Indicator

Show in settings or profile:
- 🟢 **Blockchain Active** - Your data is secured on blockchain
- 🟡 **Blockchain Degraded** - Using secure database backup
- 🔴 **Blockchain Unavailable** - Showing cached history

#### 3. Trust Badge

Display a "Blockchain Verified" badge on user profiles to increase trust.

#### 4. Level Upgrade Success Animation

After successful upgrade, show:
```
┌─────────────────────────────┐
│     🎉 Level Upgraded!      │
│                             │
│   You are now Enhanced!     │
│                             │
│  ✅ Verified on Blockchain  │
│     Block #1247             │
│                             │
│  New Benefits Unlocked:     │
│  • Taxi rides               │
│  • Food delivery            │
│  • Product purchases        │
│                             │
│       [Continue]            │
└─────────────────────────────┘
```

### Security & Privacy Considerations

#### What Data is Stored on Blockchain?
**✅ Stored:**
- User ID (UUID)
- Tenant ID (UUID)
- KYC Level (1-4)
- Level Name (basic, enhanced, financial, enterprise)
- **Data Hash** (SHA256 of sensitive data, NOT the actual data)
- Timestamp (ISO 8601)
- Metadata (upgrade method, old level, session ID)

**❌ NOT Stored:**
- Phone numbers
- Email addresses
- Names
- Government IDs
- Tax IDs
- Addresses
- Any personally identifiable information (PII)

#### LOPDP Compliance (Ecuador Data Protection Law)
The blockchain integration is **fully compliant** with Ecuador's LOPDP:
- Only **hashes** are stored on blockchain, not actual personal data
- Personal data remains in **encrypted PostgreSQL** database
- Users can request data deletion from database (blockchain only has hashes)
- Blockchain provides **audit trail** without exposing sensitive data

#### User Transparency
Display this information in your app's privacy policy or blockchain FAQ:

```
🔐 Your Privacy & Blockchain

We use blockchain technology to create an immutable audit trail
of your verification history. This helps protect you and ensures
regulatory compliance.

✅ What's on the blockchain:
   • Your verification levels (1, 2, 3, or 4)
   • Timestamps of when you upgraded
   • Cryptographic hashes for data integrity

❌ What's NOT on the blockchain:
   • Your name, phone, email, or address
   • Government IDs or tax information
   • Any personally identifiable data

Your personal information is safely stored in our encrypted
database and can be updated or deleted per your request.

The blockchain only stores proof that verification occurred,
not the details of what was verified.
```

---

## 🔐 Passkey Endpoints

**Base URL:** `http://localhost:10000/api/v1/auth/passkey`

> 📚 **Complete Implementation Guide:** [FLUTTER_PASSKEY_AUTHENTICATION.md](./FLUTTER_PASSKEY_AUTHENTICATION.md)

### Quick Reference

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/passkey/register/start` | POST | Start passkey registration |
| `/passkey/register/finish` | POST | Complete passkey registration |
| `/passkey/login/start` | POST | Start passkey authentication |
| `/passkey/login/finish` | POST | Complete passkey authentication |
| `/passkey/credentials` | GET | List user's passkeys |
| `/passkey/credentials/{id}` | DELETE | Delete a passkey |
| `/passkey/pin/setup` | POST | Setup PIN backup |
| `/passkey/pin/verify` | POST | Verify PIN for login |
| `/passkey/magic-link/request` | POST | Request magic link recovery |
| `/passkey/magic-link/verify` | POST | Verify magic link token |
| `/passkey/backup-codes/generate` | POST | Generate backup codes |
| `/passkey/backup-codes/verify` | POST | Use a backup code |

### 1. Registration Flow (3 Steps)

#### Step 1: Start Registration
```http
POST /auth/passkey/register/start
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "device_name": "iPhone 15 Pro"
}
```

**Response:**
```json
{
  "success": true,
  "challenge": "base64-encoded-challenge",
  "rp": {
    "id": "rantipay.com",
    "name": "RantiPay"
  },
  "user": {
    "id": "base64-user-id",
    "name": "+593983606090",
    "displayName": "User"
  },
  "pubKeyCredParams": [
    {"type": "public-key", "alg": -7},
    {"type": "public-key", "alg": -257}
  ],
  "timeout": 60000,
  "authenticatorSelection": {
    "authenticatorAttachment": "platform",
    "userVerification": "required",
    "residentKey": "required"
  }
}
```

#### Step 2: Create Credential (Flutter)
```dart
// Use passkey package to create credential
final credential = await PasskeyAuth.createCredential(options);
```

#### Step 3: Finish Registration
```http
POST /auth/passkey/register/finish
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "credential": {
    "id": "credential-id",
    "rawId": "base64-raw-id",
    "type": "public-key",
    "response": {
      "clientDataJSON": "base64-encoded",
      "attestationObject": "base64-encoded"
    }
  },
  "device_name": "iPhone 15 Pro"
}
```

### 2. Login Flow (2 Steps)

#### Step 1: Start Login
```http
POST /auth/passkey/login/start
Content-Type: application/json

{
  "phone_number": "+593983606090"
}
```

**Response:**
```json
{
  "success": true,
  "challenge": "base64-encoded-challenge",
  "timeout": 60000,
  "rpId": "rantipay.com",
  "allowCredentials": [
    {
      "type": "public-key",
      "id": "credential-id-1"
    }
  ],
  "userVerification": "required"
}
```

#### Step 2: Finish Login
```http
POST /auth/passkey/login/finish
Content-Type: application/json

{
  "phone_number": "+593983606090",
  "credential": {
    "id": "credential-id",
    "rawId": "base64-raw-id",
    "type": "public-key",
    "response": {
      "clientDataJSON": "base64-encoded",
      "authenticatorData": "base64-encoded",
      "signature": "base64-encoded"
    }
  }
}
```

**Response:**
```json
{
  "success": true,
  "user": {
    "id": "user-uuid",
    "phone_number": "+593983606090",
    "level": 1,
    "has_passkey": true,
    "has_pin": true
  },
  "tokens": {
    "access_token": "eyJhbGci...",
    "refresh_token": "eyJhbGci...",
    "expires_in": 900
  }
}
```

### 3. Backup Methods

#### PIN Authentication
```http
POST /auth/passkey/pin/verify
Content-Type: application/json

{
  "phone_number": "+593983606090",
  "pin": "123456"
}
```

#### Magic Link
```http
POST /auth/passkey/magic-link/request
Content-Type: application/json

{
  "email": "user@example.com"
}
```

#### Backup Code
```http
POST /auth/passkey/backup-codes/verify
Content-Type: application/json

{
  "phone_number": "+593983606090",
  "code": "ABCD-EFGH-1234"
}
```

### Flutter Quick Implementation

```dart
// pubspec.yaml
dependencies:
  passkey: ^2.0.0  # WebAuthn/FIDO2 support

// Usage
import 'package:passkey/passkey.dart';

class PasskeyService {
  final _passkey = Passkey();

  Future<void> register(String accessToken) async {
    // 1. Get options from server
    final options = await api.startRegistration(accessToken);

    // 2. Create credential on device
    final credential = await _passkey.register(
      options.challenge,
      options.rp,
      options.user,
    );

    // 3. Send to server
    await api.finishRegistration(accessToken, credential);
  }

  Future<AuthTokens> login(String phoneNumber) async {
    // 1. Get challenge
    final challenge = await api.startLogin(phoneNumber);

    // 2. Sign with passkey
    final assertion = await _passkey.authenticate(
      challenge.challenge,
      challenge.allowCredentials,
    );

    // 3. Verify on server
    return await api.finishLogin(phoneNumber, assertion);
  }
}
```

---

## 🚚 Delivery Service Endpoints

**Base URL:** `http://localhost:10000/api/v1`

### 1. Taxi Ride Operations

#### 1.1 Create Taxi Ride
```http
POST /taxi-rides
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
X-Company-ID: {company_id}
Content-Type: application/json

{
  "ride_type": "standard",
  "passenger_name": "Juan Pérez",
  "passenger_phone": "+593983606090",
  "passenger_email": "juan@example.com",
  "passenger_count": 1,
  "pickup_address": "Av. 6 de Diciembre, Quito",
  "pickup_latitude": -0.1807,
  "pickup_longitude": -78.4678,
  "pickup_instructions": "Frente al edificio azul",
  "dropoff_address": "Av. República, Quito",
  "dropoff_latitude": -0.2000,
  "dropoff_longitude": -78.4850,
  "dropoff_instructions": "Entrada principal",
  "estimated_fare": 8.50,
  "special_requests": "Aire acondicionado",
  "has_luggage": false,
  "luggage_count": 0,
  "accessibility_needs": []
}
```

**Response:**
```json
{
  "id": "ride-uuid",
  "ride_number": "TAXI-20251002-001",
  "status": "REQUESTED",
  "ride_type": "standard",
  "passenger": {
    "name": "Juan Pérez",
    "phone": "+593983606090",
    "email": "juan@example.com",
    "count": 1
  },
  "pickup": {
    "address": "Av. 6 de Diciembre, Quito",
    "latitude": -0.1807,
    "longitude": -78.4678,
    "instructions": "Frente al edificio azul"
  },
  "dropoff": {
    "address": "Av. República, Quito",
    "latitude": -0.2000,
    "longitude": -78.4850,
    "instructions": "Entrada principal"
  },
  "fare": {
    "base_fare": 7.00,
    "total_amount": 8.50,
    "currency": "USD",
    "payment_status": "PENDING"
  },
  "timestamps": {
    "requested_at": "2025-10-02T15:30:00Z"
  },
  "tracking_code": "TAXI-20251002-001"
}
```

#### 1.2 Get Taxi Ride
```http
GET /taxi-rides/{id}
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

#### 1.3 List Taxi Rides
```http
GET /taxi-rides?limit=20&offset=0&status=REQUESTED
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "rides": [],
  "total": 0,
  "page": 1,
  "page_size": 20,
  "total_pages": 0
}
```

#### 1.4 Update Taxi Ride Status
```http
PATCH /taxi-rides/{id}/status
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "status": "DRIVER_ASSIGNED",
  "notes": "Driver Carlos assigned"
}
```

---

### 2. Driver Operations

#### 2.1 Get Available Drivers
```http
GET /taxi-rides/drivers/available?latitude=-0.1807&longitude=-78.4678&radius_km=5&max_results=10
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "drivers": [
    {
      "driver": {
        "id": "driver-uuid",
        "name": "Carlos Rodriguez",
        "phone": "+593987654321",
        "rating": 4.8,
        "total_rides": 1247
      },
      "vehicle": {
        "type": "sedan",
        "license_plate": "ABC-1234"
      },
      "current_location": {
        "latitude": -0.1810,
        "longitude": -78.4680,
        "address": "Nearby location"
      },
      "distance_km": 0.5,
      "estimated_arrival_min": 3,
      "status": "available"
    }
  ],
  "total": 1,
  "radius_km": 5,
  "location": {
    "latitude": -0.1807,
    "longitude": -78.4678
  }
}
```

#### 2.2 Assign Driver
```http
POST /taxi-rides/{id}/assign-driver
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "driver_id": "driver-uuid",
  "assignment_type": "automatic",
  "estimated_arrival": "2025-10-02T15:35:00Z"
}
```

#### 2.3 Update Driver Location
```http
PUT /drivers/{driver_id}/location
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "latitude": -0.1807,
  "longitude": -78.4678,
  "heading": 90,
  "speed": 25
}
```

**Response:**
```json
{
  "driver_id": "driver-uuid",
  "location": {
    "latitude": -0.1807,
    "longitude": -78.4678,
    "timestamp": "2025-10-02T15:30:00Z"
  },
  "status": "updated",
  "updated_at": "2025-10-02T15:30:00Z"
}
```

#### 2.4 Get Driver Status
```http
GET /drivers/{driver_id}/status
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "driver_id": "driver-uuid",
  "status": "online",
  "is_available": true,
  "current_location": {
    "latitude": -0.1807,
    "longitude": -78.4678,
    "address": "Quito Centro, Ecuador",
    "timestamp": "2025-10-02T15:28:00Z"
  },
  "last_seen": "2025-10-02T15:29:30Z",
  "active_ride_id": null,
  "updated_at": "2025-10-02T15:30:00Z"
}
```

#### 2.5 Update Driver Status
```http
PUT /drivers/{driver_id}/status
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "status": "online",
  "reason": "Starting shift"
}
```

---

### 3. Pricing Operations

#### 3.1 Estimate Pricing
```http
POST /taxi-rides/pricing/estimate
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "origin": {
    "latitude": -0.1807,
    "longitude": -78.4678
  },
  "destination": {
    "latitude": -0.2000,
    "longitude": -78.4850
  },
  "ride_type": "standard",
  "requested_time": "2025-10-02T16:00:00Z"
}
```

**Response:**
```json
{
  "base_fare": 2.50,
  "distance_fare": 4.80,
  "time_fare": 1.20,
  "surge_multiplier": 1.2,
  "surge_reason": "Moderate demand",
  "subtotal": 8.50,
  "surge_amount": 1.02,
  "total_estimated": 9.52,
  "currency": "USD",
  "breakdown": {
    "base_rate": 2.50,
    "per_km_rate": 0.80,
    "per_minute_rate": 0.15,
    "distance_km": 6.0,
    "duration_minutes": 8
  },
  "valid_for_minutes": 5,
  "estimate_id": "estimate-uuid",
  "timestamp": "2025-10-02T15:30:00Z"
}
```

#### 3.2 Get Surge Zones
```http
GET /taxi-rides/pricing/surge-zones
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "surge_zones": [
    {
      "zone_id": "quito_centro",
      "name": "Centro Histórico",
      "surge_multiplier": 1.5,
      "reason": "High demand",
      "polygon": [
        {"latitude": -0.215, "longitude": -78.515},
        {"latitude": -0.215, "longitude": -78.495},
        {"latitude": -0.205, "longitude": -78.495},
        {"latitude": -0.205, "longitude": -78.515}
      ],
      "updated_at": "2025-10-02T15:20:00Z"
    }
  ],
  "updated_at": "2025-10-02T15:30:00Z"
}
```

---

### 4. Booking Operations

#### 4.1 Request Ride
```http
POST /taxi-rides/booking/request
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
Content-Type: application/json

{
  "ride_id": "ride-uuid",
  "preferred_driver_id": "driver-uuid",
  "max_wait_time": 10
}
```

**Response:**
```json
{
  "booking_id": "booking-uuid",
  "status": "searching",
  "estimated_wait_time": 5,
  "search_timeout": 120,
  "message": "Buscando conductor disponible...",
  "created_at": "2025-10-02T15:30:00Z",
  "expires_at": "2025-10-02T15:32:00Z"
}
```

#### 4.2 Get Booking Status
```http
GET /taxi-rides/booking/{booking_id}/status
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
```

**Response:**
```json
{
  "booking_id": "booking-uuid",
  "status": "driver_found",
  "estimated_wait_time": 3,
  "driver_info": {
    "id": "driver-uuid",
    "name": "Carlos Rodriguez",
    "phone": "+593987654321",
    "rating": 4.8,
    "total_rides": 1247,
    "photo": "https://example.com/driver_photo.jpg"
  },
  "vehicle_info": {
    "make": "Toyota",
    "model": "Corolla",
    "year": 2020,
    "color": "Blanco",
    "license_plate": "ABC-1234",
    "type": "sedan"
  },
  "estimated_arrival": "2025-10-02T15:33:00Z",
  "message": "Conductor asignado, en camino a la ubicación",
  "updated_at": "2025-10-02T15:30:00Z"
}
```

---

## 🔑 Required Headers

### All Authenticated Requests

```http
Authorization: Bearer {access_token}
X-Tenant-ID: {tenant_id}
X-Company-ID: {company_id}
Content-Type: application/json
```

### Header Descriptions

| Header | Required | Description |
|--------|----------|-------------|
| `Authorization` | Yes | Bearer token from login/register |
| `X-Tenant-ID` | Yes | Tenant UUID from user profile |
| `X-Company-ID` | Yes* | Company UUID from user profile |
| `Content-Type` | POST/PUT | Always `application/json` |

*Required for delivery operations, optional for auth operations

---

## 📊 Progressive Authentication Levels

### Level 1: Basic (Friction-Free)
- **Duration:** 30 seconds
- **Required:** Phone/Email verification
- **Limits:** $100/transaction, $500/month
- **Features:** Marketplace browsing, basic transfers
- **Blockchain:** ✅ Registration recorded on blockchain

### Level 2: Enhanced (Profile Completion)
- **Duration:** 2 minutes
- **Required:** Name, DOB, country, company info
- **Limits:** $500/transaction, $5,000/month
- **Features:** Taxi rides, food delivery, product purchases
- **Blockchain:** ✅ Upgrade to Level 2 recorded on blockchain

### Level 3: Financial (Full KYC)
- **Duration:** 5-10 minutes
- **Required:** Government ID, tax ID, income source, address
- **Limits:** $5,000/transaction, $50,000/month
- **Features:** International transfers, credit products
- **Blockchain:** ✅ Upgrade to Level 3 recorded on blockchain with KYC hash

### Level 4: Enterprise (Enhanced Due Diligence)
- **Duration:** 1-2 business days
- **Required:** Beneficial ownership, regulatory licenses, AML check
- **Limits:** Unlimited (case by case)
- **Features:** Investment products, B2B services, white-label
- **Blockchain:** ✅ Upgrade to Level 4 recorded on blockchain with full audit trail

### 🔗 Blockchain Recording

✅ **All level upgrades are automatically recorded in Hyperledger Fabric blockchain** for:
- **Immutable audit trail** - Cannot be altered or deleted
- **Regulatory compliance** - SOX, GDPR, LOPDP automatic compliance
- **Dispute resolution** - Cryptographic proof of verification timeline
- **User transparency** - Users can view their complete verification history

**Note:** Blockchain recording happens **transparently** in the background. No additional API calls needed from Flutter. Level upgrades work even if blockchain is temporarily unavailable (graceful degradation).

---

## ⚠️ Error Handling

### Standard Error Response Format

```json
{
  "error": "ERROR_CODE",
  "message": "Human-readable error message",
  "code": "400",
  "details": {
    "field": "specific_field",
    "reason": "validation_failed"
  },
  "timestamp": "2025-10-02T15:30:00Z"
}
```

### Common Error Codes

| HTTP Status | Error Code | Description |
|-------------|-----------|-------------|
| 400 | `INVALID_REQUEST` | Malformed request body |
| 401 | `UNAUTHORIZED` | Invalid or expired token |
| 403 | `FORBIDDEN` | Insufficient permissions |
| 404 | `NOT_FOUND` | Resource not found |
| 409 | `CONFLICT` | Duplicate resource |
| 422 | `VALIDATION_ERROR` | Field validation failed |
| 429 | `RATE_LIMIT_EXCEEDED` | Too many requests |
| 500 | `INTERNAL_ERROR` | Server error |

### Progressive Auth Specific Errors

| Error Code | Description |
|-----------|-------------|
| `INSUFFICIENT_LEVEL` | User level too low for operation |
| `KYC_REQUIRED` | KYC verification required |
| `PROFILE_INCOMPLETE` | Missing required profile fields |
| `UPGRADE_IN_PROGRESS` | Cannot start new upgrade session |
| `SESSION_EXPIRED` | Upgrade session expired |

---

## 📝 Notes for Flutter Team

### 1. Token Management
- Store `access_token` securely (Flutter Secure Storage)
- Refresh token automatically before expiration
- Handle 401 errors by refreshing token or forcing re-login

### 2. Multi-tenant Context
- Store `tenant_id` and `company_id` from login response
- Include in all subsequent requests
- These IDs are crucial for data isolation

### 3. Progressive Auth UX
- Check `profile_progress` on app startup
- Show upgrade prompts based on `GET /auth/progressive/prompts` response
- Guide users through level upgrades with clear benefits

### 4. Real-time Updates
- Implement WebSocket for taxi ride tracking
- Poll `/taxi-rides/booking/{id}/status` every 5 seconds during driver search
- Use Server-Sent Events for delivery status updates

### 5. Error Handling
- Always check `success` field in responses
- Display `message` field to users
- Log `details` for debugging

### 6. Tenant/Company Sync (⚡ Important)
- `PUT /auth/profile` automatically syncs with Tenant and Company services
- No additional calls needed after profile update
- Backend logs will show: `✅ Tenant and company profile synchronized`

### 7. Endpoint Routing via Kong
- All endpoints route through Kong Gateway (port 10000)
- Internal services (auth: 10100, delivery: 10203) not directly accessible
- Kong handles rate limiting, authentication preprocessing, and request transformations

### 8. Blockchain Integration (⚡ New)
- All user level upgrades automatically recorded in blockchain
- Query blockchain history via `GET /api/v1/auth/blockchain/kyc-history`
- Graceful degradation if blockchain is unavailable
- Display "Blockchain Verified" badge for trust
- **Recording is async** - doesn't block API responses
- **Blockchain queries** take 200-500ms - show loading state
- **Cache responses** for 5 minutes to reduce queries
- See [Blockchain Integration Overview](#blockchain-integration-overview) for details

### 9. Testing Blockchain Integration

#### Development Environment
```dart
// Test blockchain is available
final response = await dio.get('/api/v1/auth/blockchain/kyc-history?limit=1');

if (response.statusCode == 200 && response.data['blockchain_status'] == 'healthy') {
  print('✅ Blockchain is available');
} else if (response.statusCode == 503) {
  print('⚠️ Blockchain unavailable - using database fallback');
}
```

#### Production Environment
- Monitor `blockchain_status` field in API responses
- Log blockchain availability metrics
- Set up alerts for blockchain degradation
- Implement retry logic with exponential backoff

#### Testing Scenarios
1. **Happy Path**: Blockchain available, data fetched successfully
2. **Degraded Mode**: Blockchain unavailable (503 error), show cached data
3. **Pagination**: Fetch multiple pages using bookmark
4. **Performance**: Measure query time, implement loading states
5. **Cache Invalidation**: Pull-to-refresh clears cache and fetches fresh data

---

**Document Created:** 2025-10-02
**Last Updated:** 2025-11-23
**Version:** 2.2 - REAL ENDPOINTS + BLOCKCHAIN (Enhanced)
**Status:** ✅ PRODUCTION READY

**Updates in v2.2:**
- ✅ Added complete Flutter integration workflow (Step 1, 2, 3)
- ✅ Added blockchain recording timing diagrams
- ✅ Added pagination documentation with bookmark usage
- ✅ Added performance and caching recommendations
- ✅ Added testing scenarios for blockchain integration
- ✅ Added Level Upgrade Success Animation UI mockup
- ✅ Enhanced blockchain status indicators
- ✅ Added data hash composition explanation
- ✅ Added async blockchain recording flow documentation

**New in v2.1:** Blockchain integration endpoints and documentation
**New in v2.3:** Advanced security features (anomaly detection, multi-signature, temporal tokens)
**Contrasted With:** auth_handler.go, taxi_handler.go, blockchain_service.go (actual implementation)

---

## 🔒 Advanced Security Features (New in v2.3)

### Overview

RantiPay now includes **5 advanced security components** powered by blockchain technology to protect user data and prevent unauthorized access:

1. **🔍 Security Monitoring & Anomaly Detection**
2. **⏱️ Temporal Access Tokens**
3. **✍️ Multi-Signature Requests**
4. **📝 Immutable Access Audit Trail**
5. **🔐 Encrypted Data Protection**

These features are **transparent** to most users but provide:
- Real-time threat detection
- Compliance with GDPR/LOPDP
- Immutable audit trails
- Protection against account takeover

---

## 12. Security Monitoring Endpoints

### 12.1 Get User Security Report

**Endpoint:** `GET /api/v1/auth/security/report`

Get a comprehensive security report for the current user including risk score and detected anomalies.

**Request:**
```http
GET /auth/security/report
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "user_id": "b61308db-4747-47a5-8d46-0c1427f4249e",
    "tenant_id": "008a1021-f273-4691-b993-5889b39c258c",
    "risk_score": 15,
    "risk_level": "low",
    "total_accesses": 47,
    "failed_accesses": 2,
    "unique_ips": 2,
    "unique_locations": 1,
    "anomalies": [],
    "recommendations": [
      "No immediate action required - continue monitoring"
    ],
    "last_login": {
      "timestamp": "2025-11-24T10:30:00Z",
      "ip_address": "190.15.133.45",
      "location": "Quito, Ecuador",
      "device": "iPhone 14 Pro"
    },
    "generated_at": "2025-11-24T12:00:00Z"
  }
}
```

**Response with Anomalies (200 OK):**
```json
{
  "success": true,
  "data": {
    "user_id": "b61308db-4747-47a5-8d46-0c1427f4249e",
    "risk_score": 85,
    "risk_level": "critical",
    "total_accesses": 127,
    "failed_accesses": 23,
    "unique_ips": 8,
    "unique_locations": 4,
    "anomalies": [
      {
        "id": "anom-001",
        "type": "multiple_ips",
        "severity": "high",
        "title": "Multiple IP Addresses Detected",
        "description": "Access from 8 different IP addresses in 24 hours",
        "evidence": [
          "190.15.133.45 (Quito, Ecuador)",
          "95.142.45.78 (Moscow, Russia)",
          "185.220.101.5 (Frankfurt, Germany)"
        ],
        "detected_at": "2025-11-24T11:45:00Z"
      },
      {
        "id": "anom-002",
        "type": "repeated_denials",
        "severity": "critical",
        "title": "Repeated Access Denials",
        "description": "23 failed access attempts - possible brute force attack",
        "evidence": [
          "invalid_token",
          "invalid_password"
        ],
        "detected_at": "2025-11-24T11:50:00Z"
      }
    ],
    "recommendations": [
      "URGENT: Immediately review account activity",
      "Enable multi-factor authentication (MFA)",
      "Temporarily block account and require password reset",
      "Review recent login locations"
    ],
    "generated_at": "2025-11-24T12:00:00Z"
  }
}
```

**Risk Levels:**
- `low` (0-29): Normal activity
- `medium` (30-49): Monitor closely
- `high` (50-69): Review account
- `critical` (70-100): Immediate action required

**Anomaly Types:**
- `multiple_ips`: Access from many different IPs
- `unusual_hours`: Access during unusual hours (3am-6am)
- `repeated_denials`: Multiple failed login attempts
- `bulk_access`: Excessive data access
- `rapid_location_change`: Geographic impossibility

---

### 12.2 Get Access History

**Endpoint:** `GET /api/v1/auth/security/access-history`

Get immutable access history from blockchain (who accessed what data and when).

**Request:**
```http
GET /auth/security/access-history?limit=20&resource_type=profile
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
```

**Query Parameters:**
- `limit` (optional): Number of records (default: 10, max: 100)
- `resource_type` (optional): Filter by type (`profile`, `kyc`, `financial`, `health`)
- `start_date` (optional): ISO 8601 format
- `end_date` (optional): ISO 8601 format

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "access_logs": [
      {
        "id": "access-001",
        "timestamp": "2025-11-24T10:30:15Z",
        "user_id": "b61308db-4747-47a5-8d46-0c1427f4249e",
        "accessor_id": "b61308db-4747-47a5-8d46-0c1427f4249e",
        "resource_type": "profile",
        "resource_id": "profile-123",
        "action": "read",
        "ip_address": "190.15.133.45",
        "location": "Quito, Ecuador",
        "user_agent": "RantiPay-Flutter/2.3.0 (iOS 17.0)",
        "approved": true,
        "reason": "user_profile_view"
      },
      {
        "id": "access-002",
        "timestamp": "2025-11-24T09:15:30Z",
        "user_id": "b61308db-4747-47a5-8d46-0c1427f4249e",
        "accessor_id": "kyc-service",
        "resource_type": "kyc",
        "resource_id": "kyc-doc-456",
        "action": "read",
        "ip_address": "10.0.1.50",
        "location": "Internal Service",
        "approved": true,
        "reason": "kyc_verification"
      }
    ],
    "total_count": 47,
    "has_more": true
  }
}
```

**Use Cases for Flutter:**
- Show users "Who accessed my data" screen
- Display security timeline
- Allow users to review suspicious activity
- Implement "Export my data access history" (GDPR)

---

## 13. Temporal Access Tokens

### 13.1 Issue Temporal Token

**Endpoint:** `POST /api/v1/auth/security/tokens/issue`

Issue a short-lived access token for sensitive operations.

**Request:**
```http
POST /auth/security/tokens/issue
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
Content-Type: application/json

{
  "granted_to": "kyc_service",
  "resource_type": "kyc",
  "resource_id": "kyc-doc-123",
  "permissions": ["read"],
  "duration_hours": 1,
  "purpose": "kyc_verification"
}
```

**Fields:**
- `granted_to` (required): Service or user ID to grant access
- `resource_type` (required): `profile`, `kyc`, `financial`, `health`, `document`
- `resource_id` (optional): Specific resource ID
- `permissions` (required): Array of `["read", "write", "delete", "export"]`
- `duration_hours` (required): 1-24 hours (>24 requires consent)
- `purpose` (required): Why access is needed

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "token_id": "token-abc123",
    "granted_to": "kyc_service",
    "resource_type": "kyc",
    "permissions": ["read"],
    "created_at": "2025-11-24T12:00:00Z",
    "expires_at": "2025-11-24T13:00:00Z",
    "status": "active"
  }
}
```

---

### 13.2 Verify Token Status

**Endpoint:** `GET /api/v1/auth/security/tokens/{token_id}/verify`

Check if a temporal token is still valid.

**Request:**
```http
GET /auth/security/tokens/token-abc123/verify
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
```

**Response (200 OK - Valid):**
```json
{
  "success": true,
  "data": {
    "valid": true,
    "token_id": "token-abc123",
    "granted_to": "kyc_service",
    "resource_type": "kyc",
    "permissions": ["read"],
    "expires_at": "2025-11-24T13:00:00Z",
    "time_remaining": "45 minutes"
  }
}
```

**Response (200 OK - Expired/Revoked):**
```json
{
  "success": false,
  "error": "token_expired",
  "message": "Token has expired",
  "data": {
    "valid": false,
    "token_id": "token-abc123",
    "status": "expired"
  }
}
```

---

### 13.3 Revoke Token

**Endpoint:** `POST /api/v1/auth/security/tokens/{token_id}/revoke`

Immediately revoke a temporal token.

**Request:**
```http
POST /auth/security/tokens/token-abc123/revoke
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Token revoked successfully",
  "data": {
    "token_id": "token-abc123",
    "revoked_at": "2025-11-24T12:30:00Z",
    "status": "revoked"
  }
}
```

---

### 13.4 List User Tokens

**Endpoint:** `GET /api/v1/auth/security/tokens`

List all tokens issued by the current user.

**Request:**
```http
GET /auth/security/tokens?status=active
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
```

**Query Parameters:**
- `status` (optional): `active`, `expired`, `revoked`, `all`
- `limit` (optional): Default 10, max 50

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "tokens": [
      {
        "token_id": "token-abc123",
        "granted_to": "kyc_service",
        "resource_type": "kyc",
        "permissions": ["read"],
        "created_at": "2025-11-24T12:00:00Z",
        "expires_at": "2025-11-24T13:00:00Z",
        "status": "active"
      },
      {
        "token_id": "token-def456",
        "granted_to": "export_service",
        "resource_type": "profile",
        "permissions": ["read", "export"],
        "created_at": "2025-11-23T10:00:00Z",
        "expires_at": "2025-11-23T11:00:00Z",
        "status": "expired"
      }
    ],
    "total_count": 2
  }
}
```

---

## 14. Multi-Signature Requests

### 14.1 Create Access Request

**Endpoint:** `POST /api/v1/auth/security/requests`

Create a request that requires multiple approvals (e.g., data export, deletion).

**Request:**
```http
POST /auth/security/requests
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
Content-Type: application/json

{
  "resource_type": "bulk_export",
  "resource_id": "all_data",
  "purpose": "gdpr_article_20_data_portability",
  "required_signers": [
    "dpo@rantipay.com",
    "admin@rantipay.com"
  ],
  "expires_in_hours": 48
}
```

**Fields:**
- `resource_type` (required): `bulk_export`, `data_deletion`, `kyc`, `financial`
- `resource_id` (optional): Specific resource or "all_data"
- `purpose` (required): Why request is needed
- `required_signers` (required): Array of user IDs/emails who must approve
- `expires_in_hours` (required): 1-72 hours

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "request_id": "req-001",
    "requester_id": "b61308db-4747-47a5-8d46-0c1427f4249e",
    "resource_type": "bulk_export",
    "purpose": "gdpr_article_20_data_portability",
    "required_signers": [
      "dpo@rantipay.com",
      "admin@rantipay.com"
    ],
    "signatures": {},
    "status": "pending",
    "created_at": "2025-11-24T12:00:00Z",
    "expires_at": "2025-11-26T12:00:00Z"
  }
}
```

---

### 14.2 Get Request Status

**Endpoint:** `GET /api/v1/auth/security/requests/{request_id}`

Check the status of a multi-signature request.

**Request:**
```http
GET /auth/security/requests/req-001
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
```

**Response (200 OK - Pending):**
```json
{
  "success": true,
  "data": {
    "request_id": "req-001",
    "resource_type": "bulk_export",
    "status": "pending",
    "required_signers": 2,
    "signatures_received": 1,
    "signatures": {
      "dpo@rantipay.com": {
        "signer_id": "dpo@rantipay.com",
        "decision": "approve",
        "signed_at": "2025-11-24T14:00:00Z",
        "comments": "Approved - GDPR compliant request"
      }
    },
    "pending_signers": ["admin@rantipay.com"],
    "created_at": "2025-11-24T12:00:00Z",
    "expires_at": "2025-11-26T12:00:00Z",
    "time_remaining": "45 hours"
  }
}
```

**Response (200 OK - Approved):**
```json
{
  "success": true,
  "data": {
    "request_id": "req-001",
    "status": "approved",
    "required_signers": 2,
    "signatures_received": 2,
    "approved_at": "2025-11-24T16:00:00Z"
  }
}
```

**Statuses:**
- `pending`: Waiting for signatures
- `approved`: All signatures received
- `rejected`: At least one signer rejected
- `expired`: Expired before all signatures received
- `revoked`: Cancelled by requester

---

### 14.3 List My Requests

**Endpoint:** `GET /api/v1/auth/security/requests`

List all requests created by or requiring signature from current user.

**Request:**
```http
GET /auth/security/requests?filter=created_by_me&status=pending
Authorization: Bearer eyJhbGci...
X-Tenant-ID: tenant-uuid
```

**Query Parameters:**
- `filter` (optional): `created_by_me`, `requires_my_signature`, `all`
- `status` (optional): `pending`, `approved`, `rejected`, `expired`
- `limit` (optional): Default 10, max 50

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "requests": [
      {
        "request_id": "req-001",
        "resource_type": "bulk_export",
        "purpose": "gdpr_article_20_data_portability",
        "status": "pending",
        "required_signers": 2,
        "signatures_received": 1,
        "created_at": "2025-11-24T12:00:00Z",
        "expires_at": "2025-11-26T12:00:00Z"
      }
    ],
    "total_count": 1
  }
}
```

---

## 15. Flutter Implementation Examples

### 15.1 Security Dashboard Widget

Display user's security status in the app:

```dart
class SecurityDashboard extends StatefulWidget {
  @override
  _SecurityDashboardState createState() => _SecurityDashboardState();
}

class _SecurityDashboardState extends State<SecurityDashboard> {
  Map<String, dynamic>? securityReport;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSecurityReport();
  }

  Future<void> fetchSecurityReport() async {
    try {
      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $accessToken';
      dio.options.headers['X-Tenant-ID'] = tenantId;

      final response = await dio.get(
        'http://localhost:10000/api/v1/auth/security/report',
      );

      if (response.statusCode == 200) {
        setState(() {
          securityReport = response.data['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching security report: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    final riskScore = securityReport?['risk_score'] ?? 0;
    final riskLevel = securityReport?['risk_level'] ?? 'unknown';
    final anomalies = securityReport?['anomalies'] ?? [];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Security Status', style: Theme.of(context).textTheme.headline6),
            SizedBox(height: 16),

            // Risk Score Indicator
            Row(
              children: [
                CircularPercentIndicator(
                  radius: 50,
                  lineWidth: 8,
                  percent: riskScore / 100,
                  center: Text('$riskScore'),
                  progressColor: _getRiskColor(riskLevel),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Risk Level: ${riskLevel.toUpperCase()}'),
                      Text('${anomalies.length} anomalies detected'),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Anomalies List
            if (anomalies.isNotEmpty)
              ...anomalies.map((anomaly) => _buildAnomalyCard(anomaly)),

            // Recommendations
            if (securityReport?['recommendations'] != null)
              ..._buildRecommendations(securityReport!['recommendations']),
          ],
        ),
      ),
    );
  }

  Color _getRiskColor(String level) {
    switch (level) {
      case 'low': return Colors.green;
      case 'medium': return Colors.orange;
      case 'high': return Colors.deepOrange;
      case 'critical': return Colors.red;
      default: return Colors.grey;
    }
  }

  Widget _buildAnomalyCard(Map<String, dynamic> anomaly) {
    return Card(
      color: anomaly['severity'] == 'critical'
        ? Colors.red.shade50
        : Colors.orange.shade50,
      child: ListTile(
        leading: Icon(
          Icons.warning_amber_rounded,
          color: anomaly['severity'] == 'critical'
            ? Colors.red
            : Colors.orange,
        ),
        title: Text(anomaly['title']),
        subtitle: Text(anomaly['description']),
        trailing: IconButton(
          icon: Icon(Icons.info_outline),
          onPressed: () => _showAnomalyDetails(anomaly),
        ),
      ),
    );
  }

  List<Widget> _buildRecommendations(List recommendations) {
    return [
      SizedBox(height: 16),
      Text('Recommendations:', style: TextStyle(fontWeight: FontWeight.bold)),
      ...recommendations.map((rec) => Padding(
        padding: EdgeInsets.only(top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_circle, size: 16, color: Colors.blue),
            SizedBox(width: 8),
            Expanded(child: Text(rec)),
          ],
        ),
      )),
    ];
  }

  void _showAnomalyDetails(Map<String, dynamic> anomaly) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(anomaly['title']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(anomaly['description']),
            SizedBox(height: 16),
            Text('Evidence:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...anomaly['evidence'].map((e) => Text('• $e')),
            SizedBox(height: 8),
            Text('Detected: ${anomaly['detected_at']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}
```

---

### 15.2 Access History Screen

Show users who accessed their data:

```dart
class AccessHistoryScreen extends StatefulWidget {
  @override
  _AccessHistoryScreenState createState() => _AccessHistoryScreenState();
}

class _AccessHistoryScreenState extends State<AccessHistoryScreen> {
  List<dynamic> accessLogs = [];
  bool isLoading = true;
  String? selectedResourceType;

  @override
  void initState() {
    super.initState();
    fetchAccessHistory();
  }

  Future<void> fetchAccessHistory({String? resourceType}) async {
    setState(() => isLoading = true);

    try {
      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $accessToken';
      dio.options.headers['X-Tenant-ID'] = tenantId;

      String url = 'http://localhost:10000/api/v1/auth/security/access-history?limit=50';
      if (resourceType != null) {
        url += '&resource_type=$resourceType';
      }

      final response = await dio.get(url);

      if (response.statusCode == 200) {
        setState(() {
          accessLogs = response.data['data']['access_logs'];
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Access History'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() => selectedResourceType = value);
              fetchAccessHistory(resourceType: value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: null, child: Text('All Types')),
              PopupMenuItem(value: 'profile', child: Text('Profile')),
              PopupMenuItem(value: 'kyc', child: Text('KYC Documents')),
              PopupMenuItem(value: 'financial', child: Text('Financial Data')),
            ],
          ),
        ],
      ),
      body: isLoading
        ? Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () => fetchAccessHistory(resourceType: selectedResourceType),
            child: ListView.builder(
              itemCount: accessLogs.length,
              itemBuilder: (context, index) {
                final log = accessLogs[index];
                return _buildAccessLogCard(log);
              },
            ),
          ),
    );
  }

  Widget _buildAccessLogCard(Map<String, dynamic> log) {
    final isApproved = log['approved'] ?? false;
    final isSelfAccess = log['user_id'] == log['accessor_id'];

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Icon(
          isApproved ? Icons.check_circle : Icons.block,
          color: isApproved ? Colors.green : Colors.red,
        ),
        title: Text(
          isSelfAccess
            ? 'You accessed ${log['resource_type']}'
            : '${log['accessor_id']} accessed ${log['resource_type']}',
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Action: ${log['action']}'),
            Text('Location: ${log['location']}'),
            Text('IP: ${log['ip_address']}'),
            Text('Time: ${_formatTimestamp(log['timestamp'])}'),
          ],
        ),
        trailing: Icon(Icons.chevron_right),
        onTap: () => _showAccessDetails(log),
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    final dt = DateTime.parse(timestamp);
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute}';
  }

  void _showAccessDetails(Map<String, dynamic> log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Access Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Resource', log['resource_type']),
              _detailRow('Action', log['action']),
              _detailRow('Accessor', log['accessor_id']),
              _detailRow('IP Address', log['ip_address']),
              _detailRow('Location', log['location']),
              _detailRow('User Agent', log['user_agent'] ?? 'N/A'),
              _detailRow('Approved', log['approved'] ? 'Yes' : 'No'),
              _detailRow('Reason', log['reason'] ?? 'N/A'),
              _detailRow('Timestamp', log['timestamp']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
```

---

### 15.3 Multi-Signature Request Flow

Request data export with approvals:

```dart
class DataExportRequest extends StatefulWidget {
  @override
  _DataExportRequestState createState() => _DataExportRequestState();
}

class _DataExportRequestState extends State<DataExportRequest> {
  bool isSubmitting = false;
  String? requestId;

  Future<void> createExportRequest() async {
    setState(() => isSubmitting = true);

    try {
      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $accessToken';
      dio.options.headers['X-Tenant-ID'] = tenantId;

      final response = await dio.post(
        'http://localhost:10000/api/v1/auth/security/requests',
        data: {
          'resource_type': 'bulk_export',
          'resource_id': 'all_data',
          'purpose': 'gdpr_article_20_data_portability',
          'required_signers': [
            'dpo@rantipay.com',
            'admin@rantipay.com',
          ],
          'expires_in_hours': 48,
        },
      );

      if (response.statusCode == 201) {
        setState(() {
          requestId = response.data['data']['request_id'];
          isSubmitting = false;
        });
        _showSuccess();
      }
    } catch (e) {
      setState(() => isSubmitting = false);
      _showError(e.toString());
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Request Submitted'),
        content: Text(
          'Your data export request has been submitted. '
          'It requires approval from DPO and Admin. '
          'You will be notified when it\'s approved.'
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RequestStatusScreen(requestId: requestId!),
                ),
              );
            },
            child: Text('View Status'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Export My Data')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'GDPR Data Portability Request',
              style: Theme.of(context).textTheme.headline6,
            ),
            SizedBox(height: 16),
            Text(
              'This will create a request to export all your personal data. '
              'The request requires approval from:'
            ),
            SizedBox(height: 8),
            _approverCard('Data Protection Officer', Icons.shield),
            _approverCard('System Administrator', Icons.admin_panel_settings),
            SizedBox(height: 16),
            Text(
              'Expected processing time: 24-48 hours',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : createExportRequest,
                child: isSubmitting
                  ? CircularProgressIndicator()
                  : Text('Submit Request'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _approverCard(String title, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Icon(Icons.check_box_outline_blank),
      ),
    );
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
}
```

---

## 16. Security Best Practices for Flutter

### 16.1 Display Security Indicators

Show security status to users:

```dart
// In user profile or settings
Widget buildSecurityIndicator(int riskScore) {
  Color color;
  String status;
  IconData icon;

  if (riskScore < 30) {
    color = Colors.green;
    status = 'Secure';
    icon = Icons.verified_user;
  } else if (riskScore < 50) {
    color = Colors.orange;
    status = 'Review Recommended';
    icon = Icons.warning_amber;
  } else {
    color = Colors.red;
    status = 'Action Required';
    icon = Icons.error;
  }

  return Container(
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color),
    ),
    child: Row(
      children: [
        Icon(icon, color: color),
        SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Security Status', style: TextStyle(fontSize: 12)),
            Text(status, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ],
    ),
  );
}
```

---

### 16.2 Handle High Risk Score

Show alert when risk score is high:

```dart
void checkSecurityStatus(Map<String, dynamic> report) {
  final riskScore = report['risk_score'];
  final anomalies = report['anomalies'] as List;

  if (riskScore >= 70) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Security Alert'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'We detected unusual activity on your account:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            ...anomalies.map((a) => Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('• ${a['title']}'),
            )),
            SizedBox(height: 12),
            Text('Recommended actions:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...report['recommendations'].map((r) => Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('• $r'),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to security settings
            },
            child: Text('Review Account'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Change password flow
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Change Password'),
          ),
        ],
      ),
    );
  }
}
```

---

### 16.3 Periodic Security Checks

Check security status periodically:

```dart
class SecurityService {
  Timer? _timer;

  void startSecurityMonitoring() {
    // Check every 15 minutes
    _timer = Timer.periodic(Duration(minutes: 15), (timer) {
      checkSecurityStatus();
    });
  }

  Future<void> checkSecurityStatus() async {
    try {
      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $accessToken';
      dio.options.headers['X-Tenant-ID'] = tenantId;

      final response = await dio.get(
        'http://localhost:10000/api/v1/auth/security/report',
      );

      if (response.statusCode == 200) {
        final report = response.data['data'];
        final riskScore = report['risk_score'];

        if (riskScore >= 50) {
          // Show notification
          _showSecurityNotification(report);
        }
      }
    } catch (e) {
      print('Security check failed: $e');
    }
  }

  void _showSecurityNotification(Map<String, dynamic> report) {
    // Show local notification to user
    LocalNotifications.show(
      title: 'Security Alert',
      body: 'Unusual activity detected. Risk score: ${report['risk_score']}',
      payload: 'security_alert',
    );
  }

  void stopMonitoring() {
    _timer?.cancel();
  }
}
```

---

## 17. Security Features Summary

### Key Takeaways for Flutter Team

1. **🔍 Security Monitoring**
   - Display risk score in user profile
   - Show anomaly alerts when detected
   - Implement periodic background checks

2. **⏱️ Temporal Tokens**
   - Use for sensitive operations
   - Show expiration time to users
   - Allow manual revocation

3. **✍️ Multi-Signature Requests**
   - Implement for data export (GDPR)
   - Show approval status
   - Notify when approved/rejected

4. **📝 Access History**
   - Show "Who accessed my data" screen
   - Filter by resource type
   - Export history (GDPR compliance)

5. **🔐 User Trust**
   - Display security indicators
   - Show blockchain verification badges
   - Transparent about data access

### Performance Considerations

- **Cache security reports** for 5 minutes
- **Background checks** every 15 minutes
- **Loading states** for blockchain queries (200-500ms)
- **Pull-to-refresh** for latest data
- **Offline support** with cached data

### Error Handling

All security endpoints return standard error format:

```json
{
  "success": false,
  "error": "error_code",
  "message": "Human readable message",
  "details": {}
}
```

Common error codes:
- `blockchain_unavailable` (503): Blockchain temporarily down
- `unauthorized` (401): Invalid token
- `forbidden` (403): Insufficient permissions
- `not_found` (404): Resource not found
- `validation_error` (400): Invalid request data

---

**Version:** 2.3.0 - SECURITY FEATURES
**Last Updated:** 2025-11-24
**Status:** ✅ PRODUCTION READY
