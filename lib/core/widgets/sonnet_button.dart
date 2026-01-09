import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';

/// Primary button style for the Sonnet app.
enum SonnetButtonStyle {
  primary,
  secondary,
  outline,
  ghost,
  spotify,
}

/// A styled button with animations for the Sonnet app.
class SonnetButton extends StatefulWidget {
  const SonnetButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = SonnetButtonStyle.primary,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
    this.size = SonnetButtonSize.medium,
  });

  final String label;
  final VoidCallback? onPressed;
  final SonnetButtonStyle style;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;
  final SonnetButtonSize size;

  @override
  State<SonnetButton> createState() => _SonnetButtonState();
}

enum SonnetButtonSize { small, medium, large }

class _SonnetButtonState extends State<SonnetButton> {
  bool _isPressed = false;

  EdgeInsetsGeometry get _padding {
    switch (widget.size) {
      case SonnetButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 10);
      case SonnetButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 14);
      case SonnetButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 18);
    }
  }

  double get _fontSize {
    switch (widget.size) {
      case SonnetButtonSize.small:
        return 13;
      case SonnetButtonSize.medium:
        return 15;
      case SonnetButtonSize.large:
        return 17;
    }
  }

  double get _iconSize {
    switch (widget.size) {
      case SonnetButtonSize.small:
        return 18;
      case SonnetButtonSize.medium:
        return 20;
      case SonnetButtonSize.large:
        return 24;
    }
  }

  Color get _backgroundColor {
    switch (widget.style) {
      case SonnetButtonStyle.primary:
        return AppColors.primary;
      case SonnetButtonStyle.secondary:
        return AppColors.secondary;
      case SonnetButtonStyle.outline:
      case SonnetButtonStyle.ghost:
        return Colors.transparent;
      case SonnetButtonStyle.spotify:
        return AppColors.accentGreen;
    }
  }

  Color get _foregroundColor {
    switch (widget.style) {
      case SonnetButtonStyle.primary:
      case SonnetButtonStyle.spotify:
        return Colors.white;
      case SonnetButtonStyle.secondary:
        return AppColors.primary;
      case SonnetButtonStyle.outline:
      case SonnetButtonStyle.ghost:
        return AppColors.primary;
    }
  }

  BoxBorder? get _border {
    if (widget.style == SonnetButtonStyle.outline) {
      return Border.all(color: AppColors.primary, width: 2);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;

    return GestureDetector(
      onTapDown: isDisabled ? null : (_) => setState(() => _isPressed = true),
      onTapUp: isDisabled ? null : (_) => setState(() => _isPressed = false),
      onTapCancel: isDisabled ? null : () => setState(() => _isPressed = false),
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: AppTheme.quickAnimation,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          duration: AppTheme.quickAnimation,
          opacity: isDisabled ? 0.5 : 1.0,
          child: Container(
            width: widget.isExpanded ? double.infinity : null,
            padding: _padding,
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusRound),
              border: _border,
              boxShadow: widget.style == SonnetButtonStyle.primary ||
                      widget.style == SonnetButtonStyle.spotify
                  ? [
                      BoxShadow(
                        color: _backgroundColor.withValues(alpha: 0.4),
                        blurRadius: _isPressed ? 8 : 16,
                        offset: Offset(0, _isPressed ? 2 : 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize:
                  widget.isExpanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading)
                  SizedBox(
                    width: _iconSize,
                    height: _iconSize,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(_foregroundColor),
                    ),
                  )
                else if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    size: _iconSize,
                    color: _foregroundColor,
                  ),
                  const SizedBox(width: 8),
                ],
                if (!widget.isLoading)
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: _fontSize,
                      fontWeight: FontWeight.w600,
                      color: _foregroundColor,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon-only button for the Sonnet app.
class SonnetIconButton extends StatefulWidget {
  const SonnetIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 48,
    this.iconSize = 24,
    this.backgroundColor,
    this.iconColor,
    this.isActive = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool isActive;

  @override
  State<SonnetIconButton> createState() => _SonnetIconButtonState();
}

class _SonnetIconButtonState extends State<SonnetIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultIconColor = isDark ? Colors.white : AppColors.textPrimary;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: AppTheme.quickAnimation,
        curve: Curves.easeOutCubic,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.backgroundColor ??
                (widget.isActive ? AppColors.primary : Colors.transparent),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon,
            size: widget.iconSize,
            color: widget.iconColor ??
                (widget.isActive ? Colors.white : defaultIconColor),
          ),
        ),
      ),
    ).animate(target: widget.isActive ? 1 : 0).scale(
          begin: const Offset(1, 1),
          end: const Offset(1.1, 1.1),
          duration: AppTheme.quickAnimation,
        );
  }
}
