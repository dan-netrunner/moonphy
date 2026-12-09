import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable unit quaternion representing the 3D orientation of the Moon globe.
@immutable
class LunarQuaternion {
  const LunarQuaternion(this.w, this.x, this.y, this.z);

  static const LunarQuaternion identity = LunarQuaternion(1.0, 0.0, 0.0, 0.0);

  final double w;
  final double x;
  final double y;
  final double z;

  bool get isIdentity =>
      (w.abs() - 1.0).abs() < 1e-5 &&
      x.abs() < 1e-5 &&
      y.abs() < 1e-5 &&
      z.abs() < 1e-5;

  /// Builds a unit quaternion from an axis `(ax, ay, az)` and angle [angleRad].
  factory LunarQuaternion.fromAxisAngle(
    double ax,
    double ay,
    double az,
    double angleRad,
  ) {
    final len = math.sqrt(ax * ax + ay * ay + az * az);
    if (len < 1e-9 || angleRad.abs() < 1e-9) return identity;
    final half = angleRad * 0.5;
    final s = math.sin(half) / len;
    return LunarQuaternion(math.cos(half), ax * s, ay * s, az * s).normalized();
  }

  LunarQuaternion normalized() {
    final norm = math.sqrt(w * w + x * x + y * y + z * z);
    if (norm < 1e-12) return identity;
    final inv = 1.0 / norm;
    return LunarQuaternion(w * inv, x * inv, y * inv, z * inv);
  }

  /// Hamilton product `this * other`.
  LunarQuaternion multiply(LunarQuaternion other) {
    return LunarQuaternion(
      w * other.w - x * other.x - y * other.y - z * other.z,
      w * other.x + x * other.w + y * other.z - z * other.y,
      w * other.y - x * other.z + y * other.w + z * other.x,
      w * other.z + x * other.y - y * other.x + z * other.w,
    );
  }

  /// Rotates a 3D vector `(vx, vy, vz)` by `this` quaternion (`q * v * q^-1`).
  (double, double, double) rotateVector(double vx, double vy, double vz) {
    final tx = 2.0 * (y * vz - z * vy);
    final ty = 2.0 * (z * vx - x * vz);
    final tz = 2.0 * (x * vy - y * vx);

    final rx = vx + w * tx + (y * tz - z * ty);
    final ry = vy + w * ty + (z * tx - x * tz);
    final rz = vz + w * tz + (x * ty - y * tx);
    return (rx, ry, rz);
  }

  /// Rotates a 3D screen-space point `(vx, vy, vz)` by the inverse (conjugate)
  /// quaternion (`q^-1 * v * q`) to find its original surface point on the Moon.
  (double, double, double) rotateInverse(double vx, double vy, double vz) {
    final ix = -x;
    final iy = -y;
    final iz = -z;

    final tx = 2.0 * (iy * vz - iz * vy);
    final ty = 2.0 * (iz * vx - ix * vz);
    final tz = 2.0 * (ix * vy - iy * vx);

    final rx = vx + w * tx + (iy * tz - iz * ty);
    final ry = vy + w * ty + (iz * tx - ix * tz);
    final rz = vz + w * tz + (ix * ty - iy * tx);
    return (rx, ry, rz);
  }

  @override
  bool operator ==(Object other) {
    return other is LunarQuaternion &&
        (w - other.w).abs() < 1e-9 &&
        (x - other.x).abs() < 1e-9 &&
        (y - other.y).abs() < 1e-9 &&
        (z - other.z).abs() < 1e-9;
  }

  @override
  int get hashCode => Object.hash(w, x, y, z);
}

/// Last incremental spin axis & step returned from a trackball drag so the
/// UI can glide with natural friction inertia on release without ever snapping back.
class LunarSpinDelta {
  const LunarSpinDelta(this.ax, this.ay, this.az, this.angleRad);

  final double ax;
  final double ay;
  final double az;
  final double angleRad;
}

/// Manages and persists the Easter-egg 3D orientation of the hero Moon.
/// The Moon rotates freely wherever the user drags it and never resets back
/// to its original state.
class LunarRotationController extends ChangeNotifier {
  LunarRotationController({
    LunarQuaternion initialOrientation = LunarQuaternion.identity,
  }) : _orientation = initialOrientation;

  static const String _storageKey = 'fase_lunar_moon_quat';

  LunarQuaternion _orientation;

  LunarQuaternion get orientation => _orientation;
  bool get isIdentity => _orientation.isIdentity;

  /// Restores any previously rotated Moon orientation from local storage.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;
      final parts = raw.split(',');
      if (parts.length != 4) return;
      final w = double.tryParse(parts[0]);
      final x = double.tryParse(parts[1]);
      final y = double.tryParse(parts[2]);
      final z = double.tryParse(parts[3]);
      if (w == null || x == null || y == null || z == null) return;
      final restored = LunarQuaternion(w, x, y, z).normalized();
      if (restored != _orientation) {
        _orientation = restored;
        notifyListeners();
      }
    } catch (_) {
      // Keep current orientation if storage is unavailable.
    }
  }

  /// Persists the current 3D orientation so it never returns to its original state.
  Future<void> persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final q = _orientation;
      await prefs.setString(_storageKey, '${q.w},${q.x},${q.y},${q.z}');
    } catch (_) {
      // Ignore persistence failures gracefully.
    }
  }

  /// Applies a virtual 3D trackball drag from [previousLocal] to [currentLocal]
  /// around a Moon disc of [center] and [radius].
  LunarSpinDelta? applyTrackballDrag({
    required Offset previousLocal,
    required Offset currentLocal,
    required Offset center,
    required double radius,
    double sensitivity = 1.35,
  }) {
    if (radius <= 1.0) return null;
    final (x1, y1, z1) = _projectToTrackball(previousLocal, center, radius);
    final (x2, y2, z2) = _projectToTrackball(currentLocal, center, radius);

    // Cross product v1 x v2 gives the exact 3D rotation axis.
    final ax = y1 * z2 - z1 * y2;
    final ay = z1 * x2 - x1 * z2;
    final az = x1 * y2 - y1 * x2;
    final axisLen = math.sqrt(ax * ax + ay * ay + az * az);
    if (axisLen < 1e-7) return null;

    final dot = (x1 * x2 + y1 * y2 + z1 * z2).clamp(-1.0, 1.0);
    final angle = math.acos(dot) * sensitivity;
    if (angle < 1e-6) return null;

    final nx = ax / axisLen;
    final ny = ay / axisLen;
    final nz = az / axisLen;

    applyAxisAngleStep(nx, ny, nz, angle);
    return LunarSpinDelta(nx, ny, nz, angle);
  }

  /// Applies an incremental 3D rotation around `(ax, ay, az)` by [angleRad].
  void applyAxisAngleStep(double ax, double ay, double az, double angleRad) {
    if (angleRad.abs() < 1e-6) return;
    final delta = LunarQuaternion.fromAxisAngle(ax, ay, az, angleRad);
    _orientation = delta.multiply(_orientation).normalized();
    notifyListeners();
  }

  /// Shoemake/Bell virtual trackball projection with hyperbolic sheet falloff
  /// near the edge so center drags pitch/yaw smoothly and edge drags roll smoothly.
  static (double, double, double) _projectToTrackball(
    Offset point,
    Offset center,
    double radius,
  ) {
    final x = (point.dx - center.dx) / radius;
    final y = (point.dy - center.dy) / radius;
    final d2 = x * x + y * y;
    final double z = d2 <= 0.5 ? math.sqrt(1.0 - d2) : 0.5 / math.sqrt(d2);
    final invLen = 1.0 / math.sqrt(d2 + z * z);
    return (x * invLen, y * invLen, z * invLen);
  }
}
