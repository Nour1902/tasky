import 'dart:math';
import 'package:flutter/material.dart';

class StatisticsWidget extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final double completionRate;

  const StatisticsWidget({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.completionRate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            // Jauge Circulaire Animée
            SizedBox(
              width: 100,
              height: 100,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: completionRate),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.fastOutSlowIn,
                builder: (context, value, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(90, 90),
                        painter: CircleProgressPainter(
                          progress: value,
                          primaryColor: theme.primaryColor,
                          backgroundColor: isDark 
                              ? const Color(0xFF334155) 
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "${(value * 100).toInt()}%",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            "Fait",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 11,
                              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                            ),
                          ),
                        ],
                      )
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 24),
            // Statistiques textuelles
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Progression",
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _buildStatRow(
                    context, 
                    icon: Icons.checklist_rounded, 
                    color: theme.primaryColor, 
                    label: "Total des tâches", 
                    value: totalTasks.toString()
                  ),
                  const SizedBox(height: 6),
                  _buildStatRow(
                    context, 
                    icon: Icons.check_circle_outline_rounded, 
                    color: const Color(0xFF10B981), 
                    label: "Complétées", 
                    value: completedTasks.toString()
                  ),
                  const SizedBox(height: 6),
                  _buildStatRow(
                    context, 
                    icon: Icons.pending_actions_rounded, 
                    color: const Color(0xFFF59E0B), 
                    label: "En attente", 
                    value: (totalTasks - completedTasks).toString()
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

// Custom Painter pour dessiner la jauge
class CircleProgressPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color backgroundColor;

  CircleProgressPainter({
    required this.progress,
    required this.primaryColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2) - 6;

    // Dessiner le cercle d'arrière-plan
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, backgroundPaint);

    // Dessiner l'arc de progression
    final progressPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final double sweepAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // Démarrer du haut (12h)
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CircleProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
