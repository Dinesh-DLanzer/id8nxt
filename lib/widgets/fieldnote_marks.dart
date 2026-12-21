import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Modern rounded-squircle brand mark paired with the Fieldnote wordmark.
class FieldnoteLogoMark extends StatelessWidget {
  const FieldnoteLogoMark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: FieldnoteColors.primary,
          borderRadius: BorderRadius.circular(size * 0.3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E0F5C43),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.edit_note_rounded,
          color: FieldnoteColors.surface,
          size: size * 0.66,
        ),
      ),
    );
  }
}

/// Refined concentric tonal badge for the empty visits state (replaces clipart).
class FieldnoteEmptyIllustration extends StatelessWidget {
  const FieldnoteEmptyIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 104,
        height: 104,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FieldnoteColors.primary.withValues(alpha: 0.05),
              ),
            ),
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FieldnoteColors.primary.withValues(alpha: 0.09),
              ),
            ),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FieldnoteColors.surface,
                border: Border.all(color: FieldnoteColors.border),
                boxShadow: FieldnoteSpacing.cardShadow,
              ),
              child: const Icon(
                Icons.storefront_rounded,
                size: 26,
                color: FieldnoteColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
