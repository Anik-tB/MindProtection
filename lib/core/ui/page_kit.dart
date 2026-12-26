import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'liquid_glass.dart';

/// A page with a title and a back button.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.children, this.actions, this.bottom});

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        body: LiquidBackground(
          child: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(children: [
                  if (Navigator.canPop(context)) const BackButton() else const SizedBox(width: 12),
                  Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
                  ...?actions,
                ]),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  itemCount: children.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (_, i) => children[i],
                ),
              ),
              if (bottom != null) bottom!,
            ]),
          ),
        ),
      );
}

/// A panel with an optional title and rows below each other.
class PanelGroup extends StatelessWidget {
  const PanelGroup({super.key, this.title, this.hint, required this.children, this.action});

  final String? title;
  final String? hint;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) => LiquidGlassPanel(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (title != null) SectionTitle(title: title!, action: action),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(hint!, style: Theme.of(context).textTheme.bodyMedium),
            ),
          if (title != null || hint != null) const SizedBox(height: 8),
          ...children,
        ]),
      );
}

class SettingLink extends StatelessWidget {
  const SettingLink({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Material: the ink of a tap needs one, the panel has none.
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Icon(icon, size: 22, color: color ?? AppTheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: text.titleSmall?.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Text(subtitle!, style: text.bodySmall?.copyWith(color: AppTheme.textSecondary, fontSize: 12)),
                ]),
              ),
              const SizedBox(width: 8),
              trailing ??
                  (onTap == null ? const SizedBox.shrink() : Icon(Icons.chevron_right_rounded, color: AppTheme.textHint)),
            ]),
          ),
        ),
      ),
    );
  }
}

class SettingSwitch extends StatelessWidget {
  const SettingSwitch({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: SettingLink(
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: onChanged == null ? null : () => onChanged!(!value),
          trailing: Switch(value: value, onChanged: onChanged),
        ),
      );
}

void showNote(BuildContext context, String text, {bool isError = false}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppTheme.surfaceTint,
      content: Row(children: [
        Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
            color: isError ? AppTheme.error : AppTheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(color: AppTheme.textPrimary))),
      ]),
    ));
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
  bool isDanger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: isDanger ? FilledButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.black) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Asks for one text. Null when it was cancelled.
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String label,
  String action = 'Save',
  String initial = '',
  String? hint,
  int? maxLength,
  bool obscure = false,
  TextInputType? keyboard,
  String? Function(String value)? check,
}) =>
    showDialog<String>(
      context: context,
      builder: (context) => _TextDialog(
        title: title,
        label: label,
        action: action,
        initial: initial,
        hint: hint,
        maxLength: maxLength,
        obscure: obscure,
        keyboard: keyboard,
        check: check,
      ),
    );

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.action,
    required this.initial,
    this.hint,
    this.maxLength,
    required this.obscure,
    this.keyboard,
    this.check,
  });

  final String title, label, action, initial;
  final String? hint;
  final int? maxLength;
  final bool obscure;
  final TextInputType? keyboard;
  final String? Function(String value)? check;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final error = widget.check?.call(_text.text);
    if (error != null) {
      setState(() => _error = error);
    } else {
      Navigator.pop(context, _text.text);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          controller: _text,
          autofocus: true,
          obscureText: widget.obscure,
          maxLength: widget.maxLength,
          keyboardType: widget.keyboard,
          onSubmitted: (_) => _done(),
          decoration: InputDecoration(labelText: widget.label, hintText: widget.hint, errorText: _error, errorMaxLines: 3),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _done, child: Text(widget.action)),
        ],
      );
}

String clock(int minutes) =>
    '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

String duration(int minutes) => minutes < 60
    ? '$minutes min'
    : minutes % 60 == 0
        ? '${minutes ~/ 60} h'
        : '${minutes ~/ 60} h ${minutes % 60} min';
