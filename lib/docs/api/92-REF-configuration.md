# Trading MCP Environment Variables Configuration

This document provides a comprehensive reference for all environment variables used by the Trading MCP service. Variables are organized by category with descriptions, default values, and usage requirements.

## Table of Contents

1. [Core Server Configuration](#core-server-configuration)
2. [GoCryptoTrader Configuration](#gocryptotrader-configuration)
3. [KuCoin API Credentials](#kucoin-api-credentials)
4. [Risk Management Limits](#risk-management-limits)
5. [Hot Testing Configuration](#hot-testing-configuration)
6. [AI and LLM Configuration](#ai-and-llm-configuration)
7. [Sentiment Analysis APIs](#sentiment-analysis-apis)
8. [Database Configuration](#database-configuration)
9. [Valkey/Valkey Cache Configuration](#redisvalkey-cache-configuration)
10. [Logging Configuration](#logging-configuration)
11. [Monitoring and Metrics](#monitoring-and-metrics)
12. [Notification Configuration](#notification-configuration)
13. [WebSocket Configuration](#websocket-configuration)
14. [MCP Protocol Configuration](#mcp-protocol-configuration)
15. [Security Configuration](#security-configuration)
16. [Scalping Engine Configuration](#scalping-engine-configuration)

---

## Core Server Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `PORT` | Main server port | `10600` | No |
| `HOST` | Server host address | `0.0.0.0` | No |
| `ENVIRONMENT` | Environment name (development, staging, production) | `development` | No |
| `SERVER_MODE` | Server operational mode | `production` | No |
| `SERVER_PORT` | Alternative port configuration | `10600` | No |
| `SERVER_IP` | Override for local IP detection | (auto-detected) | No |
| `SERVER_READ_TIMEOUT` | HTTP read timeout in seconds | `30` | No |
| `SERVER_WRITE_TIMEOUT` | HTTP write timeout in seconds | `120` | No |
| `SERVER_IDLE_TIMEOUT` | HTTP idle timeout in seconds | `120` | No |
| `SERVER_MAX_HEADER_BYTES` | Maximum header size in bytes | `1048576` (1MB) | No |
| `GATEWAY_PORT` | API Gateway port | `9090` | No |

---

## GoCryptoTrader Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `GCT_ADDRESS` | GoCryptoTrader gRPC address | `localhost:9052` | **Yes** |
| `GCT_GRPC_ADDRESS` | Alternative gRPC address config | `localhost:9052` | No |
| `GCT_USERNAME` | GoCryptoTrader authentication username | `admin` | **Yes** |
| `GCT_PASSWORD` | GoCryptoTrader authentication password | `Password` | **Yes** |
| `GCT_TIMEOUT` | Connection timeout duration | `30s` | No |
| `GCT_CONFIG_FILE` | Path to GoCryptoTrader config file | `/root/.gocryptotrader/config.json` | No |
| `GCT_DATA_DIR` | GoCryptoTrader data directory | `/root/.gocryptotrader/data` | No |
| `GCT_LOG_LEVEL` | GoCryptoTrader log level | `INFO` | No |
| `GCT_LOG_FILE` | GoCryptoTrader log file path | `/root/.gocryptotrader/logs/gocryptotrader.log` | No |
| `GOCRYPTOTRADER_HTTP_ADDRESS` | HTTP API address | `http://localhost:9050` | No |
| `GOCRYPTOTRADER_GRPC_ADDRESS` | gRPC API address (Docker format) | `gocryptotrader:9052` | No |
| `GOCRYPTOTRADER_TLS_ENABLED` | Enable TLS for connections | `false` | No |

---

## KuCoin API Credentials

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `KUCOIN_API_KEY` | KuCoin API key | - | **Yes** (for trading) |
| `KUCOIN_API_SECRET` | KuCoin API secret | - | **Yes** (for trading) |
| `KUCOIN_API_PASSPHRASE` | KuCoin API passphrase | - | **Yes** (for trading) |
| `KUCOIN_PASSPHRASE` | Alternative passphrase variable | - | No |
| `KUCOIN_API_PASSWORD` | Alternative password variable | - | No |
| `KUCOIN_SANDBOX` | Enable sandbox/test mode | `true` | No |
| `KUCOIN_BASE_URL` | KuCoin API base URL | `https://api.kucoin.com` | No |
| `KUCOIN_SANDBOX_URL` | KuCoin sandbox URL | `https://openapi-sandbox.kucoin.com` | No |
| `KUCOIN_TIMEOUT` | Request timeout in seconds | `30` | No |
| `KUCOIN_MAX_RETRIES` | Maximum retry attempts | `3` | No |
| `KUCOIN_RETRY_DELAY` | Delay between retries in seconds | `1` | No |
| `KUCOIN_RATE_LIMIT_PER_MINUTE` | Rate limit per minute | `60` | No |

### KuCoin Risk Limits

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `KUCOIN_RISK_MAX_DAILY_ORDERS` | Maximum daily orders | `100` | No |
| `KUCOIN_RISK_MAX_ORDER_SIZE` | Maximum order size | `1000` | No |
| `KUCOIN_RISK_MAX_DAILY_VOLUME` | Maximum daily volume | `10000` | No |
| `KUCOIN_RISK_EMERGENCY_STOP_ENABLED` | Enable emergency stop | `true` | No |
| `KUCOIN_RISK_SUSPICIOUS_ACTIVITY_THRESHOLD` | Suspicious activity threshold | `50` | No |

---

## Risk Management Limits

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `MAX_ORDER_SIZE_USD` | Maximum order size in USD | `2.0` | No |
| `MAX_DAILY_LOSS_USD` | Maximum daily loss in USD | `5.0` | No |
| `MAX_POSITION_SIZE_USD` | Maximum position size in USD | `5.0` | No |
| `MAX_OPEN_ORDERS` | Maximum concurrent open orders | `3` | No |
| `RISK_MAX_ORDER_SIZE_USD` | Alternative max order size | `1000` | No |
| `RISK_MAX_DAILY_LOSS_USD` | Alternative max daily loss | `500` | No |
| `RISK_MAX_POSITION_SIZE_USD` | Alternative max position size | `5000` | No |
| `RISK_MAX_OPEN_ORDERS` | Alternative max open orders | `10` | No |
| `RISK_MAX_EXPOSURE_PER_PAIR_USD` | Maximum exposure per trading pair | `2000` | No |

---

## Hot Testing Configuration

Hot testing mode allows safe testing with real exchange APIs but controlled risk parameters.

### Core Hot Testing Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `HOT_TEST_MODE` | Enable hot testing mode | `true` | No |
| `HOT_TEST_DRY_RUN` | Execute orders in simulation only | `true` | No |
| `HOT_TEST_MAX_ORDER_SIZE` | Maximum order size for testing | `0.001` | No |
| `HOT_TEST_TIMEOUT` | Test timeout in seconds | `30` | No |
| `HOT_TEST_SYMBOLS` | Comma-separated list of allowed symbols | `BTC-USDT,ETH-USDT,LTC-USDT` | No |
| `HOT_TEST_PARALLEL_REQUESTS` | Maximum parallel test requests | `5` | No |

### Hot Testing Risk Manager

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `HOT_TEST_MAX_ORDER_SIZE_USD` | Maximum order size in USD for hot testing | `100.0` | No |
| `HOT_TEST_MAX_DAILY_ORDERS` | Maximum daily orders for hot testing | `50` | No |
| `HOT_TEST_MAX_DAILY_VOLUME_USD` | Maximum daily volume in USD | `1000.0` | No |
| `HOT_TEST_MAX_POSITION_SIZE_USD` | Maximum position size in USD | `500.0` | No |
| `HOT_TEST_MAX_PORTFOLIO_RISK_PCT` | Maximum portfolio risk percentage | `5.0` | No |
| `HOT_TEST_MIN_ORDER_SIZE_USD` | Minimum order size in USD | `10.0` | No |
| `HOT_TEST_MAX_LEVERAGE` | Maximum allowed leverage | `1.0` | No |
| `HOT_TEST_FORCE_TEST_MODE` | Force dry-run mode for all orders | `true` | No |
| `HOT_TEST_EMERGENCY_STOP_ENABLED` | Enable emergency stop feature | `true` | No |
| `HOT_TEST_ALLOWED_SYMBOLS` | Comma-separated allowed symbols | `BTC-USDT,ETH-USDT,BNB-USDT` | No |
| `HOT_TEST_BLOCKED_SYMBOLS` | Comma-separated blocked symbols | - | No |

### Hot Testing Monitoring

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `HOT_TEST_LOG_LEVEL` | Log level for hot testing | `INFO` | No |
| `HOT_TEST_DEBUG_LOGGING` | Enable debug logging | `true` | No |
| `HOT_TEST_MCP_LOGGING` | Enable MCP request/response logging | `true` | No |
| `HOT_TEST_METRICS` | Enable metrics collection | `true` | No |
| `HOT_TEST_METRICS_INTERVAL` | Metrics collection interval in seconds | `30` | No |
| `HOT_TEST_LOG_RETENTION` | Log retention in days | `7` | No |
| `HOT_TEST_WEBSOCKET` | Enable WebSocket notifications | `true` | No |
| `HOT_TEST_WEBSOCKET_PORT` | WebSocket port for hot testing | `8081` | No |

---

## AI and LLM Configuration

### Google Gemini

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `GOOGLE_API_KEY` | Google Gemini API key | - | No (enables LLM) |

### OpenAI

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `OPENAI_API_KEY` | OpenAI API key | - | No (enables LLM) |

### Anthropic

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `ANTHROPIC_API_KEY` | Anthropic Claude API key | - | No (enables LLM) |

### Kimi AI Bot

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `AI_KIMI_ID` | Kimi bot identifier | - | No |
| `AI_KIMI_API_KEY` | Kimi API key | - | No |

---

## Sentiment Analysis APIs

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `CRYPTOPANIC_API_KEY` | CryptoPanic news API key | - | No |
| `TWITTER_API_KEY` | Twitter/X API key for sentiment | - | No |
| `REDDIT_API_KEY` | Reddit API key for sentiment | - | No |

---

## Database Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `DATABASE_HOST` | PostgreSQL host | `localhost` | No |
| `DATABASE_PORT` | PostgreSQL port | `5432` | No |
| `DATABASE_USER` | Database username | `postgres` | No |
| `DATABASE_PASSWORD` | Database password | - | No |
| `DATABASE_NAME` | Database name | `trading_mcp` | No |
| `DATABASE_SSL_MODE` | SSL mode for database | `disable` | No |

---

## Valkey/Valkey Cache Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `REDIS_HOST` | Valkey/Valkey host | `localhost` | No |
| `REDIS_PORT` | Valkey/Valkey port | `6379` | No |
| `REDIS_PASSWORD` | Valkey/Valkey password | - | No |
| `REDIS_DB` | Valkey database number | `0` | No |

---

## Logging Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `LOG_LEVEL` | Log level (debug, info, warn, error) | `info` | No |
| `LOG_FORMAT` | Log format (json, text) | `json` | No |
| `LOG_OUTPUT` | Log output destination (stdout, file, both) | `stdout` | No |
| `LOG_FILE` | Log file path | `logs/trading-mcp.log` | No |

---

## Monitoring and Metrics

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `PROMETHEUS_ENABLED` | Enable Prometheus metrics | `true` | No |
| `PROMETHEUS_PORT` | Prometheus metrics port | `9090` | No |
| `METRICS_ENABLED` | Enable general metrics collection | `true` | No |
| `MONITORING_PROMETHEUS_PORT` | Alternative Prometheus port config | `10601` | No |
| `MONITORING_HEALTH_CHECK` | Enable health check endpoint | `true` | No |
| `MONITORING_METRICS_ENABLED` | Enable monitoring metrics | `true` | No |
| `ENABLE_HFT_METRICS` | Enable high-frequency trading metrics | `true` | No |

---

## Notification Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `TELEGRAM_BOT_TOKEN` | Telegram bot token for notifications | - | No |
| `TELEGRAM_CHAT_ID` | Telegram chat ID for notifications | - | No |
| `NOTIFICATIONS_ENABLED` | Enable notification system | `true` | No |
| `NOTIFICATIONS_WEBHOOK_URL` | Generic webhook URL | - | No |
| `NOTIFICATIONS_SLACK_WEBHOOK_URL` | Slack webhook URL | - | No |

---

## WebSocket Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `WEBSOCKET_ENABLED` | Enable WebSocket connections | `true` | No |
| `WEBSOCKET_MAX_CONNECTIONS` | Maximum WebSocket connections | `1000` | No |

---

## MCP Protocol Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `MCP_SERVER_HOST` | MCP server host | `0.0.0.0` | No |
| `MCP_SERVER_PORT` | MCP server port | `10600` | No |
| `MCP_SERVER_MODE` | MCP server mode (sandbox, production) | `sandbox` | No |
| `MCP_SERVER_PROTOCOL` | MCP protocol (stdio, http) | `stdio` | No |
| `MCP_VERSION` | MCP protocol version | `2024-11-05` | No |
| `MCP_SERVER_NAME` | MCP server name | `trading-mcp` | No |
| `MCP_LOG_REQUESTS` | Log MCP requests | `false` | No |
| `MCP_LOG_RESPONSES` | Log MCP responses | `false` | No |

---

## Security Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `JWT_SECRET` | JWT authentication secret | - | **Yes** (for auth) |
| `KONG_JWT_SECRET` | Kong Gateway JWT secret | (default Kong secret) | No |
| `ENABLE_JWT_AUTH` | Enable JWT authentication | `true` | No |
| `CONFIG_ENCRYPTION_KEY` | Base64-encoded 32-byte encryption key | (auto-generated) | No (prod recommended) |

---

## Scalping Engine Configuration

These are typically set via config files but can be overridden via viper's environment binding.

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `SCALPING_ENABLED` | Enable scalping engine | `true` | No |
| `SCALPING_AUTO_START` | Auto-start scalping on boot | `false` | No |
| `SCALPING_EXCHANGE` | Default exchange for scalping | `kucoin` | No |
| `SCALPING_PAIRS` | Comma-separated trading pairs | `BTC-USDT,ETH-USDT,DOGE-USDT` | No |

---

## Audit Configuration

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `AUDIT_ENABLED` | Enable audit logging | `true` | No |
| `AUDIT_LOG_FILE` | Audit log file path | `logs/audit.log` | No |

---

## Quick Start Example

Create a `.env` file with the minimum required variables:

```bash
# Required - GoCryptoTrader
GCT_ADDRESS=localhost:9052
GCT_USERNAME=admin
GCT_PASSWORD=your_password_here

# Required for trading - KuCoin
KUCOIN_API_KEY=your_api_key
KUCOIN_API_SECRET=your_api_secret
KUCOIN_API_PASSPHRASE=your_passphrase

# Recommended for production
JWT_SECRET=your_secure_jwt_secret
KUCOIN_SANDBOX=false

# Optional - AI Features
GOOGLE_API_KEY=your_google_api_key

# Optional - Hot Testing (for safe testing)
HOT_TEST_MODE=true
HOT_TEST_DRY_RUN=true
HOT_TEST_MAX_ORDER_SIZE=0.001
```

---

## Notes

1. **Security**: Never commit `.env` files with real credentials to version control.
2. **Sandbox Mode**: Use `KUCOIN_SANDBOX=true` for initial testing.
3. **Hot Testing**: Enable `HOT_TEST_DRY_RUN=true` to simulate orders without execution.
4. **AI Features**: Require API keys from respective providers (Google, OpenAI, Anthropic).
5. **Viper Integration**: Many variables can be set via config files or environment variables using viper's `AutomaticEnv()` with underscore replacement (e.g., `database.host` = `DATABASE_HOST`).

---

## Configuration Files

The service also supports YAML configuration files in these locations:
- `./configs/mcp-trading/config.yaml` (primary)
- `./configs/config.yaml`
- `./config/config.yaml`
- `/etc/trading-mcp/config.yaml`

Environment variables take precedence over config file values.
