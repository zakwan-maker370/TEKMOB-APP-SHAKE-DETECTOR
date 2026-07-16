import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../widgets/sensor_card.dart';
import '../widgets/error_state.dart';

class CompassPage extends StatefulWidget {
  const CompassPage({super.key});

  @override
  State<CompassPage> createState() => _CompassPageState();
}

class _CompassPageState extends State<CompassPage> {
  double _heading = 0;
  bool _hasError = false;
  StreamSubscription<CompassEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    try {
      if (FlutterCompass.events == null) {
        if (mounted) {
          setState(() {
            _hasError = true;
          });
        }
        return;
      }

      _subscription = FlutterCompass.events!.listen(
        (CompassEvent event) {
          if (mounted) {
            setState(() {
              _heading = event.heading ?? 0;
              _hasError = false;
            });
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _hasError = true;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String _getDirection(double heading) {
    final normalized = ((heading % 360) + 360) % 360;

    if (normalized >= 337.5 || normalized < 22.5) return 'Utara';
    if (normalized >= 22.5 && normalized < 67.5) return 'Timur Laut';
    if (normalized >= 67.5 && normalized < 112.5) return 'Timur';
    if (normalized >= 112.5 && normalized < 157.5) return 'Tenggara';
    if (normalized >= 157.5 && normalized < 202.5) return 'Selatan';
    if (normalized >= 202.5 && normalized < 247.5) return 'Barat Daya';
    if (normalized >= 247.5 && normalized < 292.5) return 'Barat';
    return 'Barat Laut';
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const Center(child: ErrorState());
    }

    return Center(
      child: SensorCard(
        title: 'Compass',
        icon: Icons.explore,
        child: CompassDisplay(
          heading: _heading,
          direction: _getDirection(_heading),
        ),
      ),
    );
  }
}

class CompassDisplay extends StatelessWidget {
  final double heading;
  final String direction;

  const CompassDisplay({super.key, required this.heading, required this.direction});

  @override
  Widget build(BuildContext context) {
    // Smooth rotation and modern look with gradient and needle
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: -heading * (math.pi / 180)),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          builder: (context, angle, child) {
            return Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.white, Colors.grey.shade200],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Transform.rotate(
                angle: angle,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Circular ticks
                    for (int i = 0; i < 360; i += 15)
                      Transform.rotate(
                        angle: i * math.pi / 180,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: 2,
                            height: i % 45 == 0 ? 12 : 6,
                            color: i % 45 == 0 ? Colors.black87 : Colors.black26,
                          ),
                        ),
                      ),

                    // Needle
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.red, Colors.redAccent],
                            ),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(color: Colors.red.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 2)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          '${heading.toStringAsFixed(1)}°',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          direction,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
        ),
      ],
    );
  }
}
