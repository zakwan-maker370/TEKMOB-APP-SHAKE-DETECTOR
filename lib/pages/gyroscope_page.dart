import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../widgets/sensor_card.dart';
import '../widgets/loading_state.dart';
import '../widgets/error_state.dart';

class GyroscopePage extends StatefulWidget {
  const GyroscopePage({super.key});

  @override
  State<GyroscopePage> createState() => _GyroscopePageState();
}

class _GyroscopePageState extends State<GyroscopePage> {
  double? _x;
  double? _y;
  double? _z;
  bool _hasError = false;
  StreamSubscription<GyroscopeEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    try {
      _subscription = gyroscopeEventStream().listen(
        (GyroscopeEvent event) {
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
          title: 'Gyroscope',
          icon: Icons.screen_rotation,
          child: LoadingState(),
        ),
      );
    }

    Widget axisTile(String axis, double value, Color color) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Text(axis, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: value),
              duration: const Duration(milliseconds: 400),
              builder: (context, val, child) {
                return Text(
                  '${val.toStringAsFixed(2)} rad/s',
                  style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                );
              },
            ),
          ],
        ),
      );
    }

    return Center(
      child: SensorCard(
        title: 'Gyroscope',
        icon: Icons.screen_rotation,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo.shade900, Colors.indigo.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              axisTile('X', _x!, Colors.redAccent),
              axisTile('Y', _y!, Colors.greenAccent),
              axisTile('Z', _z!, Colors.blueAccent),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ([_x!.abs(), _y!.abs(), _z!.abs()].reduce((a, b) => a > b ? a : b) / 10).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
