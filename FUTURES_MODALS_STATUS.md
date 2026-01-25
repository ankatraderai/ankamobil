# Futures Calculator Modals - Estado Actual

## ✅ Cambios Completados

### 1. showModalBottomSheet Implementado
Los 3 métodos de apertura de calculadoras ahora usan `showModalBottomSheet` en lugar de `showDialog`:

```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  isDismissible: true,
  enableDrag: true,
  backgroundColor: Colors.transparent,
  builder: (context) => Container(
    height: MediaQuery.of(context).size.height * 0.85,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
    ),
    child: _CalculatorDialog(...),
  ),
);
```

**Características:**
- ✅ Ocupa 85% de la altura de la pantalla
- ✅ Esquinas redondeadas superiores (20px)
- ✅ Fondo transparente con overlay
- ✅ Draggable (se puede arrastrar para cerrar)
- ✅ Ancho completo de la pantalla

### 2. Calculadoras Afectadas
- Position Size Calculator
- Liquidation Calculator
- Funding Rate Calculator

## ⚠️ Pendiente de Optimización

### Widgets Internos Todavía Usan AlertDialog

Aunque el modal ahora es de pantalla completa, los widgets internos (`_PositionSizeCalculatorDialog`, `_LiquidationCalculatorDialog`, `_FundingRateCalculatorDialog`) todavía retornan `AlertDialog`, lo que limita el ancho del contenido.

**Código Actual (líneas 1517, 1695, 1871):**
```dart
return AlertDialog(
  title: Row(...),
  content: SingleChildScrollView(...),
  actions: [...]
);
```

**Debería ser:**
```dart
return Column(
  children: [
    // Handle bar para drag
    Container(...),
    
    // Título con símbolo
    Padding(...),
    
    // Contenido scrollable
    Expanded(
      child: SingleChildScrollView(...),
    ),
    
    // Botón fijo en la parte inferior
    Container(
      padding: EdgeInsets.fromLTRB(...),
      child: FilledButton(...),
    ),
  ],
);
```

## 📋 Próximos Pasos para Completar

### Paso 1: Reemplazar AlertDialog por Column
Para cada una de las 3 calculadoras, reemplazar el `AlertDialog` por un `Column` con:

1. **Handle bar** (barra de arrastre visual)
2. **Título centrado** con chip del símbolo
3. **Contenido Expanded** con SingleChildScrollView
4. **Botón fijo** en la parte inferior con padding del notch

### Paso 2: Mejorar Inputs
- Agregar `prefixIcon` a cada TextField
- Usar `OutlineInputBorder` con borderRadius de 12px
- Mejorar spacing entre campos

### Paso 3: Mejorar Resultados
- Contenedor con ancho completo (`width: double.infinity`)
- Mejor visualización de warnings
- Iconos más grandes y coloridos

## 🎨 Diseño Objetivo (Estilo TikTok)

```
┌─────────────────────────────────┐
│         ━━━━━━━━                │ ← Handle bar
│                                 │
│  Position Size Calculator 🪙    │ ← Título + Chip
│                                 │
│  ┌─────────────────────────┐   │
│  │ 💰 Account Balance      │   │ ← Input con icono
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ % Risk                  │   │
│  └─────────────────────────┘   │
│                                 │
│  ... más inputs ...            │
│                                 │
│  ┌─────────────────────────┐   │
│  │ ✅ Results              │   │ ← Resultados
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

## 🔧 Código de Referencia

### Handle Bar
```dart
Container(
  margin: const EdgeInsets.only(top: 12, bottom: 8),
  width: 40,
  height: 4,
  decoration: BoxDecoration(
    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
    borderRadius: BorderRadius.circular(2),
  ),
)
```

### Título con Chip
```dart
Padding(
  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        'Position Size Calculator',
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(width: 12),
      Chip(
        label: Text(symbol),
        backgroundColor: theme.colorScheme.primaryContainer,
        avatar: const Icon(Icons.currency_bitcoin, size: 16),
        visualDensity: VisualDensity.compact,
      ),
    ],
  ),
)
```

### Botón Fijo Inferior
```dart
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
)
```

## 📊 Estado Actual vs Objetivo

| Aspecto | Estado Actual | Objetivo |
|---------|---------------|----------|
| Modal Type | ✅ BottomSheet | ✅ BottomSheet |
| Altura | ✅ 85% pantalla | ✅ 85% pantalla |
| Ancho | ⚠️ Limitado por AlertDialog | ✅ Ancho completo |
| Handle Bar | ❌ No | ✅ Sí |
| Botón Inferior | ⚠️ En actions | ✅ Fijo en bottom |
| Inputs | ⚠️ Básicos | ✅ Con iconos |
| Resultados | ⚠️ Compactos | ✅ Ancho completo |

## 🚀 Beneficios al Completar

1. **UX Móvil Mejorada**: Diseño optimizado para uso con una mano
2. **Visual Moderno**: Estilo TikTok/Instagram que los usuarios conocen
3. **Mejor Legibilidad**: Contenido de ancho completo, no comprimido
4. **Feedback Visual**: Handle bar indica que se puede arrastrar
5. **Botón Accesible**: Siempre visible en la parte inferior

## 📝 Notas

- Los cambios actuales ya mejoran significativamente la UX
- El modal ahora ocupa toda la pantalla y es draggable
- Solo falta optimizar el contenido interno para aprovechar todo el ancho
- La funcionalidad actual está 100% operativa
