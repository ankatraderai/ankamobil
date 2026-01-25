# TODO: Completar Optimización de Modales

## 🎯 Objetivo
Reemplazar los 3 `AlertDialog` por widgets `Column` de ancho completo para aprovechar todo el espacio del modal.

## 📍 Ubicación
**Archivo:** `lib/screens/futures_positions_screen.dart`

**Líneas a modificar:**
- Línea 1517: Position Size Calculator
- Línea 1695: Liquidation Calculator
- Línea 1871: Funding Rate Calculator

## 🔧 Cambios Necesarios

### Paso 1: Cambiar `AlertDialog` por `Column`

**ANTES:**
```dart
return AlertDialog(
  title: Row(...),
  content: SingleChildScrollView(...),
  actions: [...]
);
```

**DESPUÉS:**
```dart
return Column(
  children: [
    // Handle bar
    // Title
    // Content (Expanded)
    // Button (fixed bottom)
  ],
);
```

### Paso 2: Estructura Completa

```dart
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final bottomPadding = MediaQuery.of(context).padding.bottom;

  return Column(
    children: [
      // 1. Handle bar para drag
      Container(
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      
      // 2. Título con chip del símbolo
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Position Size Calculator', // O el título correspondiente
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 12),
            Chip(
              label: Text(widget.symbol),
              backgroundColor: theme.colorScheme.primaryContainer,
              avatar: const Icon(Icons.currency_bitcoin, size: 16),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
      
      // 3. Contenido scrollable (Expanded para ocupar espacio disponible)
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Aquí va todo el contenido que estaba en "content:"
              // TextField con decoración mejorada:
              TextField(
                controller: widget.accountBalanceController,
                decoration: InputDecoration(
                  labelText: 'Account Balance (\$)',
                  prefixIcon: const Icon(Icons.account_balance_wallet),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              // ... más TextFields ...
              
              // Resultados con ancho completo
              if (_result != null) ...[
                Container(
                  width: double.infinity, // ← IMPORTANTE: ancho completo
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Resultados...
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 100), // Espacio para el botón
            ],
          ),
        ),
      ),
      
      // 4. Botón fijo en la parte inferior
      Container(
        padding: EdgeInsets.fromLTRB(
          24, 12, 24, 
          bottomPadding > 0 ? bottomPadding : 24
        ),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton.icon(
            onPressed: _isCalculating ? null : _calculate,
            icon: const Icon(Icons.calculate),
            label: const Text('Calculate'),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
```

## 📝 Notas Importantes

### Para Position Size Calculator (línea 1517)
- Título: 'Position Size Calculator'
- Icono: `Icons.currency_bitcoin`
- 5 TextFields: Account Balance, Risk %, Entry Price, Stop Loss, Leverage

### Para Liquidation Calculator (línea 1695)
- Título: 'Liquidation Calculator'
- Icono: `Icons.security`
- 3 TextFields: Entry Price, Position Size, Leverage
- Agregar SegmentedButton para LONG/SHORT

### Para Funding Rate Calculator (línea 1871)
- Título: 'Funding Rate Calculator'
- Icono: `Icons.schedule`
- 2 TextFields: Position Size, Position Value
- Agregar SegmentedButton para LONG/SHORT

## ✅ Checklist

- [ ] Reemplazar AlertDialog por Column en Position Size Calculator (línea 1517)
- [ ] Reemplazar AlertDialog por Column en Liquidation Calculator (línea 1695)
- [ ] Reemplazar AlertDialog por Column en Funding Rate Calculator (línea 1871)
- [ ] Agregar handle bar en los 3
- [ ] Mejorar TextFields con prefixIcon y OutlineInputBorder
- [ ] Asegurar que los contenedores de resultados tengan `width: double.infinity`
- [ ] Mover botones de actions a la parte inferior fija
- [ ] Probar en dispositivo que se vea de ancho completo
- [ ] Verificar que el drag funcione correctamente

## 🎨 Resultado Esperado

```
┌─────────────────────────────────┐
│         ━━━━━━━━                │ ← Handle bar
│                                 │
│  Position Size Calculator 🪙    │ ← Título centrado + Chip
│                                 │
│  ┌─────────────────────────┐   │
│  │ 💰 Account Balance      │   │ ← Input con icono
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ % Risk                  │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ ✅ Results              │   │ ← Resultados ancho completo
│  │ Position Size: 0.2      │   │
│  │ Margin: $1000           │   │
│  └─────────────────────────┘   │
│                                 │
├─────────────────────────────────┤
│  ┌─────────────────────────┐   │
│  │    🧮 Calculate         │   │ ← Botón fijo
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

## 🚀 Beneficios

1. **Ancho completo** - Aprovecha todo el espacio del modal
2. **Handle bar visual** - Indica que se puede arrastrar
3. **Mejor UX** - Inputs más grandes y fáciles de tocar
4. **Botón accesible** - Siempre visible en la parte inferior
5. **Diseño moderno** - Estilo TikTok/Instagram

## 📚 Referencias

- Ver `FUTURES_MODALS_STATUS.md` para más detalles
- Ver `FUTURES_MODALS_FINAL_STATUS.md` para el estado actual
