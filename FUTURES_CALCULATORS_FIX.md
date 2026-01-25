# Futures Calculators - Fix Completo

## Problemas Resueltos

### 1. ❌ Error: `ref.listen` fuera del método `build`

**Error Original:**
```
Exception caught by scheduler library
ref.listen can only be used within the build method of a ConsumerWidget
Failed assertion: line 600 pos 7: 'debugDoingBuild'
```

**Causa:** 
- Estabas usando `ref.listen()` en `initState()` con `WidgetsBinding.instance.addPostFrameCallback`
- Riverpod requiere que `ref.listen` se use SOLO dentro del método `build()`

**Solución:**
- ✅ Eliminado `_setupWebSocketListeners()` de `initState()`
- ✅ Movido `ref.listen()` directamente al método `build()`
- ✅ Los listeners ahora se configuran correctamente en cada rebuild

**Código Corregido:**
```dart
@override
Widget build(BuildContext context) {
  final positionsAsync = ref.watch(futuresPositionsProvider(exchange: _selectedExchange));
  final wsConnectionStatus = ref.watch(websocketConnectionStateProvider);

  // Setup WebSocket listeners in build method (Riverpod requirement)
  ref.listen(positionUpdatesStreamProvider, (previous, next) {
    next.whenData((positionUpdate) {
      ref.invalidate(futuresPositionsProvider(exchange: _selectedExchange));
    });
  });

  ref.listen(tradeExecutionStreamProvider, (previous, next) {
    next.whenData((tradeUpdate) {
      ref.invalidate(futuresPositionsProvider(exchange: _selectedExchange));
    });
  });
  
  // ... resto del build
}
```

---

### 2. ❌ Calculadoras usando datos hardcodeados

**Problema Original:**
- Las 3 calculadoras (Position Size, Liquidation, Funding Rate) usaban valores por defecto fijos
- NO tomaban datos de las posiciones reales del usuario
- Siempre mostraban: BTC-USDT, $10,000, leverage 10x, etc.

**Datos Hardcodeados Anteriores:**
```dart
// ❌ ANTES - Valores fijos
final accountBalanceController = TextEditingController(text: '10000');
final entryPriceController = TextEditingController(text: '50000');
final leverageController = TextEditingController(text: '10');
// Siempre usaba 'BTC-USDT' hardcodeado
```

**Solución Implementada:**

#### A) Position Size Calculator
```dart
Widget _buildPositionSizeCalculator() {
  final positionsAsync = ref.watch(futuresPositionsProvider(exchange: _selectedExchange));
  
  // ✅ Obtener datos de la primera posición real
  final firstPosition = positionsAsync.whenOrNull(
    data: (response) => response.positions.isNotEmpty ? response.positions.first : null,
  );

  // ✅ Usar datos reales o defaults como fallback
  final accountBalanceController = TextEditingController(
    text: firstPosition?.margin.toString() ?? '10000'
  );
  final entryPriceController = TextEditingController(
    text: firstPosition?.entryPrice.toString() ?? '50000'
  );
  final leverageController = TextEditingController(
    text: firstPosition?.leverage.toString() ?? '10'
  );
  // ...
}
```

#### B) Liquidation Calculator
```dart
Widget _buildLiquidationCalculator() {
  final positionsAsync = ref.watch(futuresPositionsProvider(exchange: _selectedExchange));
  
  final firstPosition = positionsAsync.whenOrNull(
    data: (response) => response.positions.isNotEmpty ? response.positions.first : null,
  );

  // ✅ Datos reales de la posición
  final entryPriceController = TextEditingController(
    text: firstPosition?.entryPrice.toString() ?? '50000'
  );
  final positionSizeController = TextEditingController(
    text: firstPosition?.size.toString() ?? '0.1'
  );
  final leverageController = TextEditingController(
    text: firstPosition?.leverage.toString() ?? '10'
  );
}
```

#### C) Funding Rate Calculator
```dart
Widget _buildFundingRateCalculator() {
  final positionsAsync = ref.watch(futuresPositionsProvider(exchange: _selectedExchange));
  
  final firstPosition = positionsAsync.whenOrNull(
    data: (response) => response.positions.isNotEmpty ? response.positions.first : null,
  );

  // ✅ Calcular valor real de la posición
  final positionSizeController = TextEditingController(
    text: firstPosition?.size.toString() ?? '0.5'
  );
  final positionValueController = TextEditingController(
    text: firstPosition != null
      ? (firstPosition.size * firstPosition.currentPrice).toStringAsFixed(0)
      : '25000'
  );
}
```

---

### 3. ✅ Símbolos y Sides Dinámicos

**Mejoras Adicionales:**

#### A) Pasar símbolo real a los diálogos
```dart
void _showPositionSizeCalculatorDialog(...) {
  // ✅ Obtener símbolo de la posición actual
  final symbol = positionsAsync.whenOrNull(
    data: (response) => response.positions.isNotEmpty 
      ? response.positions.first.symbol 
      : null,
  ) ?? 'BTC-USDT';

  showDialog(
    context: context,
    builder: (context) => _PositionSizeCalculatorDialog(
      // ...
      symbol: symbol, // ✅ Símbolo real
    ),
  );
}
```

#### B) Usar side real (long/short)
```dart
void _showLiquidationCalculatorDialog(...) {
  final firstPosition = positionsAsync.whenOrNull(...);
  final symbol = firstPosition?.symbol ?? 'BTC-USDT';
  final side = firstPosition?.side ?? 'long'; // ✅ Side real

  showDialog(
    context: context,
    builder: (context) => _LiquidationCalculatorDialog(
      // ...
      symbol: symbol,
      initialSide: side, // ✅ Inicializar con side correcto
    ),
  );
}
```

#### C) Mostrar símbolo en el título del diálogo
```dart
@override
Widget build(BuildContext context) {
  return AlertDialog(
    title: Row(
      children: [
        const Text('Position Size Calculator'),
        const Spacer(),
        Chip(
          label: Text(widget.symbol), // ✅ Mostrar símbolo actual
          backgroundColor: theme.colorScheme.primaryContainer,
        ),
      ],
    ),
    // ...
  );
}
```

---

## Resumen de Cambios

### ✅ Archivos Modificados
- `lib/screens/futures_positions_screen.dart`

### ✅ Funcionalidades Corregidas

1. **WebSocket Listeners**
   - Movidos de `initState()` a `build()`
   - Eliminado error de Riverpod assertion

2. **Position Size Calculator**
   - Usa `margin` real de la posición
   - Usa `entryPrice` real
   - Usa `leverage` real
   - Usa `symbol` real (no hardcoded)

3. **Liquidation Calculator**
   - Usa `entryPrice` real
   - Usa `size` real
   - Usa `leverage` real
   - Usa `side` real (long/short)
   - Usa `symbol` real

4. **Funding Rate Calculator**
   - Usa `size` real
   - Calcula `positionValue` real (size × currentPrice)
   - Usa `side` real
   - Usa `symbol` real

5. **UI Improvements**
   - Chip con símbolo en título de cada calculadora
   - Side inicial correcto en segmented buttons
   - Valores pre-llenados con datos reales

---

## Comportamiento Actual

### Con Posiciones Abiertas
```
Usuario tiene: DOGEUSDTM LONG 10x, Entry: 0.3245, Size: 1000

Position Size Calculator:
  ✅ Account Balance: [margin de la posición]
  ✅ Entry Price: 0.3245
  ✅ Leverage: 10
  ✅ Symbol: DOGEUSDTM

Liquidation Calculator:
  ✅ Entry Price: 0.3245
  ✅ Position Size: 1000
  ✅ Leverage: 10
  ✅ Side: LONG (pre-seleccionado)
  ✅ Symbol: DOGEUSDTM

Funding Rate Calculator:
  ✅ Position Size: 1000
  ✅ Position Value: $324.50 (calculado)
  ✅ Side: LONG (pre-seleccionado)
  ✅ Symbol: DOGEUSDTM
```

### Sin Posiciones Abiertas
```
✅ Usa valores por defecto razonables:
  - BTC-USDT
  - $10,000 balance
  - Leverage 10x
  - Side: long
```

---

## Testing

### Verificar que funciona:

1. **Abrir pantalla de Futures Positions**
   - ✅ No debe mostrar error de `ref.listen`
   - ✅ Debe cargar posiciones correctamente

2. **Abrir Calculator Tab**
   - ✅ Debe mostrar 3 calculadoras

3. **Con posiciones abiertas:**
   - ✅ Abrir Position Size Calculator → debe mostrar datos de tu posición
   - ✅ Abrir Liquidation Calculator → debe mostrar datos de tu posición
   - ✅ Abrir Funding Rate Calculator → debe mostrar datos de tu posición
   - ✅ Verificar que el símbolo en el chip sea correcto (ej: DOGEUSDTM)

4. **Sin posiciones abiertas:**
   - ✅ Debe usar valores por defecto (BTC-USDT, etc.)

---

## Logs Esperados

Ahora cuando uses las calculadoras, verás en los logs:

```
💡 Tool: calculate_position_size
💡 Arguments: {
  account_balance: [VALOR REAL DE TU POSICIÓN],
  entry_price: [PRECIO REAL DE TU POSICIÓN],
  leverage: [LEVERAGE REAL DE TU POSICIÓN],
  pair: [SÍMBOLO REAL DE TU POSICIÓN]
}
```

En lugar de siempre ver valores hardcodeados como antes.

---

## Conclusión

✅ **Error de Riverpod:** Resuelto
✅ **Datos hardcodeados:** Reemplazados con datos reales
✅ **Símbolos dinámicos:** Implementado
✅ **Sides correctos:** Implementado
✅ **UI mejorada:** Chips con símbolos en títulos

Ahora las calculadoras usan **datos reales de tus posiciones** y el error de `ref.listen` está completamente resuelto.
