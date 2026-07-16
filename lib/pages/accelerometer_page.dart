import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../widgets/sensor_card.dart';
import '../widgets/loading_state.dart';
import '../widgets/error_state.dart';

class AccelerometerPage extends StatefulWidget {
  const AccelerometerPage({super.key});

  @override
  State<AccelerometerPage> createState() => _AccelerometerPageState();
}

class _AccelerometerPageState extends State<AccelerometerPage> {
  double? _x;
  double? _y;
  double? _z;
  bool _hasError = false;
  bool _useGs = false;
  StreamSubscription<AccelerometerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    try {
      _subscription = accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          if (mounted) {
            setState(() {
              _x = event.x;
              _y = event.y;
              _z = event.z;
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

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const Center(child: ErrorState());
    }

    if (_x == null || _y == null || _z == null) {
      return const Center(
        child: SensorCard(
          title: 'Accelerometer',
          icon: Icons.screen_rotation,
          child: LoadingState(),
        ),
      );
    }

    // nicer modern card with animations and unit toggle
    final unit = _useGs ? 'g' : 'm/s²';
    final factor = _useGs ? 1 / 9.80665 : 1.0;

    Widget animatedValue(double val, Color color) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: val * factor),
          duration: const Duration(milliseconds: 350),
          builder: (context, value, child) => Text(
            value.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
              shadows: [
                Shadow(color: color.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
          ),
        );

    return Center(
      child: SensorCard(
        title: 'Accelerometer',
        icon: Icons.screen_rotation,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF0F2027), Color(0xFF2C5364)]),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.speed, color: Colors.white70),
                      SizedBox(width: 8),
                      Text('Live', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _useGs = !_useGs),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(_useGs ? 'g' : 'm/s²', style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text('X', style: TextStyle(color: Colors.white54)),
                      const SizedBox(height: 6),
                      animatedValue(_x!, Colors.cyanAccent),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Y', style: TextStyle(color: Colors.white54)),
                      const SizedBox(height: 6),
                      animatedValue(_y!, Colors.orangeAccent),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Z', style: TextStyle(color: Colors.white54)),
                      const SizedBox(height: 6),
                      animatedValue(_z!, Colors.pinkAccent),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('Unit: $unit', style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
