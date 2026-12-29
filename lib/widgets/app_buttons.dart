import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Main button. The face moves down over the darker edge while pressed.
class PrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed; // null disables the button

  const PrimaryButton({super.key, required this.text, required this.onPressed});

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = BorderRadius.circular(AppRadius.button);
    final enabled = widget.onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            borderRadius: radius,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            child: SizedBox(
              height: AppButton.faceHeight + AppButton.edgeHeight,
              child: Stack(
                children: [
                  // Edge: same shape as the face, 5 points lower.
                  Positioned.fill(
                    top: AppButton.edgeHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.buttonEdge,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: AppButton.pressTime,
                    top: _pressed ? AppButton.edgeHeight : 0,
                    left: 0,
                    right: 0,
                    height: AppButton.faceHeight,
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.button,
                        borderRadius: radius,
                      ),
                      child: Text(
                        widget.text,
                        style: AppText.button.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Flat button with a thin border.
class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? textColor;
  final Color? color;
  final bool small;

  const SecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.textColor,
    this.color,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SizedBox(
      width: double.infinity,
      height: small ? 44 : AppButton.secondaryHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: color ?? colors.surface,
          foregroundColor: textColor ?? colors.text,
          side: BorderSide(color: colors.border),
          textStyle: small ? AppText.label : AppText.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(small ? 11 : AppRadius.button),
          ),
        ),
        child: Text(text),
      ),
    );
  }
}
