//  jappeos_settings, A GUI app for managing settings for JappeOS.
//  Copyright (C) 2026  The JappeOS team.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU Affero General Public License as
//  published by the Free Software Foundation, either version 3 of the
//  License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU Affero General Public License for more details.
//
//  You should have received a copy of the GNU Affero General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'highlighted_text.dart';

class ListTileGroup extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final List<Widget> children;
  final bool highlight;

  const ListTileGroup({
    super.key,
    this.title,
    this.trailing,
    required this.children,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 750 * theme.scaling),
      child: Padding(
        padding: EdgeInsets.all(theme.scaling * 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: (title != null && title!.isNotEmpty) || trailing != null
                  ? (theme.typography.base.fontSize! + 20 * theme.scaling)
                  : 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (title != null)
                    Expanded(
                      child: HighlightedText(
                        highlight: highlight,
                        child: Text(
                          title!,
                          style: theme.typography.bold,
                        ),
                      ),
                    )
                  else
                    Spacer(),
                  if (trailing != null) ...[
                    Gap(theme.scaling * 4),
                    trailing!,
                  ],
                ],
              ),
            ),
            OutlinedContainer(
              backgroundColor: theme.colorScheme.sidebar,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final child in children) ...[
                    child,
                    if (child != children.last)
                      Divider(
                        indent: theme.scaling * 8,
                        endIndent: theme.scaling * 8,
                        height: theme.scaling * 1,
                        thickness: theme.scaling * 1,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ListTile extends StatelessWidget {
  final Widget? leading;
  final Widget? trailing;
  final Widget? title;
  final Widget? subtitle;
  final bool enabled;
  final VoidCallback? onTap;

  const ListTile({
    super.key,
    this.leading,
    this.trailing,
    this.title,
    this.subtitle,
    this.enabled = true,
    this.onTap,
  });

  factory ListTile.withSwitch({
    Key? key,
    Widget? leading,
    Widget? trailing,
    Widget? title,
    Widget? subtitle,
    bool enabled = true,
    required bool value,
    required void Function(bool)? onChanged,
  }) => ListTile(
    key: key,
    leading: leading,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ?trailing,
        Switch(
          enabled: enabled,
          value: value,
          onChanged: onChanged,
        ),
      ],
    ),
    title: title,
    subtitle: subtitle,
    enabled: enabled,
    onTap: () => onChanged?.call(!value),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ButtonStyleOverride(
      decoration: (context, states, value) {
        if (value is BoxDecoration) {
          return value.copyWith(
            borderRadius: BorderRadius.zero,
          );
        }
        return value;
      },
      child: DefaultTextStyle.merge(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        child: SizedBox(
          height: theme.typography.base.fontSize! * 2 + 14 * theme.scaling,
          child: GhostButton(
            enabled: enabled,
            alignment: Alignment.centerLeft,
            leading: leading != null ? ButtonStyleOverride(child: leading!) : null,
            trailing: trailing != null ? ButtonStyleOverride(child: trailing!) : null,
            onPressed: enabled ? onTap : null,
            child: Padding(
              padding: EdgeInsetsGeometry.symmetric(horizontal: 6 * theme.scaling),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 2 * theme.scaling,
                children: [
                  ?title,
                  ?subtitle?.xSmall().muted(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomListTile extends StatelessWidget {
  final Widget child;
  final bool enabled;

  const CustomListTile({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Theme.of(context).scaling * 12),
      child: _enabledGate(context, child),
    );
  }

  Widget _enabledGate(BuildContext context, Widget child) {
    return IgnorePointer(
      ignoring: !enabled,
      child: _disableTextAndIcons(
        context,
        !enabled,
        child,
      ),
    );
  }

  Widget _disableTextAndIcons(BuildContext context, bool disable, Widget child) {
    if (!disable) return child;

    final theme = Theme.of(context);
    return DefaultTextStyle.merge(
      style: TextStyle(
        color: theme.colorScheme.mutedForeground,
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          color: theme.colorScheme.mutedForeground,
        ),
        child: child,
      ),
    );
  }
}