import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';

// A phone held sideways. Tablets and desktop windows are taller than this.
bool isPhoneLandscape(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width > size.height && size.height < 500;
}

/// Scrolling page with the side margins of the design.
/// On wide windows the content stays centred.
class PageBody extends StatelessWidget {
  final List<Widget> children;

  const PageBody({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Logo and app name, with the profile button on the right.
class BrandHeader extends StatelessWidget {
  final VoidCallback? onProfile;

  const BrandHeader({super.key, this.onProfile});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const SizedBox(width: 2),
          const AppIcon(AppIconType.logo),
          const SizedBox(width: 9),
          Expanded(child: Text('Resonance', style: AppText.brand)),
          if (onProfile != null)
            IconButton(
              tooltip: 'Profile',
              onPressed: onProfile,
              icon: Icon(CupertinoIcons.person, color: colors.accent, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: colors.accentSoft,
                fixedSize: const Size.square(44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Back arrow with the name of the previous screen.
class BackHeader extends StatelessWidget {
  final String title;

  const BackHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(AppRadius.badge),
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.chevron_left,
                size: 22,
                color: AppColors.of(context).accent,
              ),
              const SizedBox(width: 9),
              Text(title, style: AppText.button),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small capital letters in the accent colour.
class Eyebrow extends StatelessWidget {
  final String text;

  const Eyebrow(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppText.eyebrow.copyWith(color: AppColors.of(context).accent),
    );
  }
}

/// Eyebrow, big title and subtitle shown at the top of every screen.
class PageTitle extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final bool compact; // smaller version for landscape

  const PageTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.of(context).textMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(eyebrow),
        const SizedBox(height: 5),
        // Long titles shrink instead of breaking into two lines.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: compact ? AppText.displaySmall : AppText.display,
          ),
        ),
        SizedBox(height: compact ? 3 : 7),
        Text(
          subtitle,
          style: (compact ? AppText.bodySmall : AppText.lead).copyWith(
            color: muted,
          ),
        ),
      ],
    );
  }
}

/// White (or dark) box with a thin border.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = AppRadius.card,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Short text inside a tinted box.
class AppBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final Color? background;

  const AppBadge(this.text, {super.key, this.color, this.background});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? colors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.badge.copyWith(color: color ?? colors.accent),
      ),
    );
  }
}

/// Square with the sign of a muon charge.
class ChargeBadge extends StatelessWidget {
  final int charge;

  const ChargeBadge(this.charge, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final positive = charge > 0;
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: positive ? colors.positiveSoft : colors.negativeSoft,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Text(
        positive ? '+' : '\u2212',
        style: AppText.badge.copyWith(
          color: positive ? colors.positive : colors.negative,
        ),
      ),
    );
  }
}

/// Rounded box with the logo, used in Login and Register.
class LogoTile extends StatelessWidget {
  const LogoTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 58,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.of(context).accentSoft,
          borderRadius: BorderRadius.circular(17),
        ),
        child: const AppIcon(AppIconType.logo, size: 30),
      ),
    );
  }
}

/// Text field with its label above.
class LabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final int maxLines;
  final bool tinted; // used inside dialogs

  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.maxLines = 1,
    this.tinted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(label, style: AppText.label)),
        const SizedBox(height: 5),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            obscureText: obscureText,
            maxLines: maxLines,
            style: tinted ? AppText.bodySmall : AppText.body,
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: suffix,
              fillColor: tinted ? AppColors.of(context).background : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// Password field with the Show / Hide button.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final String? Function(String?) validator;

  const PasswordField({
    super.key,
    required this.controller,
    required this.hint,
    required this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: 'Password',
      controller: widget.controller,
      hint: widget.hint,
      validator: widget.validator,
      obscureText: !_visible,
      suffix: Padding(
        padding: const EdgeInsets.only(right: 2),
        child: TextButton.icon(
          onPressed: () => setState(() => _visible = !_visible),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.of(context).accent,
            textStyle: AppText.smallBold,
          ),
          icon: Icon(
            _visible ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
            size: 18,
          ),
          label: Text(_visible ? 'Hide' : 'Show'),
        ),
      ),
    );
  }
}

/// Grey question followed by a link, at the bottom of Login and Register.
class LinkLine extends StatelessWidget {
  final String question;
  final String link;
  final VoidCallback onTap;

  const LinkLine({
    super.key,
    required this.question,
    required this.link,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: AppText.bodySmall.copyWith(color: colors.textMuted),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: colors.accent,
            textStyle: AppText.label,
            padding: const EdgeInsets.only(left: 8),
            minimumSize: const Size(0, 44),
          ),
          child: Text(link),
        ),
      ],
    );
  }
}
