import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const HomePage({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MenuCard(
              title: 'Accelerometer',
              icon: Icons.speed,
              onTap: () => onNavigate?.call(1),
            ),
            _MenuCard(
              title: 'Gyroscope',
              icon: Icons.screen_rotation,
              onTap: () => onNavigate?.call(2),
            ),
            _MenuCard(
              title: 'Compass',
              icon: Icons.explore,
              onTap: () => onNavigate?.call(3),
            ),
            _MenuCard(
              title: 'Shake Detector',
              icon: Icons.vibration,
              onTap: () => onNavigate?.call(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  const _MenuCard({
    required this.title,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Row(
            children: [
              Icon(icon, size: 36, color: AppTheme.primary),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.secondary),
            ],
          ),
        ),
      ),
    );
  }
}
