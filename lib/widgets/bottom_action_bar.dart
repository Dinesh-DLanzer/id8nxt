import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Floating full-width pill action bar hovering above a soft canvas fade.
class FieldnoteBottomActionBar extends StatelessWidget {
  const FieldnoteBottomActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isBusy = false,
    this.busyLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isBusy;
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final gutter = FieldnoteSpacing.gutter(MediaQuery.sizeOf(context).width);
    final text = isBusy ? (busyLabel ?? label) : label;
    final disabled = isBusy || onPressed == null;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            FieldnoteColors.canvas.withValues(alpha: 0),
            FieldnoteColors.canvas.withValues(alpha: 0.92),
            FieldnoteColors.canvas,
          ],
          stops: const [0, 0.35, 1],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: FieldnoteSpacing.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: FieldnoteSpacing.pillBorderRadius,
                  boxShadow: disabled ? null : FieldnoteSpacing.ctaShadow,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isBusy ? null : onPressed,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isBusy) ...[
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: FieldnoteColors.disabledText,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ] else if (icon != null) ...[
                          Icon(icon, size: 20),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
