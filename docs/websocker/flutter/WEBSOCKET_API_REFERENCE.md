# WebSocket API Reference

**Version**: 1.0  
**Last Updated**: January 24, 2026

## Base URLs

| Environment | WebSocket URL | HTTP API |
|-------------|---------------|----------|
| Development | `ws://localhost:9090/ws` | `http://localhost:9090` |
| Staging | `ws://staging:9090/ws` | `http://staging:9090` |
| Production | `wss://api.domain.com/ws` | `https://api.domain.com` |

---

## WebSocket Endpoint

### Connection

**Endpoint**: `/ws`

**Protocol**: WebSocket (RFC 6455)

**Connection Flow**:
1. Client sends HTTP Upgrade request
2. Server responds with `101 Switching Protocols`
3. Server sends `system.connected` message
4. Client can now send/receive messages

**Example**:
```
GET /ws HTTP/1.1
Host: localhost:9090
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==
Sec-WebSocket-Version: 13

→ HTTP/1.1 101 Switching Protocols
  Upgrade: websocket
  Connection: Upgrade
  Sec-WebSocket-Accept: s3pPLMBiTxaQ9kYGzzhZRbK+xOo=
```

---

## Message Format

All messages are JSON objects with this structure:

```typescript
interface WebSocketMessage {
  type: string;           // Message type (required)
  channel?: string;       // Channel name (optional)
  data?: object;          // Message payload (optional)
  timestamp: string;      // ISO 8601 timestamp (required)
  error?: string;         // Error message (only on errors)
}
```

---

## Client → Server Messages

### 1. Ping

Heartbeat check to keep connection alive.

```json
{
  "type": "ping"
}
```

**Response**: `pong` message

---

### 2. Subscribe

Subscribe to one or more channels.

```json
{
  "type": "subscribe",
  "channels": ["trades", "pnl", "system"]
}
```

**Parameters**:
- `channels` (array): List of channel names or groups

**Channel Groups**:
- `trading`: Includes `trades`, `pnl`
- `social`: Includes `chat`, `leaderboard`
- `all`: All available channels

**Response**: `subscribed` message

**Example**:
```json
// Request
{
  "type": "subscribe",
  "channels": ["trading"]  // Subscribes to trades + pnl
}

// Response
{
  "type": "subscribed",
  "channels": ["trades", "pnl"],
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

### 3. Unsubscribe

Unsubscribe from a channel.

```json
{
  "type": "unsubscribe",
  "channel": "trades"
}
```

**Parameters**:
- `channel` (string): Channel name to unsubscribe from

**Response**: `unsubscribed` message

---

### 4. Auth (Future)

Authenticate with JWT token.

```json
{
  "type": "auth",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response**: `auth.success` or `auth.failure`

---

## Server → Client Messages

### System Messages

#### system.connected

Sent immediately after WebSocket connection is established.

```json
{
  "type": "system.connected",
  "data": {
    "client_id": "89db423b-cd68-4efd-85cf-1da7fc003465",
    "server_version": "2.0",
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

#### system.notification

System-wide notifications.

```json
{
  "type": "system.notification",
  "channel": "system",
  "data": {
    "message": "Trading engine started",
    "level": "info",  // info, warning, error
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

**Levels**:
- `info`: Informational message
- `warning`: Warning message
- `error`: Error message

---

#### heartbeat

Server heartbeat (sent every 30 seconds).

```json
{
  "type": "heartbeat",
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

#### pong

Response to client ping.

```json
{
  "type": "pong",
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

### Subscription Messages

#### subscribed

Confirmation of successful subscription.

```json
{
  "type": "subscribed",
  "channels": ["trades", "pnl"],
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

#### unsubscribed

Confirmation of successful unsubscription.

```json
{
  "type": "unsubscribed",
  "channel": "trades",
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

### Trading Messages

#### trade.executed

Sent when a trade is executed.

```json
{
  "type": "trade.executed",
  "channel": "trades",
  "data": {
    "trade_id": "550e8400-e29b-41d4-a716-446655440000",
    "pair": "BTC-USDT",
    "side": "buy",
    "price": 45000.50,
    "amount": 0.1,
    "total": 4500.05,
    "fee": 4.50,
    "status": "executed",
    "exchange": "kucoin",
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

**Fields**:
- `trade_id`: Unique trade identifier
- `pair`: Trading pair (e.g., "BTC-USDT")
- `side`: "buy" or "sell"
- `price`: Execution price
- `amount`: Amount traded
- `total`: Total value (price × amount)
- `fee`: Trading fee
- `status`: "executed", "pending", "cancelled"
- `exchange`: Exchange name
- `timestamp`: Execution time

---

#### trade.updated

Sent when a trade status changes.

```json
{
  "type": "trade.updated",
  "channel": "trades",
  "data": {
    "trade_id": "550e8400-e29b-41d4-a716-446655440000",
    "status": "filled",
    "filled_amount": 0.1,
    "remaining_amount": 0.0,
    "timestamp": "2026-01-24T13:00:05Z"
  },
  "timestamp": "2026-01-24T13:00:05Z"
}
```

---

#### trade.cancelled

Sent when a trade is cancelled.

```json
{
  "type": "trade.cancelled",
  "channel": "trades",
  "data": {
    "trade_id": "550e8400-e29b-41d4-a716-446655440000",
    "reason": "User cancelled",
    "timestamp": "2026-01-24T13:00:10Z"
  },
  "timestamp": "2026-01-24T13:00:10Z"
}
```

---

### P&L Messages

#### pnl.update

Real-time P&L updates.

```json
{
  "type": "pnl.update",
  "channel": "pnl",
  "data": {
    "realized_pnl": 150.25,
    "unrealized_pnl": 45.80,
    "total_pnl": 196.05,
    "daily_pnl": 75.50,
    "total_balance": 10196.05,
    "positions": [
      {
        "pair": "BTC-USDT",
        "side": "long",
        "entry_price": 44500.00,
        "current_price": 45000.50,
        "amount": 0.1,
        "unrealized_pnl": 50.05
      }
    ],
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

**Fields**:
- `realized_pnl`: Closed positions P&L
- `unrealized_pnl`: Open positions P&L
- `total_pnl`: Total P&L (realized + unrealized)
- `daily_pnl`: Today's P&L
- `total_balance`: Current account balance
- `positions`: Array of open positions

---

#### pnl.daily

Daily P&L summary (sent at end of day).

```json
{
  "type": "pnl.daily",
  "channel": "pnl",
  "data": {
    "date": "2026-01-24",
    "total_pnl": 150.25,
    "trades_count": 15,
    "winning_trades": 10,
    "losing_trades": 5,
    "win_rate": 66.67,
    "best_trade": 25.50,
    "worst_trade": -8.30
  },
  "timestamp": "2026-01-24T23:59:59Z"
}
```

---

### Future Messages (Coming Soon)

#### chat.message
```json
{
  "type": "chat.message",
  "channel": "chat",
  "data": {
    "user_id": "user123",
    "username": "trader1",
    "message": "BTC looking bullish!",
    "timestamp": "2026-01-24T13:00:00Z"
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

#### leaderboard.update
```json
{
  "type": "leaderboard.update",
  "channel": "leaderboard",
  "data": {
    "top_traders": [
      {
        "rank": 1,
        "username": "trader1",
        "pnl": 1500.50,
        "trades": 150
      }
    ]
  },
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

## HTTP Diagnostic Endpoints

### Get WebSocket Statistics

**Endpoint**: `GET /api/v1/ws/stats`

**Response**:
```json
{
  "hub": {
    "active_connections": 5,
    "total_connections": 127,
    "messages_sent": 1543,
    "messages_received": 892,
    "uptime_seconds": 3600
  },
  "channels": {
    "trades": 3,
    "pnl": 5,
    "system": 5,
    "chat": 0,
    "leaderboard": 0
  },
  "rooms": {
    "active_rooms": 2,
    "total_clients": 5,
    "empty_rooms": 0
  }
}
```

---

### Get Available Channels

**Endpoint**: `GET /api/v1/ws/channels`

**Response**:
```json
{
  "channels": [
    {
      "name": "trades",
      "description": "Trade execution events",
      "subscribers": 3,
      "message_types": ["trade.executed", "trade.updated", "trade.cancelled"]
    },
    {
      "name": "pnl",
      "description": "Profit & Loss updates",
      "subscribers": 5,
      "message_types": ["pnl.update", "pnl.daily"]
    },
    {
      "name": "system",
      "description": "System notifications",
      "subscribers": 5,
      "message_types": ["system.notification"]
    }
  ],
  "groups": {
    "trading": ["trades", "pnl"],
    "social": ["chat", "leaderboard"],
    "all": ["trades", "pnl", "system", "chat", "leaderboard", "narrator", "rounds", "votes"]
  }
}
```

---

### Get Active Rooms

**Endpoint**: `GET /api/v1/ws/rooms`

**Response**:
```json
{
  "rooms": [
    {
      "id": "room_btc_traders",
      "name": "BTC Traders",
      "clients": 15,
      "created_at": "2026-01-24T12:00:00Z"
    }
  ],
  "total": 1,
  "active_rooms": 1,
  "empty_rooms": 0,
  "total_clients": 15
}
```

---

## Error Handling

### Error Message Format

```json
{
  "type": "error",
  "error": "Invalid channel name",
  "code": "INVALID_CHANNEL",
  "timestamp": "2026-01-24T13:00:00Z"
}
```

### Error Codes

| Code | Description | Action |
|------|-------------|--------|
| `INVALID_CHANNEL` | Channel name doesn't exist | Check available channels |
| `UNAUTHORIZED` | Authentication required | Provide JWT token |
| `RATE_LIMIT` | Too many messages | Slow down sending |
| `INVALID_MESSAGE` | Malformed JSON | Fix message format |
| `SERVER_ERROR` | Internal server error | Retry connection |

---

## Rate Limits

| Operation | Limit | Window |
|-----------|-------|--------|
| Messages sent | 100 | 1 minute |
| Subscriptions | 20 | 1 minute |
| Connections | 10 | 1 minute |

**Exceeded Limit Response**:
```json
{
  "type": "error",
  "error": "Rate limit exceeded",
  "code": "RATE_LIMIT",
  "retry_after": 60,
  "timestamp": "2026-01-24T13:00:00Z"
}
```

---

## Connection Lifecycle

```
1. Connect
   ↓
2. Receive system.connected
   ↓
3. Subscribe to channels
   ↓
4. Receive subscribed confirmation
   ↓
5. Receive real-time messages
   ↓
6. Send ping every 25s
   ↓
7. Receive pong
   ↓
8. Disconnect (graceful or error)
   ↓
9. Auto-reconnect (if enabled)
   ↓
10. Re-subscribe to channels
```

---

## Best Practices

### Connection
- ✅ Implement automatic reconnection
- ✅ Re-subscribe after reconnection
- ✅ Handle network changes
- ✅ Show connection status to user

### Messages
- ✅ Validate message structure
- ✅ Handle unknown message types
- ✅ Parse JSON safely
- ✅ Log errors for debugging

### Performance
- ✅ Limit stored messages (e.g., last 50)
- ✅ Debounce rapid updates
- ✅ Use efficient data structures
- ✅ Dispose resources properly

### Security
- ✅ Use WSS in production
- ✅ Validate server certificates
- ✅ Don't log sensitive data
- ✅ Implement JWT when available

---

## Examples

### Complete Connection Flow

```dart
// 1. Connect
await wsService.connect();

// 2. Wait for system.connected
wsService.messages.listen((message) {
  if (message['type'] == 'system.connected') {
    print('Connected with ID: ${message['data']['client_id']}');
    
    // 3. Subscribe to channels
    wsService.subscribe(['trades', 'pnl']);
  }
});

// 4. Handle subscribed confirmation
if (message['type'] == 'subscribed') {
  print('Subscribed to: ${message['channels']}');
}

// 5. Handle real-time messages
if (message['type'] == 'trade.executed') {
  final trade = message['data'];
  print('Trade: ${trade['pair']} ${trade['side']} @ ${trade['price']}');
}
```

---

## Changelog

### v1.0 (January 24, 2026)
- Initial WebSocket implementation
- Core channels: trades, pnl, system
- Diagnostic endpoints
- Automatic reconnection support

### Upcoming v1.1
- JWT authentication
- Admin broadcast endpoint
- Rate limiting
- Chat and social features

---

**Support**: backend-team@example.com  
**Documentation**: https://docs.example.com/websocket  
**Status Page**: https://status.example.com
