import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

// -----------------------------------------------------------------------------
// MAIN WIDGET
// -----------------------------------------------------------------------------
class ModernBackground extends StatefulWidget {
  final Widget child;
  const ModernBackground({super.key, required this.child});

  @override
  State<ModernBackground> createState() => _ModernBackgroundState();
}

class _ModernBackgroundState extends State<ModernBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Smooth continuous loop for 3D rotation/undulation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Deep void background for 3D contrast
    final backgroundColor = isDark ? const Color(0xFF020205) : const Color(0xFFFFFFFE);

    return ClipRect(
      child: Stack(
        children: [
          // 1. Background
          Positioned.fill(child: Container(color: backgroundColor)),

          // 2. High-Fidelity 3D Render
          Positioned.fill(
            child: CustomPaint(
              painter: _True3DRibbonPainter(
                animation: _controller,
                isDark: isDark,
              ),
            ),
          ),
          
          // 3. Vignette / Glare Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.5,
                  colors: [
                    Colors.transparent,
                    backgroundColor.withOpacity(0.0),
                    backgroundColor.withOpacity(0.8),
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ),

          // 4. Child Content
          widget.child,
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// MINI 3D ENGINE & PAINTER
// -----------------------------------------------------------------------------

class _True3DRibbonPainter extends CustomPainter {
  final Animation<double> animation;
  final bool isDark;

  _True3DRibbonPainter({required this.animation, required this.isDark}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    
    // Center point
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Camera/View Setup
    const fov = 800.0; // Field of View
    
    // Colors
    final c1 = isDark ? const Color(0xFF00E5FF) : const Color(0xFF00ACC1); // Cyan
    final c2 = isDark ? const Color(0xFFD500F9) : const Color(0xFF8E24AA); // Purple

    // GENERATE MESH: A twisting ribbon/plane
    // We create a grid of vertices
    const int rows = 50;  // Length of ribbon
    const int cols = 20;  // Width of ribbon
    
    List<_Vector3> vertices = [];
    List<_Quad> faces = [];

    // 1. Compute Vertices for this frame
    for (int i = 0; i < rows; i++) {
        double zBase = (i - rows / 2) * 30.0; // Distribute along Z
        
        // WAVE FUNCTIONS
        // Complex undefined undulation
        double waveY = sin(i * 0.2 + t * pi * 2) * 100.0; 
        double twist = cos(i * 0.1 + t * pi) * 2.0; // Twist angle

        for (int j = 0; j < cols; j++) {
            double xBase = (j - cols / 2) * 40.0; // Width lines
            
            // Apply Twist rotation around Z axis
            double xRot = xBase * cos(twist);
            double yRot = xBase * sin(twist);

            // Final Vertex Pos
            // We rotate everything slightly so it flows diagonally
            double x = xRot;
            double y = yRot + waveY;
            double z = zBase;

            // Global Rotation (Slowly turning the whole object)
            // Rotate around Y axis
            double rotY = t * pi * 0.5;
            double xr = x * cos(rotY) - z * sin(rotY);
            double zr = x * sin(rotY) + z * cos(rotY);
            
            // Tilt forward usually helps
            double tilt = 0.5;
            double yr = y * cos(tilt) - zr * sin(tilt);
            double zFinal = y * sin(tilt) + zr * cos(tilt) + 500.0; // Push back from camera

            vertices.add(_Vector3(xr, yr, zFinal));
        }
    }

    // 2. Generate Faces (Quads)
    for (int i = 0; i < rows - 1; i++) {
        for (int j = 0; j < cols - 1; j++) {
            int idx = i * cols + j;
            // Quad indices
            // A B
            // C D
            int a = idx;
            int b = idx + 1;
            int c = idx + cols;
            int d = idx + cols + 1;

            // Average Z for sorting
            double avgZ = (vertices[a].z + vertices[b].z + vertices[c].z + vertices[d].z) / 4.0;
            
            // Color based on position (Gradient along length i)
            double grad = i / rows;
            Color faceColor = Color.lerp(c1, c2, grad)!;

            faces.add(_Quad(a, b, d, c, avgZ, faceColor));
        }
    }

    // 3. Sort Faces (Painter's Algorithm: Back to Front)
    faces.sort((a, b) => b.z.compareTo(a.z));

    // 4. Draw Faces
    final paint = Paint()..isAntiAlias = true;
    
    for (var face in faces) {
        // Project all 4 vertices
        var vA = _project(vertices[face.v1], cx, cy, fov);
        var vB = _project(vertices[face.v2], cx, cy, fov);
        var vC = _project(vertices[face.v3], cx, cy, fov);
        var vD = _project(vertices[face.v4], cx, cy, fov);

        // Cull if behind camera
        if (vA == null || vB == null || vC == null || vD == null) continue;

        // Path
        Path p = Path()
          ..moveTo(vA.dx, vA.dy)
          ..lineTo(vB.dx, vB.dy)
          ..lineTo(vC.dx, vC.dy)
          ..lineTo(vD.dx, vD.dy)
          ..close();

        // Fill Mode (Translucent for glass effect)
        paint.style = PaintingStyle.fill;
        paint.color = face.color.withOpacity(isDark ? 0.6 : 0.4);
        
        canvas.drawPath(p, paint);
    }
  }

  Offset? _project(_Vector3 v, double cx, double cy, double fov) {
      if (v.z <= 1.0) return null; // Behind camera or too close
      double scale = fov / v.z;
      return Offset(cx + v.x * scale, cy + v.y * scale);
  }

  @override
  bool shouldRepaint(covariant _True3DRibbonPainter oldDelegate) => true;
}

// -----------------------------------------------------------------------------
// 3D HELPERS
// -----------------------------------------------------------------------------
class _Vector3 {
  final double x, y, z;
  _Vector3(this.x, this.y, this.z);
}

class _Quad {
  final int v1, v2, v3, v4;
  final double z;
  final Color color;
  _Quad(this.v1, this.v2, this.v3, this.v4, this.z, this.color);
}
