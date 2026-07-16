import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../widgets/sensor_card.dart';
import '../widgets/error_state.dart';

class ShakePage extends StatefulWidget {
  const ShakePage({super.key});

  @override
  State<ShakePage> createState() => _ShakePageState();
}

class _ShakePageState extends State<ShakePage> with TickerProviderStateMixin {
  double? _x;
  bool _hasError = false;
  bool _hasDetectedShake = false;
  late final AnimationController _animController;
  StreamSubscription<AccelerometerEvent>? _subscription;

  Color get _backgroundColor {
    if (_hasError) return Colors.blue;
    if (_x != null && _x! > 4) return Colors.red;
    if (_hasDetectedShake) return Colors.green;
    return Colors.blue;
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _startListening();
  }

  void _startListening() {
    try {
      _subscription = accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          if (mounted) {
            setState(() {
              _x = event.x;
              if (event.x > 4) {
                _hasDetectedShake = true;
                _animController.repeat(reverse: false);
              }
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
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _backgroundColor.withOpacity(0.9),
            Colors.indigo.shade900.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: _hasError
            ? const SensorCard(
                title: 'Shake Detector',
                icon: Icons.vibration,
                child: ErrorState(),
              )
            : SensorCard(
                title: 'Shake Detector',
                icon: Icons.vibration,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 140,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: ShakeWaves(
                              controller: _animController,
                              active: _hasDetectedShake,
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _animController,
                            builder: (context, child) {
                              final t = _animController.value;
                              final offset = _hasDetectedShake ? sin(t * pi * 8) * 8 : 0.0;
                              return Transform.translate(
                                offset: Offset(offset, 0),
                                child: child,
                              );
                            },
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: _hasDetectedShake ? Colors.white : Colors.black,
                              child: Icon(
                                Icons.vibration,
                                color: _hasDetectedShake ? Colors.red : Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AxisRow(
                      label: 'X :',
                      value: _x?.toStringAsFixed(2) ?? '0.00',
                      unit: 'm/s²',
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _hasDetectedShake ? 'Goyangan terdeteksi!' : 'Goyangkan perangkat untuk mendeteksi',
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class ShakeWaves extends StatefulWidget {
  final AnimationController controller;
  final bool active;
  const ShakeWaves({required this.controller, required this.active, super.key});

  @override
  State<ShakeWaves> createState() => _ShakeWavesState();
}

class _ShakeWavesState extends State<ShakeWaves> {
  @override
  void didUpdateWidget(covariant ShakeWaves oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) widget.controller.stop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final v = widget.controller.value;
        return CustomPaint(
          painter: _WavesPainter(progress: v, active: widget.active),
        );
      },
    );
  }
}

class _WavesPainter extends CustomPainter {
  final double progress;
  final bool active;
  _WavesPainter({required this.progress, required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = min(size.width, size.height) * 0.45;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 2;
    for (int i = 0; i < 3; i++) {
      final t = (progress + i * 0.25) % 1.0;
      final r = maxR * t;
      final alpha = ((1.0 - t) * 0.7 * 255).toInt();
      paint.color = active ? Colors.white.withAlpha(alpha) : Colors.white.withAlpha(60);
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavesPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.active != active;
}
