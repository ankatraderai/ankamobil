# Análisis de Pantalla de Indicadores Técnicos - Verificación de Endpoints

## Fecha
2026-01-24

## Resumen Ejecutivo

Se ha analizado la pantalla de Indicadores Técnicos (`lib/screens/technical_indicators_screen.dart`) para verificar que todos los endpoints necesarios estén disponibles en el backend.

**Resultado:** ✅ **TODOS LOS ENDPOINTS ESTÁN DISPONIBLES Y FUNCIONANDO**

## Funcionalidades de la Pantalla

La pantalla de Indicadores Técnicos tiene 4 tabs principales:

### 1. Tab "Indicators" - Indicadores Técnicos
Muestra indicadores técnicos calculados:
- **RSI (Relative Strength Index)**
- **MACD (Moving Average Convergence Divergence)**

### 2. Tab "Patterns" - Patrones Técnicos
Muestra patrones detectados en el gráfico:
- Head and Shoulders
- Double Top/Bottom
- Triangles
- Flags, Pennants
- Wedges
- Etc.

### 3. Tab "Levels" - Niveles de Soporte/Resistencia
Muestra niveles clave de precio:
- Niveles de Soporte
- Niveles de Resistencia
- Fuerza del nivel
- Número de toques

### 4. Tab "Signals" - Señales de Trading
Muestra señales de compra/venta generadas:
- Señales BUY/SELL
- Precio de entrada
- Stop Loss
- Take Profit targets
- Risk/Reward ratio

## Verificación de Endpoints

### ✅ 1. RSI (Relative Strength Index)

**Endpoint MCP:** `calculate_rsi`

**Implementación Flutter:**
```dart
Future<Map<String, dynamic>> calculateRSI({
  required String symbol,
  String exchange = 'kucoin',
  String timeframe = '1h',
  int period = 14,
}) async {
  return callTool(
    toolName: 'calculate_rsi',
    arguments: {
      'pair': symbol,
      'exchange': exchange,
      'timeframe': timeframe,
      'period': period,
    },
  );
}
```

**Ubicación en código:**
- `lib/services/mcp_service.dart` líneas ~500-515
- Llamado desde `lib/screens/technical_indicators_screen.dart` línea ~77

**Estado:** ✅ **DISPONIBLE Y FUNCIONANDO**

**Respuesta esperada:**
```json
{
  "rsi": 65.5,
  "period": 14,
  "timeframe": "1h",
  "timestamp": "2026-01-24T18:00:00Z"
}
```

---

### ✅ 2. MACD (Moving Average Convergence Divergence)

**Endpoint MCP:** `calculate_macd`

**Implementación Flutter:**
```dart
Future<Map<String, dynamic>> calculateMACD({
  required String symbol,
  String exchange = 'kucoin',
  String timeframe = '1h',
  int fastPeriod = 12,
  int slowPeriod = 26,
  int signalPeriod = 9,
}) async {
  return callTool(
    toolName: 'calculate_macd',
    arguments: {
      'pair': symbol,
      'exchange': exchange,
      'timeframe': timeframe,
      'fast_period': fastPeriod,
      'slow_period': slowPeriod,
      'signal_period': signalPeriod,
    },
  );
}
```

**Ubicación en código:**
- `lib/services/mcp_service.dart` líneas ~517-535
- Llamado desde `lib/screens/technical_indicators_screen.dart` línea ~83

**Estado:** ✅ **DISPONIBLE Y FUNCIONANDO**

**Respuesta esperada:**
```json
{
  "macd": 125.45,
  "signal": 118.32,
  "histogram": 7.13,
  "fast_period": 12,
  "slow_period": 26,
  "signal_period": 9,
  "timeframe": "1h",
  "timestamp": "2026-01-24T18:00:00Z"
}
```

---

### ✅ 3. Detección de Patrones

**Endpoint MCP:** `detect_patterns`

**Implementación Flutter:**
```dart
Future<List<PatternDetection>> detectPatterns({
  required String exchange,
  required String pair,
  required String timeframe,
  int? lookbackPeriods,
}) async {
  final arguments = <String, dynamic>{
    'exchange': exchange,
    'pair': pair,
    'timeframe': timeframe,
  };

  if (lookbackPeriods != null) {
    arguments['lookback_periods'] = lookbackPeriods;
  }

  final result = await _mcpService.callTool(
    toolName: 'detect_patterns',
    arguments: arguments,
  );

  final patternsData = result['patterns'] as List? ?? [];
  return patternsData
      .map((p) => PatternDetection.fromJsonSafe(p as Map<String, dynamic>))
      .toList();
}
```

**Ubicación en código:**
- `lib/services/pattern_recognition_service.dart` líneas ~45-85
- `lib/services/mcp_service.dart` líneas ~1050-1070
- Usado por `lib/providers/pattern_recognition_provider.dart` línea ~72

**Estado:** ✅ **DISPONIBLE Y FUNCIONANDO**

**Respuesta esperada:**
```json
{
  "patterns": [
    {
      "pattern_type": "head_and_shoulders",
      "confidence": 0.85,
      "detected_at": "2026-01-24T18:00:00Z",
      "points": [
        {
          "timestamp": "2026-01-24T12:00:00Z",
          "price": 95000.0,
          "role": "left_shoulder"
        },
        {
          "timestamp": "2026-01-24T14:00:00Z",
          "price": 96500.0,
          "role": "head"
        },
        {
          "timestamp": "2026-01-24T16:00:00Z",
          "price": 95200.0,
          "role": "right_shoulder"
        }
      ],
      "description": "Bearish head and shoulders pattern forming",
      "completion_percent": 0.9,
      "target_price": 93000.0,
      "invalidation_price": 97000.0,
      "timeframe": "1h",
      "signal": {
        "id": "sig_123",
        "symbol": "BTC-USDT",
        "direction": "sell",
        "strength": 0.85,
        "entry_price": 95000.0,
        "stop_loss": 97000.0,
        "take_profit_targets": [93000.0, 91000.0],
        "generated_at": "2026-01-24T18:00:00Z",
        "timeframe": "1h",
        "reason": "Head and shoulders pattern completion",
        "risk_reward_ratio": 2.5,
        "confidence": 0.85
      }
    }
  ]
}
```

---

### ✅ 4. Detección de Soporte/Resistencia

**Endpoint MCP:** `detect_support_resistance`

**Implementación Flutter:**
```dart
Future<List<SupportResistanceLevel>> detectLevels({
  required String exchange,
  required String pair,
  required String timeframe,
  int? lookbackPeriods,
  int? minTouches,
}) async {
  final arguments = <String, dynamic>{
    'exchange': exchange,
    'pair': pair,
    'timeframe': timeframe,
  };

  if (lookbackPeriods != null) {
    arguments['lookback_periods'] = lookbackPeriods;
  }
  if (minTouches != null) {
    arguments['min_touches'] = minTouches;
  }

  final result = await _mcpService.callTool(
    toolName: 'detect_support_resistance',
    arguments: arguments,
  );

  final levelsData = result['levels'] as List? ?? [];
  return levelsData
      .map((l) => SupportResistanceLevel.fromJson(l as Map<String, dynamic>))
      .toList();
}
```

**Ubicación en código:**
- `lib/services/pattern_recognition_service.dart` líneas ~120-170
- `lib/services/mcp_service.dart` líneas ~1072-1095
- Usado por `lib/providers/pattern_recognition_provider.dart` línea ~230

**Estado:** ✅ **DISPONIBLE Y FUNCIONANDO**

**Respuesta esperada:**
```json
{
  "levels": [
    {
      "price": 95000.0,
      "strength": 0.85,
      "type": "support",
      "touches": 5,
      "identified_at": "2026-01-24T18:00:00Z",
      "timeframe": "1h",
      "is_broken": false
    },
    {
      "price": 97500.0,
      "strength": 0.75,
      "type": "resistance",
      "touches": 
EN BACKEND**E CAMBIOS NO REQUIERAL - NTE FUNCION COMPLETAMETALLAANal:** ✅ **P**Estado Fin--



- de señalesciónenera Gnals` -nerate_sig `geR
-niveles S/ón de ci - Detece`ncrt_resistappo_sus
- `detectronee patDetección dterns` - _pat `detectMACD
-culo de ` - Cálte_macd
- `calculae RSI - Cálculo di`alculate_rs `cCP Tools)
-nd (M### Backe

- Modeloson.dart` ern_detectis/patt `lib/modelCP
-e Mlient - Ct`vice.darcp_serces/mrviseo
- `lib/- Serviciice.dart` tion_servcogniattern_reservices/p
- `lib/ Providersider.dart` -tion_provrn_recognirs/patte`lib/provideipal
-  princ` - Pantallaeen.dartrs_scrcal_indicatochni/screens/te
- `libontend### Frnados

os Relacio## Archiv
---

d.
del backentuales ints acos endpocon lal** ion**100% funcstá s Técnicos eadorendic de Italla pan*

Lactamente.*recionando cor y funplementadosa están imos ysarioints necedpos los en

**TodACKENDIONAL EN BLLO ADICERE DESARROE REQUIO S

## Ndly

----frienjes userensalado
- M detaling
- Loggr/emptyerroading/stados de lokoff
- Eal baconention expry logic cTO

- RetS ROBUSREDE ERROO 
### ✅ MANEJa 3 min)
sh cadfreer (revidngSignalsProin)
- Tradia 10 m(refresh cadr videProtResistance
- Supporin)sh cada 5 mrefreovider (nDetectionPrter
- PatESH
-REFR CON AUTODERS## ✅ PROVIo real

#empn tiio eal
- Precglobmbolos lector de síeward
- Seisk/r con rgnal cardsa
- Sion fuerzevel cards c
- Ln detallesards coattern cs
- P señaled con MACD carsuales
- viindicadores con  cards)
- RSIabbar (4 tab ame
- Tr de timefrSelecto
- S
NTADOIMPLEMETÁN ES UI ESS COMPONENT TODOS LO### ✅pleta |

onible | Comspls` | ✅ Diignate_srageneeñales | `pleta |
| Sible | Com Disponance` | ✅stpport_resitect_suia | `deencResistporte/leta |
| Soible | CompDisponerns` | ✅ patt `detect_trones |
| Paeta |e | Compl Disponiblacd` | ✅`calculate_m| 
| MACD eta |ible | Compl | ✅ Disponte_rsi`alcula `c-|
| RSI |-----------------|--|------------------|-------------|
|--tación mplemen | IdoMCP | Esta Endpoint dad |ncionali

| FuDISPONIBLESTÁN NDPOINTS ES LOS EODOS# ✅ T##sión


## Conclu---
es

do de errorla detalingLoggs
- os provideren todos lado Implement
- offl backn exponentiaentos coimo 3 intLogic
- MáxRetry ## ✅ 

#;
}
```t)arhow_ch.s Iconscted',tepatterns deate('No ldEmptyStbui
  return _y) {terns.isEmptf (patt
iar
```ddos Vacíos✅ Esta

### }
```rror!);
_eState(uildError _bturnll) {
  rer != nuerro
if (_``dartrror
`Estados de E### ✅ 
}
```

or());sIndicatarProgresuld: CircCenter(chilt urn consg) {
  retadin
if (_isLo``dart
`gaos de Car
### ✅ Estads
o de Errore
## Manej
---nd
```

rou en backgesh continúa-refr
  ↓
Autoomáticamente auttualizase ac
UI nd
  ↓ del backergan datos recaers
Providgnals)
  ↓evels, sierns, lalidan (pattinvviders se 
  ↓
Pro MACD RSI yecarga) ricators( ↓
_loadInd
  ejecutase) hanged(onSymbolC
  ↓
_rametimefsímbolo/ selecciona `
Usuariotos

``Flujo de Da
## 

---ales
cions adira métrica
- Muestmbio 24hra castt
- Muekevía WebSoc real tiempoción en ualizal par
- Actctual detra precio aMuesdad:**
- ncionali
```

**Fu  ),
),,
ue: trMetricsshow    ase()}',
nge.toUpperCexchambol - ${title: '$syymbol,
    ymbol: s
    siceCard( RealtimePr  child:,
16)tal: ric(horizonmeteInsets.symst Edgadding: coner(
  pontaindart
C``eal
`n Tiempo Ro ereci

### ✅ Pnte

---tomáticameos aulos datcarga todos lobal
- Rel estado galiza etu Ac
-xchangecambiar el e Permite rading
-de tpar mbiar el Permite cadad:**
- uncionali
```

**F,
),lse,
  )compact: fa   true,
  change:   showExhanged,
 ymbolCnSnged: _onSymbolCha  o  r(
electoymbolSld: S
  chil(16),Insets.alt Edgeonsng: c  paddi
Padding(
ctorSymbol Selet
// ado
```darntegrs Imbolode Sítor lec# ✅ Seobal

##Gltado  Esconración  Integ-

##
--s
y filtrosh uto-refrecon aentado lem:** ✅ Impstado

**Eth
}
``` by streng// - Sort
  ent signalost rec // - Get mstrength
 ction/ by dire Filternals
  // -rd sigewak/rgood ris
  // - Get gnalset strong si
  // - Gratelynals sepa/sell sigbuy/ - Get s)
  /ptemx 3 attlogic (matry Retes
  // - y 3 minuefresh evero-rAut// - 
  eatures:er {
  // FovidgnalsPrngSis _$Tradir extendalsProvideigndingSd
class Traport
@riverder ✅
```dalsProvidingSigna 3. Tra-

###tros

-- filsh yrefreon auto-do clementamptado:** ✅ I

**Es
```
}stancert/resi suppo nearest/ - Get
  /ericcurrent pels near  lev Getels
  // -ng lev/ - Get stro /
 ratelys sepastance levelupport/resi Get s  // -)
 3 attemptsax (m logic // - Retryutes
 0 minry 1h evefreso-re Aut  // -tures:

  // Fear {videanceProsist$SupportReends _Provider extncepportResista Su
classodart
@riverpr ✅
```dvidestancePropportResi2. Su
### -
tros

-- filresh yon auto-refntado cmpleme* ✅ Io:*stad```

**Erns
}
arish pattebebullish/
  // - Get stternmpleted pa// - Get cogory
  type/cateFilter by  - e
  //dencby confi - Filter ts)
  //mp 3 attec (max- Retry logiutes
  //  every 5 minresh Auto-ref // -
 Features: {
  // tionProvidernDetec _$Patterendsovider extPrernDetection
class Patterpod``dart
@rivrovider ✅
`ionPtecternDe
### 1. Pattados
 Implementviders-

## Pro

--ncionandodo y fuImplementa:** ✅ 

**Estado
}
```l indicatorsignang Stron
  // - tiorip/desc// - Reason
  ard ratio/ - Risk/Rew
  /argetsprofit t // - Take op loss
 e
  // - Sty pricEntr// - ngth (%)
  Signal strel
  // - L signa/SEL/ - BUY
  /  // Shows:
) {al signalTradingSignnalCard(_buildSigt dart
Widge
``` Card ✅g Signal. Tradin

### 7ando

---nciontado y fulemen:** ✅ Imp*Estado
*``
ance)
}
`sistred for reort,  supp foreen (gror coding
  // - Coll indicatorleve - Strong es
  //r of touchumbe- N
  // (%)Strength // - nce)
  staSupport/Resi// - Type (l
  leve // - Price :
 / Showsevel) {
  /tanceLevel lesisSupportRevelCard(dget _buildL```dart
Wiard ✅
ance Level CesistSupport/R.  6---

###o

y funcionandementado do:** ✅ Impl*Esta```

*rs)
}
olo cors (icons,al indicatVisu)
  // - ailablerice (if av Target p
  // -usete statete/IncomplCompl- r
  // toarish indicallish/Be)
  // - Bu (%nce level Confide // -ulders")
 head_and_shope (e.g., "Pattern ty:
  // - wsSho
  // ern) {n pattDetectio(PatternardnCbuildPattert
Widget _
```darrd ✅rn Ca 5. Patte-

###ando

--unciondo y fta✅ Implemen:** *Estado
*```
gnal
}
SELL si BUY/atus
  // -Bearish stllish/// - Bu
  lueistogram va/ - He value
  /linSignal // - 
  lueMACD vaws:
  // - 
  // Sho
  earish';ish' : 'Blish ? 'Bull isBulstatus =nal d;
  firs.reeen : Colo ? Colors.gr= isBullish color 
  finall;signamacd > h = sBullis itus
  finaltaCD setermine MA  // D;
  
acd - signalam = ml histogr
  fina ?? 0.0;.toDouble()nal']?ig macdData['snal =final sig;
  () ?? 0.0leDoub'macd']?.to = macdData[  final macd];
d'acrData['m_indicatomacdData = l () {
  finauildMACDCarddget _b`dart
Wi
``rd ✅4. MACD Ca
---

### o
y funcionandementado * ✅ Impl
**Estado:*)
}
```
 7030, lines (rencefe// - Re  
 (0-100) bar- Progresstor
  // candiLL/HOLD i/ - BUY/SEtral)
  /old/Neught/OversourbStatus (Ove-   // oding
color cth wiSI value  R // -:
 ows 
  // Sh;
  }
  = 'Neutral'atus
    rsiStors.blue;r = ColColo {
    rsi  } else;
sold's = 'Over rsiStatu  ;
 ors.greenlor = Col  rsiCo
   <= 30) {(rsif } else i;
  ht'Overboug 'atus = rsiStd;
   = Colors.reor ol
    rsiC) { >= 70rsi
  if (us;ing rsiStator;
  StrrsiColus
  Color RSI stat/ Determine 
  
  / 0.0;ble() ??toDouta['rsi']?.rsi = rsiDa
  final ata['rsi']; _indicatorDiData =inal rs
  fICard() {dRSWidget _buil
```dart
RSI Card ✅. --

### 3ndo

-cionaunementado y f ✅ Implo:**Estad
**`

}
``  ),
  ); ],
    
   gnals', 3),('SiuildTab _b    2),
   , ab('Levels'_buildT        ns', 1),
ter'PatdTab(    _buil', 0),
    catorsndi_buildTab('I
        dren: [      chil: Row(
child   ),
           ),
00),
rey.shade3: Colors.g(colorideom: BorderS        botter(
r: Bordrde
      boation(BoxDecororation: er(
    dectainurn Con{
  retldTabBar()  _buiart
WidgetBar ✅
```d### 2. Tab ---


nando
ionc y fulementado Imp* ✅*Estado:*`

*  );
}
``    ),

      ),
).toList(),      }    );
  },
                  }
         
     me);imefrarame = timeflectedTsete(() => _     setSta         ted) {
  f (selec       i) {
       selectedSelected: (     oned,
       lectcted: isSe      sele),
      t(timeframeabel: Tex  l          Chip(
urn Choice      ret   rame;
 mef= timeframe =tedTilecseSelected = _nal is     fi {
     ((timeframe)'].map1d', ''1h', '4h5m',  ['5m', '1hildren:       cd: Row(
      chilal,
 s.horizontection: AxirollDir
      scw(ollVieChildScr Singleld:    chiical: 8),
6, vertontal: 1izmetric(horsets.symt EdgeIn consding:padner(
    turn Contai  retor() {
eleceSramldTimef
Widget _buidart
```✅ame e Timefrlector d# 1. Se
##ntados
s UI Implemeonente## Comp

---

``]
}
`8
    }
  ce": 0.7  "confiden0,
    tes": 24uration_minupected_d     "ex3.0,
 io": d_ratewar  "risk_r",
    cevel boun leI + Supportn RSence o diverg "Bullishason":"re   h",
   ": "1imeframe,
      "t"00Z-24T18:00:": "2026-01ated_at"gener    
  ],.00.0, 10000000.0, 986500ts": [9t_targeke_profi  "ta00.0,
     935ss":   "stop_lo
   ": 95000.0,ry_price
      "ent,th": 0.78"streng",
      buyn": "tio"direc",
      "BTC-USDTl": bo
      "sym",: "sig_456     "id"
   {ls": [
  na"sig{
  son
``jrada:**
`sta espeRespueDO**

** FUNCIONANLE YDISPONIBtado:** ✅ ****Es380

rt` línea ~er.daion_providcognitrers/pattern_rovide/p por `libUsado-1120
- líneas ~1097.dart` p_serviceices/mclib/serv0
- `00-25s ~2rt` líneaservice.darecognition_s/pattern_iceerv- `lib/sdigo:**
ación en cóbic```

**U}
st();
      .toLic>))
namiing, dy as Map<Strl.fromJson(sSigna> Tradingp((s) =maata
      .alsDignurn s
  ret [];? ?? List'] asult['signalseslsData = ral signa);

  finnts,
  ts: argume   argumenals',
 gngenerate_sie: 'olNam  toTool(
  Service.callmcp _ult = awaitl resina

  f
  }deLevels;] = incluels''include_levents[   argum
 ull) {!= ns Levelcludef (in i
 s;
  }tternePas'] = includernde_patts['incluument arg
    null) {s !=rnePattef (include;
  }
  iencConfid'] = minidencen_confents['mi  argum null) {
  fidence !=on
  if (minC
rame,
  };efeframe': timtim    'pair,
    'pair': ange,
nge': exchha  'exc
  dynamic>{, <Stringents = argum  final c {
ls,
}) asynludeLeve incns,
  bool?dePatter inclu
  bool?nfidence,inCo  double? mmeframe,
ing tiired Str  requr,
d String pai  requirexchange,
ring euired Stls({
  reqateSignal>> generngSignat<Tradiure<LisFut
```dart
tter:**n Fluplementació*Ims`

*gnalnerate_siP:** `gent MC

**Endpoie Tradingñales dión de Senerac 5. Ge---

### ✅
}
```

 }
  ]se
   roken": fal_b  "is"1h",
    ": frame    "time
  00Z",0:6-01-24T18:0 "202ed_at":"identifi3,
      