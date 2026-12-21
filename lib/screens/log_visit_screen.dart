import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/visits_controller.dart';
import '../data/visit.dart';
import '../theme.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/outcome_selector.dart';

/// Modern form screen for recording a shop visit locally before background sync.
class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key});

  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}

class _LogVisitScreenState extends State<LogVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _noteController = TextEditingController();
  final _noteFocusNode = FocusNode();

  Outcome? _selectedOutcome;
  String? _outcomeError;
  String? _saveError;
  bool _hasAttemptedSubmit = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _shopNameController.dispose();
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  void _handleOutcomeSelected(Outcome outcome) {
    if (_isSaving) return;
    setState(() {
      _selectedOutcome = outcome;
      _outcomeError = null;
      _saveError = null;
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final formValid = _formKey.currentState?.validate() ?? false;
    final outcomeValid = _selectedOutcome != null;

    setState(() {
      _hasAttemptedSubmit = true;
      _outcomeError = outcomeValid ? null : 'Please select a visit outcome.';
      _saveError = null;
    });

    if (!formValid || !outcomeValid) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      final controller = Get.find<VisitsController>();
      await controller.save(
        shopName: _shopNameController.text.trim(),
        outcome: _selectedOutcome!,
        note: _noteController.text.trim(),
      );
      if (mounted) {
        Get.back();
      }
    } catch (_) {
      if (!mounted) return;
      // Preserve every entered field so the user can retry without retyping.
      setState(() {
        _isSaving = false;
        _saveError = "Couldn't save this visit on your device. Your details are still here—please try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final gutter = FieldnoteSpacing.gutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: FieldnoteSpacing.maxContentWidth,
            ),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 116),
              child: Form(
                key: _formKey,
                autovalidateMode: _hasAttemptedSubmit
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CircularBackButton(
                      enabled: !_isSaving,
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(height: 18),
                    Text('Log a Visit', style: textTheme.headlineLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Record the details of your shop visit.',
                      style: textTheme.bodyMedium,
                    ),
                    if (_saveError != null) ...[
                      const SizedBox(height: 20),
                      _SaveErrorBanner(message: _saveError!),
                    ],
                    const SizedBox(height: 26),
                    const _FieldLabel(label: 'Shop name', requiredField: true),
                    const SizedBox(height: 8),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        borderRadius: FieldnoteSpacing.controlBorderRadius,
                        boxShadow: FieldnoteSpacing.softShadow,
                      ),
                      child: TextFormField(
                        controller: _shopNameController,
                        enabled: !_isSaving,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        scrollPadding: const EdgeInsets.only(bottom: 120),
                        style: textTheme.bodyLarge,
                        decoration: const InputDecoration(
                          hintText: 'Enter shop name',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a shop name.';
                          }
                          return null;
                        },
                        onChanged: (_) {
                          if (_saveError != null) {
                            setState(() => _saveError = null);
                          }
                        },
                        onFieldSubmitted: (_) => _noteFocusNode.requestFocus(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _FieldLabel(label: 'Outcome', requiredField: true),
                    const SizedBox(height: 8),
                    OutcomeSelector(
                      selected: _selectedOutcome,
                      enabled: !_isSaving,
                      errorText: _outcomeError,
                      onSelected: _handleOutcomeSelected,
                    ),
                    const SizedBox(height: 24),
                    const _FieldLabel(label: 'Note', optionalTag: true),
                    const SizedBox(height: 8),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        borderRadius: FieldnoteSpacing.controlBorderRadius,
                        boxShadow: FieldnoteSpacing.softShadow,
                      ),
                      child: TextFormField(
                        controller: _noteController,
                        focusNode: _noteFocusNode,
                        enabled: !_isSaving,
                        minLines: 4,
                        maxLines: 6,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        scrollPadding: const EdgeInsets.only(bottom: 140),
                        style: textTheme.bodyLarge,
                        decoration: const InputDecoration(
                          hintText: 'Add details about this visit...',
                          alignLabelWithHint: true,
                        ),
                        onChanged: (_) {
                          if (_saveError != null) {
                            setState(() => _saveError = null);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: FieldnoteBottomActionBar(
        label: 'Save Visit',
        busyLabel: 'Saving...',
        isBusy: _isSaving,
        onPressed: _submit,
      ),
    );
  }
}

class _CircularBackButton extends StatelessWidget {
  const _CircularBackButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: FieldnoteColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: FieldnoteColors.border),
        boxShadow: FieldnoteSpacing.softShadow,
      ),
      child: IconButton(
        onPressed: enabled ? onPressed : null,
        icon: const Icon(Icons.arrow_back_rounded, size: 20),
        color: FieldnoteColors.textPrimary,
        tooltip: 'Back',
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    this.requiredField = false,
    this.optionalTag = false,
  });

  final String label;
  final bool requiredField;
  final bool optionalTag;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (requiredField) ...[
          const SizedBox(width: 4),
          Semantics(
            label: 'required',
            child: Text(
              '*',
              style: textTheme.titleSmall?.copyWith(
                color: FieldnoteColors.failedText,
              ),
            ),
          ),
        ],
        if (optionalTag) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: const BoxDecoration(
              color: FieldnoteColors.surfaceMuted,
              borderRadius: FieldnoteSpacing.pillBorderRadius,
            ),
            child: Text('Optional', style: textTheme.labelSmall),
          ),
        ],
      ],
    );
  }
}

class _SaveErrorBanner extends StatelessWidget {
  const _SaveErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: FieldnoteColors.failedSurface,
          borderRadius: FieldnoteSpacing.controlBorderRadius,
          border: Border.all(color: FieldnoteColors.failedBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 20,
                color: FieldnoteColors.failedText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(
                    color: FieldnoteColors.failedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
