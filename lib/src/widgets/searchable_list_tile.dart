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
import 'list_tile.dart';
import 'search_consumer.dart';

/// Same as [SearchableListTileGroup], but uses and requires a parent
/// [SearchConsumer] for search handling, and highlights the title text when
/// a search matches.
class SearchableListTileGroup extends StatelessWidget {
  final String id;
  final String? title;
  final Widget? trailing;
  final List<Widget> children;

  const SearchableListTileGroup(
    this.id, {
    super.key,
    this.title,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final scope = SearchConsumerScope.of(context);
    final key = scope.onGetKey(id);
    if (key == null) {
      throw Exception('Search entry with id $id not registered');
    }
    return SearchHighlightBuilder(
      id: id,
      builder: (context, highlight) => ListTileGroup(
        key: key,
        title: title,
        trailing: trailing,
        highlight: highlight,
        children: children,
      ),
    );
  }
}

/// Same as [ListTile], but uses and requires a parent [SearchConsumer] for
/// search handling, and highlights containing text when a search matches.
class SearchableListTile extends StatelessWidget {
  final String id;
  final Widget? leading;
  final Widget? trailing;
  final Widget? title;
  final Widget? subtitle;
  final bool enabled;
  final VoidCallback? onTap;
  final ListTile Function(Key?) _factory;

  const SearchableListTile._(
    this.id, {
    super.key,
    this.leading,
    this.trailing,
    this.title,
    this.subtitle,
    this.enabled = true,
    // ignore: unused_element_parameter
    this.onTap,
    required ListTile Function(Key?) factory,
  }) : _factory = factory;

  SearchableListTile(
    this.id, {
    super.key,
    this.leading,
    this.trailing,
    this.title,
    this.subtitle,
    this.enabled = true,
    this.onTap,
  }) : _factory = ((key) => ListTile(
    key: key,
    leading: leading,
    trailing: trailing,
    title: title,
    subtitle: subtitle,
    enabled: enabled,
    onTap: onTap,
  ));

  factory SearchableListTile.withSwitch(
    String id, {
    Key? key,
    Widget? leading,
    Widget? trailing,
    Widget? title,
    Widget? subtitle,
    bool enabled = true,
    required bool value,
    required void Function(bool)? onChanged,
  }) => SearchableListTile._(
    id,
    key: key,
    leading: leading,
    trailing: trailing,
    title: title,
    subtitle: subtitle,
    enabled: enabled,
    factory: (key) => ListTile.withSwitch(
      key: key,
      leading: leading,
      trailing: trailing,
      title: title,
      subtitle: subtitle,
      enabled: enabled,
      value: value,
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scope = SearchConsumerScope.of(context);
    final key = scope.onGetKey(id);
    if (key == null) {
      throw Exception('Search entry with id $id not registered');
    }
    return SearchHighlightBuilder(
      id: id,
      builder: (context, highlight) => HighlightedText(
        highlight: highlight,
        child: _factory(key),
      ),
    );
  }
}