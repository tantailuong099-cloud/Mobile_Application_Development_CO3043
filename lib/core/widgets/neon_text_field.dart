import 'package:flutter/material.dart';
import '../theme/neon_tokens.dart';
import 'neon_border.dart';

/// Text input that shows a static [NeonTokens.borderIdle] border when idle
/// and transitions to an animated [NeonBorder] when focused.
class NeonTextField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? labelText;
  final String? hintText;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final int? maxLength;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;

  const NeonTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
    this.validator,
  });

  @override
  State<NeonTextField> createState() => _NeonTextFieldState();
}

class _NeonTextFieldState extends State<NeonTextField> {
  FocusNode? _internalFocusNode;
  bool _hasFocus = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChange);
    _hasFocus = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant NeonTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      _effectiveFocusNode.addListener(_onFocusChange);
      _hasFocus = _effectiveFocusNode.hasFocus;
    }
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {
        _hasFocus = _effectiveFocusNode.hasFocus;
      });
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final field = TextFormField(
      controller: widget.controller,
      focusNode: _effectiveFocusNode,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      style: const TextStyle(
        color: NeonTokens.textPrimary,
        fontSize: 15,
        fontWeight: NeonTokens.weightBody,
      ),
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        filled: true,
        fillColor: NeonTokens.surface,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NeonTokens.space16,
          vertical: NeonTokens.space16,
        ),
        prefixIcon: widget.prefixIcon != null
            ? Icon(
                widget.prefixIcon,
                color: _hasFocus
                    ? NeonTokens.neonCyan
                    : NeonTokens.textSecondary,
                size: 20,
              )
            : null,
        suffixIcon: widget.suffixIcon,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_hasFocus && !hasError)
          NeonBorder(
            borderWidth: NeonTokens.borderWidth,
            radius: NeonTokens.radiusButton,
            duration: NeonTokens.durationCard,
            glowBlur: NeonTokens.glowBlur,
            glowOpacity: NeonTokens.glowOpacity,
            fillColor: NeonTokens.surface,
            child: field,
          )
        else
          Container(
            decoration: BoxDecoration(
              color: NeonTokens.surface,
              borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
              border: Border.all(
                color: hasError ? NeonTokens.error : NeonTokens.borderIdle,
                width: NeonTokens.borderWidth,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                NeonTokens.radiusButton - NeonTokens.borderWidth,
              ),
              child: field,
            ),
          ),
        if (hasError) ...[
          const SizedBox(height: NeonTokens.space4),
          Padding(
            padding: const EdgeInsets.only(left: NeonTokens.space8),
            child: Text(
              widget.errorText!,
              style: const TextStyle(
                color: NeonTokens.error,
                fontSize: 12,
                fontWeight: NeonTokens.weightBody,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
