import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_theme.dart';

/// Spotify-styled login button.
class SpotifyLoginButton extends StatefulWidget {
  const SpotifyLoginButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  State<SpotifyLoginButton> createState() => _SpotifyLoginButtonState();
}

class _SpotifyLoginButtonState extends State<SpotifyLoginButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onPressed != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onPressed != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.onPressed != null
          ? () => setState(() => _isPressed = false)
          : null,
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: AppTheme.quickAnimation,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          duration: AppTheme.quickAnimation,
          opacity: widget.onPressed == null ? 0.6 : 1.0,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingLg,
              vertical: AppTheme.spacingMd,
            ),
            decoration: BoxDecoration(
              color: AppColors.accentGreen,
              borderRadius: BorderRadius.circular(AppTheme.radiusRound),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentGreen.withValues(alpha: 0.4),
                  blurRadius: _isPressed ? 8 : 16,
                  offset: Offset(0, _isPressed ? 2 : 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading) ...[
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ] else ...[
                  // Spotify icon
                  _SpotifyIcon(),
                  const SizedBox(width: 12),
                  Text(
                    AppStrings.connectWithSpotify,
                    style: AppTheme.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom Spotify icon using paths.
class _SpotifyIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: CustomPaint(
        painter: _SpotifyIconPainter(),
      ),
    );
  }
}

class _SpotifyIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw simplified Spotify icon (circle with curves)
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    canvas.drawCircle(center, radius, paint..color = Colors.white);

    // Draw the three curved lines
    paint.color = AppColors.accentGreen;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2.0;
    paint.strokeCap = StrokeCap.round;

    // Top curve
    final topPath = Path();
    topPath.moveTo(size.width * 0.25, size.height * 0.35);
    topPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.25,
      size.width * 0.75,
      size.height * 0.35,
    );
    canvas.drawPath(topPath, paint);

    // Middle curve
    final middlePath = Path();
    middlePath.moveTo(size.width * 0.3, size.height * 0.5);
    middlePath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.4,
      size.width * 0.7,
      size.height * 0.5,
    );
    canvas.drawPath(middlePath, paint);

    // Bottom curve
    final bottomPath = Path();
    bottomPath.moveTo(size.width * 0.35, size.height * 0.65);
    bottomPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.55,
      size.width * 0.65,
      size.height * 0.65,
    );
    canvas.drawPath(bottomPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
