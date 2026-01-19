import 'package:flutter/material.dart';
import 'adaptive_card.dart';

/// Demo screen showing the adaptive cards in different sizes
class AdaptiveCardsDemo extends StatelessWidget {
  const AdaptiveCardsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adaptive Cards Demo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cards Adaptativos - Sin Overflow',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Different sizes demonstration
            const Text(
              'Diferentes Tamaños:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            // Very small cards
            const Text('Muy Pequeños (100x50):'),
            const SizedBox(height: 8),
            const Row(
              children: [
                SizedBox(
                  width: 100,
                  height: 50,
                  child: AdaptiveCard(
                    icon: Icons.psychology,
                    title: 'Dashboard IA',
                    subtitle: 'Análisis inteligente',
                    color: Colors.purple,
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  height: 50,
                  child: AdaptiveCard(
                    icon: Icons.smart_toy,
                    title: 'Bot Autónomo',
                    subtitle: 'Trading automático',
                    color: Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Small cards
            const Text('Pequeños (140x70):'),
            const SizedBox(height: 8),
            const Row(
              children: [
                SizedBox(
                  width: 140,
                  height: 70,
                  child: AdaptiveCard(
                    icon: Icons.insights,
                    title: 'Análisis Pro',
                    subtitle: 'Multi-timeframe',
                    color: Colors.blue,
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 140,
                  height: 70,
                  child: AdaptiveCard(
                    icon: Icons.dashboard_customize,
                    title: 'Trading Hub',
                    subtitle: 'Interfaz unificada',
                    color: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Normal cards
            const Text('Normales (180x90):'),
            const SizedBox(height: 8),
            const Row(
              children: [
                SizedBox(
                  width: 180,
                  height: 90,
                  child: AdaptiveCard(
                    icon: Icons.swap_horizontal_circle,
                    title: 'Hedge Mode',
                    subtitle: 'Trading avanzado',
                    color: Colors.indigo,
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 180,
                  height: 90,
                  child: AdaptiveCard(
                    icon: Icons.security,
                    title: 'Stop-Loss',
                    subtitle: 'Gestión de riesgo',
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Metric cards demo
            const Text(
              'Metric Cards Adaptativos:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            // Small metric cards
            const Text('Pequeños (120x80):'),
            const SizedBox(height: 8),
            const Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 80,
                  child: AdaptiveMetricCard(
                    icon: Icons.attach_money,
                    title: 'Total P&L',
                    value: '+\$1,234.56',
                    change: '+5.2% today',
                    changeColor: Colors.green,
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 120,
                  height: 80,
                  child: AdaptiveMetricCard(
                    icon: Icons.percent,
                    title: 'Win Rate',
                    value: '68.5%',
                    change: 'Above target',
                    changeColor: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Normal metric cards
            const Text('Normales (160x100):'),
            const SizedBox(height: 8),
            const Row(
              children: [
                SizedBox(
                  width: 160,
                  height: 100,
                  child: AdaptiveMetricCard(
                    icon: Icons.account_balance_wallet,
                    title: 'Active Positions',
                    value: '12',
                    change: 'Open trades',
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 160,
                  height: 100,
                  child: AdaptiveMetricCard(
                    icon: Icons.speed,
                    title: 'Avg Latency',
                    value: '45ms',
                    change: 'Excellent',
                    changeColor: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Features explanation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Características de los Cards Adaptativos:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('✅ Texto de múltiples líneas (maxLines: 2)'),
                  Text('✅ Layouts adaptativos según el espacio disponible'),
                  Text('✅ Sin overflow en ningún tamaño'),
                  Text('✅ Tamaños de fuente legibles'),
                  Text('✅ Distribución inteligente del espacio'),
                  Text('✅ Tres layouts: Very Compact, Compact, Normal'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
