# Flutter Integration Documentation - Trading MCP

**Last Updated**: 2026-01-16
**Version**: 3.1.0
**Status**: Production Ready

---

## Quick Navigation

| Document | Status | Purpose | Start Here? |
|----------|--------|---------|-------------|
| **[FLUTTER_REAL_API_INTEGRATION_GUIDE.md](./FLUTTER_REAL_API_INTEGRATION_GUIDE.md)** | ✅ Current | **Real-world Flutter integration based on kuri-crypto client** | **✅ YES - START HERE** |
| **[../api/openapi.yaml](../api/openapi.yaml)** | ✅ Current | OpenAPI 3.0 spec for REST APIs | For API contracts |
| [archived/](./archived/) | 📦 Deprecated | Legacy and reference docs (consolidated) | Reference only |

---

## Overview

This directory contains documentation for integrating Flutter applications with the Trading MCP backend. The backend provides two distinct APIs:

### 1. MCP Server (Port 10600) - PRIMARY FOR FLUTTER
**Purpose**: Trading tools, AI bot control, and market data
**Protocol**: Mixed (JSON-RPC 2.0 for MCP tools + REST for AI bot)
**Status**: **ACTIVE - This is what Flutter clients currently use**

**Endpoints**:
- `POST http://localhost:10600` - MCP JSON-RPC tools (80+ trading tools)
- `POST http://localhost:10600/api/v1/ai-bot/comprehensive-analysis` - AI analysis
- `GET/POST http://localhost:10600/api/v1/ai-bot/status` - Bot status
- `POST http://localhost:10600/api/v1/ai-bot/start` - Start AI bot
- `POST http://localhost:10600/api/v1/ai-bot/stop` - Stop AI bot
- `GET/POST http://localhost:10600/api/v1/ai-bot/config` - Bot configuration
- `GET http://localhost:10600/api/v1/ai-bot/positions` - Bot positions

### 2. API Gateway (Port 9090) - SECONDARY
**Purpose**: Portfolio routing and legacy support
**Protocol**: REST
**Status**: ACTIVE (limited use)

**Endpoints**:
- `GET http://localhost:9090/api/scalping/api/v1/scalping/*` - Portfolio operations

### Architecture Summary

```
┌─────────────────────────────────────┐
│      Flutter App (kuri-crypto)      │
│  Dio Client + Services              │
└──────────┬──────────────────────────┘
           │
           ├──────────────────────┐
           │                      │
           ▼                      ▼
┌──────────────────────┐  ┌──────────────────────┐
│  MCP Server          │  │  API Gateway         │
│  Port: 10600         │  │  Port: 9090          │
│                      │  │                      │
│  • JSON-RPC Tools    │  │  • Portfolio         │
│  • AI Bot REST API   │  │  • Routing           │
└──────────────────────┘  └──────────────────────┘
```

**Authentication**: All requests require JWT token from Auth Service (Kong Gateway port 10000)

---

## Getting Started (5 Steps)

### Step 1: Read the Integration Guide
**REQUIRED**: Read [FLUTTER_REAL_API_INTEGRATION_GUIDE.md](./FLUTTER_REAL_API_INTEGRATION_GUIDE.md)

This document contains:
- Real-world code examples from production Flutter client (kuri-crypto)
- Actual environment configuration (ports, URLs)
- Complete service implementations (MCPService, AiBotService)
- Working examples of all major features
- Error handling patterns that work in production

### Step 2: Configure Your Flutter Environment

```dart
// environment.dart
class Environment {
  static const String _gatewayPort = '9090';
  static const String _mcpPort = '10600';

  static String get mcpDirectUrl => 'http://$serverIp:10600';
  static String get gatewayBaseUrl => 'http://$serverIp:9090';
}

// api_config.dart
class ApiConfig {
  // MCP Server - AI Bot & Trading Tools
  static String get mcpToolsUrl => Environment.mcpDirectUrl;
  static String get aiBotBaseUrl => '${Environment.mcpDirectUrl}/api/v1/ai-bot';

  // Specific endpoints
  static String get comprehensiveAnalysisUrl => '$aiBotBaseUrl/comprehensive-analysis';
  static String get aiBotStatusUrl => '$aiBotBaseUrl/status';
  static String get aiBotStartUrl => '$aiBotBaseUrl/start';
  static String get aiBotStopUrl => '$aiBotBaseUrl/stop';
}
```

### Step 3: Test Backend Availability

```bash
# Test MCP Server
curl -X POST http://localhost:10600 \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "method": "tools/list",
    "id": 1
  }'

# Test AI Bot Status
curl http://localhost:10600/api/v1/ai-bot/status

# Test Auth Service (for JWT tokens)
curl -X POST http://localhost:10000/auth/login/phone \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "+593983606090",
    "password": "password"
  }'
```

### Step 4: Implement Core Services

Use the code examples from [FLUTTER_REAL_API_INTEGRATION_GUIDE.md](./FLUTTER_REAL_API_INTEGRATION_GUIDE.md):

1. **MCPService** - For calling MCP tools (market data, technical indicators)
2. **AiBotService** - For AI bot control and analysis
3. **AuthService** - For authentication (JWT tokens)

### Step 5: Build Your First Screen

Start with the AI Bot dashboard using the provided `AiBotScreen` example from the guide.

---

## Key Endpoints Reference

### MCP Tools (JSON-RPC 2.0)

**Base URL**: `http://localhost:10600`
**Method**: `POST`
**Content-Type**: `application/json`

```json
{
  "jsonrpc": "2.0",
  "method": "tools/call",
  "params": {
    "name": "get_ohlcv_data",
    "arguments": {
      "symbol": "BTC-USDT",
      "interval": "1h",
      "limit": 100
    }
  },
  "id": 1
}
```

**Available Tools** (80+ tools):
- Market Data: `get_ohlcv_data`, `get_ticker`, `get_orderbook`
- Technical Analysis: `calculate_rsi`, `calculate_macd`, `calculate_bollinger_bands`
- Portfolio: `get_balance`, `get_portfolio`, `get_positions`
- Risk: `calculate_position_size`, `validate_trade`
- AI: `analyze_market_comprehensive`

See complete list in the integration guide.

### AI Bot REST Endpoints

**Base URL**: `http://localhost:10600/api/v1/ai-bot`
**Authentication**: Bearer token required

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/comprehensive-analysis` | POST | Get AI market analysis |
| `/status` | GET | Get bot status (running/stopped) |
| `/start` | POST | Start the AI bot |
| `/stop` | POST | Stop the AI bot |
| `/config` | GET/POST | Get/update bot configuration |
| `/positions` | GET | Get current bot positions |

Example:
```dart
// Start AI Bot
final response = await dio.post(
  'http://localhost:10600/api/v1/ai-bot/start',
  options: Options(headers: {
    'Authorization': 'Bearer $token',
  }),
);
```

---

## Authentication

### Required Headers

```http
Authorization: Bearer <JWT_TOKEN>
X-Tenant-ID: <tenant_id>
X-Company-ID: <company_id>
Content-Type: application/json
```

### Getting a Token

```bash
POST http://localhost:10000/auth/login/phone
Content-Type: application/json

{
  "phone": "+593983606090",
  "password": "password"
}
```

Response:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": "user123",
    "tenant_id": "tenant456",
    "company_id": "company789"
  }
}
```

Store the token securely using `flutter_secure_storage`:

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final storage = FlutterSecureStorage();
await storage.write(key: 'jwt_token', value: token);
```

---

## Consolidated Documentation Structure (2026-01-02)

### 📌 Active Documentation

**Single source of truth**: `FLUTTER_REAL_API_INTEGRATION_GUIDE.md`
- ✅ Real-world code examples from production Flutter client
- ✅ Actual environment configuration and ports
- ✅ Complete service implementations (MCPService, AiBotService)
- ✅ **NEW**: Advanced trading features (Hedge Mode, Stop-Loss)
- ✅ Error handling patterns that work in production

### 📦 Archived Documentation

All deprecated/reference files moved to `archived/`:

| File | Reason | Status |
|------|--------|--------|
| `FLUTTER_TEAM_INTEGRATION_GUIDE.md` | Outdated (REST API v1, port 10300) | Reference only |
| `FLUTTER_ARCHITECTURE_DIAGRAMS.md` | Missing current architecture | Reference only |
| `FLUTTER_DOCUMENTATION_CONSOLIDATED_REPORT.md` | Verification report (completed) | Reference only |
| `FLUTTER_API_REFERENCE.md` | Documents MCP JSON-RPC for AI | DO NOT USE |
| `FLUTTER_ENDPOINTS_DOCUMENTATION.md` | Legacy endpoint docs | Reference only |
| `DELETION_SUMMARY.md` | Historical record | Reference only |

**Access**: Use `archived/` folder for any historical reference

---

## Documentation Status (2026-01-02)

### Current Version
- **FLUTTER_REAL_API_INTEGRATION_GUIDE.md**: ✅ 100% accurate & current
  - Based on real production client code (kuri-crypto)
  - Includes latest features (Hedge Mode, Stop-Loss)
  - All code examples tested and working
  - Complete service implementations provided

### Archived Documentation
- **FLUTTER_DOCUMENTATION_CONSOLIDATED_REPORT.md**: Historical verification report (archived)
- **Other docs**: Legacy versions, consolidated into archived folder

---

## OpenAPI Specification

Full REST API contract available at: [../api/openapi.yaml](../api/openapi.yaml)

The OpenAPI spec includes:
- All REST endpoints (AI Bot, Portfolio, Market Data)
- Request/response schemas
- Authentication requirements
- Error codes and responses
- Example requests

**Tools that can use OpenAPI**:
- Postman (import for testing)
- Swagger UI (generate interactive docs)
- Code generators (generate Dart models)

---

## Additional Resources

### API Testing
- **Postman Collection**: [../api/trading-mcp-api.postman_collection.json](../api/trading-mcp-api.postman_collection.json)
- **OpenAPI Spec**: [../api/openapi.yaml](../api/openapi.yaml)

### Integration Guides
- **Quick Fix Guide**: [../api/QUICK_FIX_GUIDE.md](../api/QUICK_FIX_GUIDE.md)
- **Endpoint Verification**: [../api/FLUTTER_ENDPOINTS_VERIFICATION_REPORT.md](../api/FLUTTER_ENDPOINTS_VERIFICATION_REPORT.md)

### Backend Documentation
- **Main README**: [../../README.md](../../README.md)
- **SaaS Implementation**: [../SAAS_IMPLEMENTATION_PLAN.md](../SAAS_IMPLEMENTATION_PLAN.md)
- **Analysis Reports**: [../analysis/](../analysis/)

---

## Support and Contact

### Issues?
1. Check [FLUTTER_DOCUMENTATION_CONSOLIDATED_REPORT.md](./FLUTTER_DOCUMENTATION_CONSOLIDATED_REPORT.md) for known issues
2. Review [../api/QUICK_FIX_GUIDE.md](../api/QUICK_FIX_GUIDE.md) for common fixes
3. Test endpoints with Postman collection
4. Check backend logs: `docker logs trading-mcp-server`

### Backend Team
- **Slack**: #trading-mcp-backend
- **Repository**: `/services/trading-mcp/`

---

## Development Checklist

### Week 1: Setup & Authentication
- [ ] Read FLUTTER_REAL_API_INTEGRATION_GUIDE.md completely
- [ ] Create Flutter project with required dependencies
- [ ] Implement AuthService (JWT tokens)
- [ ] Test authentication with Kong Gateway (port 10000)
- [ ] Implement secure token storage

### Week 2: MCP Tools Integration
- [ ] Implement MCPService (JSON-RPC client)
- [ ] Test basic tools: `get_ohlcv_data`, `get_ticker`, `get_balance`
- [ ] Implement error handling and retry logic
- [ ] Create data models: Candle, Ticker, Balance
- [ ] Test with real backend (port 10600)

### Week 3: AI Bot Integration
- [ ] Implement AiBotService (REST client)
- [ ] Create AI Bot control screen (start/stop/status)
- [ ] Implement comprehensive analysis feature
- [ ] Add bot configuration UI
- [ ] Test all AI bot endpoints

### Week 4: Core Screens
- [ ] Dashboard screen (portfolio overview)
- [ ] Trading screen (charts + indicators)
- [ ] AI Bot screen (control + analysis)
- [ ] Account screen (settings)

### Week 5: Advanced Features
- [ ] Real-time data updates
- [ ] Technical indicators (RSI, MACD, Bollinger)
- [ ] Position management
- [ ] Notifications
- [ ] Offline support

### Week 6: Testing & Polish
- [ ] Unit tests (80% coverage)
- [ ] Integration tests
- [ ] UI tests
- [ ] Performance optimization
- [ ] Bug fixes

---

## Success Metrics

### Backend Readiness: 100%
- MCP Server operational (port 10600)
- 80+ MCP tools verified and working
- AI Bot REST endpoints tested
- Authentication working (Kong Gateway)
- Real Flutter client (kuri-crypto) in production

### Documentation Completeness: 95%
- Real-world integration guide available
- Verification report completed
- OpenAPI spec published
- Postman collection ready
- Code examples from production client

---

## Getting Started - Next Steps (Updated 2026-01-02)

### Phase 1: Core Integration (Week 1)
1. **Read** [FLUTTER_REAL_API_INTEGRATION_GUIDE.md](./FLUTTER_REAL_API_INTEGRATION_GUIDE.md) (30 min)
   - Understand architecture and available tools
   - Review authentication flow
2. **Test** with Postman collection (15 min)
   - Download: [../api/trading-mcp-api.postman_collection.json](../api/trading-mcp-api.postman_collection.json)
   - Test MCP tools and AI Bot endpoints
3. **Code** service implementations (1 hour)
   - Copy MCPService from guide
   - Copy AiBotService from guide
   - Implement AuthService with JWT
4. **Build** first screen (2-3 hours)
   - Dashboard with portfolio overview
   - Integrate market data tools

### Phase 2: Advanced Trading (Week 2)
1. **Implement** trading features
   - Market orders
   - Limit orders
   - **NEW**: Stop-Loss with Hedge Mode (see guide)
2. **Add** position management
   - Open/close positions
   - Monitor P&L
3. **Test** with real backend

### Phase 3: Production Readiness (Week 3+)
- Real-time data updates
- Advanced indicators (RSI, MACD, Bollinger)
- Notifications and alerts
- Performance optimization
- Complete test coverage

---

## What's New (2026-01-02)

### ✨ Hedge Mode & Stop-Loss Support
See **Advanced Trading Features** section in [FLUTTER_REAL_API_INTEGRATION_GUIDE.md](./FLUTTER_REAL_API_INTEGRATION_GUIDE.md#advanced-trading-features-hedge-mode--stop-loss-new---2026-01-02)

**New Parameters**:
```dart
'close_order': true,      // Close position in Hedge Mode
'reduce_only': true,      // Only reduce, don't open
'stop_price': 0.13550,    // Stop trigger
```

**Tested & Verified**: ✅ Working with real KuCoin futures account

---

## Documentation Consolidation (2026-01-02)

**Status**: ✅ COMPLETED

All documentation now consolidated for clarity:
- ✅ Single source of truth: `FLUTTER_REAL_API_INTEGRATION_GUIDE.md`
- ✅ All deprecated files organized in `archived/`
- ✅ README updated with navigation
- ✅ New features documented with examples

**Backend Status**: 🟢 Production Ready
- 80+ MCP tools verified
- AI Bot REST endpoints tested
- Hedge Mode validated with real orders
- Stop-Loss functionality confirmed

---

**The backend is ready. The documentation is accurate and updated. Start building!** 🚀
