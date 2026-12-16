import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

class Acceleration {
  const Acceleration(this.x, this.y, this.z, this.time);
  final double x, y, z;
  final Duration time;
  double get magnitude => sqrt(x * x + y * y + z * z);
}

abstract interface class AccelerationSource {
  Stream<Acceleration> get readings;
}

class RealSource implements AccelerationSource {
  @override
  Stream<Acceleration> get readings =>
      accelerometerEventStream(samplingPeriod: const Duration(milliseconds: 20))
          .map(
            (e) => Acceleration(
              e.x,
              e.y,
              e.z,
              Duration(microseconds: e.timestamp.microsecondsSinceEpoch),
            ),
          );
}

class SimulatedSource implements AccelerationSource {
  final _clock = Stopwatch()..start();
  final _controller = StreamController<Acceleration>.broadcast();
  Timer? _impact, _rest;
  @override
  Stream<Acceleration> get readings => _controller.stream;
  void _emit(double value) {
    if (!_controller.isClosed) {
      _controller.add(Acceleration(0, 0, value, _clock.elapsed));
    }
  }

  void stop() {
    _impact?.cancel();
    _rest?.cancel();
  }

  void setReading(double value) {
    if (!value.isFinite || _controller.isClosed) return;
    stop();
    _emit(value.clamp(0, 40).toDouble());
  }

  void simulateFall() {
    if (_controller.isClosed || (_rest?.isActive ?? false)) return;
    _emit(1);
    _impact = Timer(const Duration(milliseconds: 350), () => _emit(26));
    _rest = Timer(const Duration(milliseconds: 600), () => _emit(9.81));
  }

  void dispose() {
    stop();
    _clock.stop();
    _controller.close();
  }
}

class FallDetector {
  static const defaultFreeFall = 3.0, defaultImpact = 22.0;
  static const defaultWindow = Duration(seconds: 1);
  FallDetector({
    this.freeFall = defaultFreeFall,
    this.impact = defaultImpact,
    this.window = defaultWindow,
  });
  final double freeFall, impact;
  final Duration window;
  Duration? _low;
  void reset() => _low = null;
  bool add(Acceleration sample) {
    final value = sample.magnitude;
    final low = _low;
    if (value < freeFall) {
      _low = sample.time;
      return false;
    }
    if (low == null) return false;
    final elapsed = sample.time - low;
    if (elapsed.isNegative || elapsed > window || !value.isFinite) {
      reset();
      return false;
    }
    if (value < impact) return false;
    reset();
    return true;
  }
}
