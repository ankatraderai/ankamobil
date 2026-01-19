import 'package:flutter/material.dart';

/// Demo widget to show the improved font sizes
class FontSizeDemo extends StatelessWidget {
  const FontSizeDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Font Size Improvements'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tamaños de Fuente Mejorados',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Quick Access Card Demo
            const Text(
              'Quick Access Card:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Container(
              width: 200,
              height: 80,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.withValues(alpha: 0.3)),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final titleFontSize = (width * 0.12).clamp(14.0, 18.0);
                  final subtitleFontSize = (width * 0.09).clamp(11.0, 14.0);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.psychology,
                              color: Colors.purple,
                              size: (width * 0.18).clamp(20.0, 28.0)),
                          const Spacer(),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Dashboard IA',
                              style: TextStyle(
                                fontSize: titleFontSize,
                                fontWeight: FontWeight.w600,
                                color: Colors.purple,
                              ),
                            ),
                            Text(
                              'Análisis inteligente',
                              style: TextStyle(
                                fontSize: subtitleFontSize,
                                color: Colors.purple.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Metric Card Demo
            const Text(
              'Metric Card:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 180,
              height: 120,
              child: Card(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final titleFontSize = (width * 0.10).clamp(12.0, 16.0);
                    final valueFontSize = (width * 0.15).clamp(16.0, 22.0);
                    final changeFontSize = (width * 0.09).clamp(10.0, 14.0);
                    final padding = (width * 0.08).clamp(10.0, 16.0);

                    return Padding(
                      padding: EdgeInsets.all(padding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.attach_money,
                                size: (width * 0.15).clamp(18.0, 26.0),
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Total P&L',
                                  style: TextStyle(
                                    fontSize: titleFontSize,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '+\$1,234.56',
                                  style: TextStyle(
                                    fontSize: valueFontSize,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  '+5.2% today',
                                  style: TextStyle(
                                    fontSize: changeFontSize,
                                    color: const Color(0xFF4CAF50),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Font Size Comparison
            const Text(
              'Comparación de Tamaños:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Antes: 12px → Ahora: 14-18px (Título)',
                      style: TextStyle(fontSize: 14)),
                  Text('Antes: 10px → Ahora: 11-14px (Subtítulo)',
                      style: TextStyle(fontSize: 12)),
                  Text('Antes: 14px → Ahora: 16-22px (Valor)',
                      style: TextStyle(fontSize: 16)),
                  Text('Antes: 9px → Ahora: 10-14px (Cambio)',
                      style: TextStyle(fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
