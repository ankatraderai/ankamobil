# Ankamobil

Aplicación móvil de trading de criptomonedas desarrollada en Flutter con funcionalidades avanzadas de análisis técnico, gestión de portafolio y trading automatizado.

## 🚀 Características Principales

- **Trading en Tiempo Real**: Conexión WebSocket para precios y ejecución de órdenes
- **Análisis Técnico**: Indicadores técnicos avanzados y análisis de patrones
- **Gestión de Portafolio**: Seguimiento completo de posiciones y métricas de rendimiento
- **Trading Automatizado**: Sistema de scalping y bots de trading
- **Análisis de Riesgo**: Herramientas avanzadas de gestión de riesgos
- **Notificaciones Push**: Alertas en tiempo real vía Firebase Cloud Messaging
- **Autenticación Segura**: OAuth2 y autenticación telefónica

## 🛠️ Stack Tecnológico

- **Framework**: Flutter 3.x con Riverpod para state management
- **Lenguaje**: Dart 3.x
- **Arquitectura**: Clean Architecture con separación por capas
- **Base de Datos Local**: Hive para almacenamiento seguro
- **Networking**: Dio para HTTP y WebSocket para tiempo real
- **Autenticación**: Firebase Auth y Google Sign-In
- **Notificaciones**: Firebase Cloud Messaging
- **Gráficos**: FL Chart para visualizaciones

## 📱 Arquitectura del Proyecto

```
lib/
├── models/          # Modelos de datos y entidades
├── providers/       # Riverpod providers y state management
├── services/        # Lógica de negocio y API clients
├── screens/         # Vistas principales de la aplicación
├── widgets/         # Componentes reutilizables
├── utils/           # Utilidades y helpers
└── exceptions/      # Manejo de errores personalizado
```

## 🚀 Comenzando

### Requisitos Previos

- Flutter SDK >=3.0.0
- Dart SDK >=3.0.0
- Android Studio / Xcode para desarrollo móvil
- Firebase configurado para el proyecto

### Instalación

1. Clonar el repositorio:
   ```bash
   git clone <repository-url>
   cd ankamobil
   ```

2. Instalar dependencias:
   ```bash
   flutter pub get
   ```

3. Generar código necesario:
   ```bash
   flutter packages pub run build_runner build
   ```

4. Ejecutar la aplicación:
   ```bash
   flutter run
   ```

### Variables de Entorno

Crear archivo `.env` en la raíz del proyecto con las siguientes variables:

```
API_BASE_URL=https://your-api.com
WEBSOCKET_URL=wss://your-websocket.com
FIREBASE_PROJECT_ID=your-firebase-project
```

## 🧪 Testing

Para ejecutar los tests:

```bash
flutter test
```

Para ejecutar tests con cobertura:

```bash
flutter test --coverage
```

## 📦 Build para Producción

### Android:
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS:
```bash
flutter build ios --release
```

## 🔧 Configuración

El proyecto utiliza configuraciones estrictas de análisis estático configuradas en `analysis_options.yaml` para asegurar calidad del código:

- Type safety estricto
- Linting riguroso
- Formato automático

## 📄 Licencia

Este proyecto está licenciado bajo los términos de la licencia MIT. Ver archivo [LICENSE](LICENSE) para más detalles.

## 🤝 Contribuir

Las contribuciones son bienvenidas. Por favor sigue estos pasos:

1. Fork el proyecto
2. Crear una feature branch (`git checkout -b feature/amazing-feature`)
3. Commit los cambios (`git commit -m 'Add amazing feature'`)
4. Push a la branch (`git push origin feature/amazing-feature`)
5. Abrir un Pull Request

## 📞 Soporte

Para soporte técnico o preguntas, contactar a través de los issues del repositorio.
