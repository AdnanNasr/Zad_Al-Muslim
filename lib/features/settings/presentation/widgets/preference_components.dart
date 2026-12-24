import 'package:material_ui/material_ui.dart';

class PreferenceSection extends StatelessWidget {
  const PreferenceSection({
    super.key,
    required this.title,
    required this.children,
  });
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 10),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Material(
            color: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) const Divider(indent: 16, endIndent: 16),
                  child,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared layout for navigation, selection, switch and destructive action rows.
class PreferenceTile extends StatelessWidget {
  const PreferenceTile({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.value,
    this.onTap,
    this.switchValue,
    this.onChanged,
    this.busy = false,
    this.destructive = false,
  });
  final String title;
  final IconData icon;
  final String? subtitle, value;
  final VoidCallback? onTap;
  final bool? switchValue;
  final ValueChanged<bool>? onChanged;
  final bool busy, destructive;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final foreground = destructive ? c.error : c.onSurface;
    return InkWell(
      onTap: busy ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: destructive ? c.errorContainer : c.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 21,
                color: destructive ? c.onErrorContainer : c.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (value != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      value!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.primary,
                        height: 1.6,
                      ),
                    ),
                  ],
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (busy)
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.primary,
                ),
              )
            else if (switchValue != null)
              Semantics(
                label: title,
                child: Switch(value: switchValue!, onChanged: onChanged),
              )
            else if (onTap != null)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: c.onSurfaceVariant,
                textDirection: Directionality.of(context),
              ),
          ],
        ),
      ),
    );
  }
}

class PreferenceSelectionDialog extends StatelessWidget {
  const PreferenceSelectionDialog({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.closeLabel,
    this.busy = false,
  });
  final String title, closeLabel;
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, option) in options.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: selected == index
                      ? c.primaryContainer
                      : c.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: busy ? null : () => onSelected(index),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                color: selected == index
                                    ? c.onPrimaryContainer
                                    : c.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (selected == index)
                            Icon(
                              Icons.check_circle_rounded,
                              color: c.onPrimaryContainer,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (busy) const LinearProgressIndicator(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: Text(closeLabel),
        ),
      ],
    );
  }
}
