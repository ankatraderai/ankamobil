# Integración del Selector de Par de Monedas Global

## Resumen

Se ha integrado exitosamente el **selector de par de monedas (trading pair selector)** como un componente global disponible en todas las pantallas de la aplicación.

## Componentes Principales

### 1. **SymbolSelector Widget** (`lib/widgets/symbol_selector.dart`)
- Widget reutilizable con dos modos: compacto y completo
- Permite seleccionar símbolo (BTC-USDT, ETH-USDT, etc.)
- Permite seleccionar exchange (kucoin, binance, okx, bybit)
- Incluye búsqueda de símbolos
- Modal bottom sheet para selección intuitiva

### 2. **Providers Globales** (`lib/providers/selected_symbol_provider.dart`)
- `selectedSymbolProvider`: Mantiene el símbolo seleccionado globalmente
- `selectedExchangeProvider`: Mantiene el exchange seleccionado globalmente
- `SymbolInfo`: Clase helper con información del símbolo y lista de símbolos populares

### 3. **Trading Pairs Provider** (`lib/providers/trading_pairs_provider.dart`)
- `activePairsProvider`: Lista de pares activos en el scalping engine
- `availablePairsProvider`: Pares disponibles por exchange
- `selectedTradingPairProvider`: Par seleccionado para vista detallada
- `supportedExchangesProvider`: Lista de exchanges soportados

## Integración en MainScreen

El selector se ha agregado en `lib/screens/main_screen.dart` como una barra global que aparece en todas las pantallas principales:

```dart
body: Column(
  children: [
    // Global Symbol Selector - Available across all screens
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SymbolSelector(
        compact: true,
        showExchange: true,
        onSymbolChanged: () {
          // Trigger refresh on screens that depend on symbol
          setState(() {});
        },
      ),
    ),
    // Main content
    Expanded(
      child: PageView(...),
    ),
  ],
),
```

## Ejemplo de Uso en Pantallas

### Antes (Selector Local):
```dart
class _ScalpingScreenState extends ConsumerState<ScalpingScreen> {
  String _selectedSymbol = 'BTC-USDT';
  final String _selectedExchange = 'kucoin';
  
  // ... código usando _selectedSymbol y _selectedExchange
}
```

### Después (Selector Global):
```dart
class _ScalpingScreenState extends ConsumerState<ScalpingScreen> {
  @override
  Widget build(BuildContext context) {
    // Obtener símbolo y exchange del provider global
    final selectedSymbol = ref.watch(selectedSymbolProvider);
    final selectedExchange = ref.watch(selectedExchangeProvider);
    
    // Usar en cualquier parte del widget
    final params = ScalpingOpportunityParams(
      exchange: selectedExchange,
      pair: selectedSymbol,
    );
    // ...
  }
}
```

## Pantallas Actualizadas

### ✅ ScalpingScreen (`lib/screens/scalping_screen.dart`)
- Eliminado selector local de símbolos
- Ahora usa `selectedSymbolProvider` y `selectedExchangeProvider`
- El título del AppBar muestra el símbolo seleccionado
- Todos los métodos actualizados para usar el provider global

### ✅ MultiTimeframeScreen
- Ya estaba usando el `SymbolSelector` en modo compacto
- Continúa funcionando correctamente

## Pantallas que Pueden Beneficiarse

Las siguientes pantallas pueden actualizarse para usar el selector global:

1. **PortfolioOverviewScreen** - Para filtrar por símbolo específico
2. **TechnicalIndicatorsScreen** - Ya recibe símbolo como parámetro, puede usar el global
3. **FuturesPositionsScreen** - Para filtrar posiciones por símbolo
4. **StopLossManagementScreen** - Para gestionar stop-loss de símbolo específico
5. **DashboardScreen** - Para mostrar métricas del símbolo seleccionado

## Cómo Usar en Nuevas Pantallas

### 1. Importar el Provider
```dart
import '../providers/selected_symbol_provider.dart';
```

### 2. Leer el Símbolo Seleccionado
```dart
// En el método build o cualquier método del widget
final selectedSymbol = ref.watch(selectedSymbolProvider);
final selectedExchange = ref.watch(selectedExchangeProvider);
```

### 3. Reaccionar a Cambios
```dart
// El widget se reconstruirá automáticamente cuando cambie el símbolo
ref.listen(selectedSymbolProvider, (previous, next) {
  // Ejecutar lógica cuando cambia el símbolo
  _loadDataForSymbol(next);
});
```

### 4. Cambiar el Símbolo Programáticamente
```dart
// Cambiar el símbolo desde código
ref.read(selectedSymbolProvider.notifier).setSymbol('ETH-USDT');

// Cambiar el exchange
ref.read(selectedExchangeProvider.notifier).setExchange('binance');
```

## Símbolos Disponibles

Por defecto, el selector incluye estos símbolos populares:
- BTC-USDT
- ETH-USDT
- BNB-USDT
- ADA-USDT
- SOL-USDT
- XRP-USDT
- DOT-USDT
- DOGE-USDT
- AVAX-USDT
- MATIC-USDT
- LINK-USDT
- UNI-USDT
- LTC-USDT
- BCH-USDT
- ATOM-USDT

## Exchanges Soportados

- kucoin (por defecto)
- binance
- okx
- bybit
- coinbase

## Beneficios de la Integración

1. **Consistencia**: Un solo lugar para seleccionar el par de trading
2. **Persistencia**: El símbolo seleccionado se mantiene al navegar entre pantallas
3. **Simplicidad**: No es necesario pasar el símbolo como parámetro entre pantallas
4. **Reactividad**: Todas las pantallas se actualizan automáticamente al cambiar el símbolo
5. **UX Mejorada**: Selector siempre visible y accesible

## Notas Técnicas

- El selector usa `StateNotifier` de Riverpod para gestión de estado
- El estado persiste durante toda la sesión de la app
- El selector compacto ocupa mínimo espacio en la UI
- Incluye búsqueda para encontrar símbolos rápidamente
- Diseño responsive que se adapta al tema de la app

## Próximos Pasos Sugeridos

1. Actualizar más pantallas para usar el selector global
2. Agregar persistencia del símbolo seleccionado (SharedPreferences)
3. Integrar con favoritos de usuario
4. Agregar historial de símbolos recientes
5. Sincronizar con el backend para obtener lista dinámica de pares disponibles
