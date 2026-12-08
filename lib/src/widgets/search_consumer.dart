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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:provider/provider.dart';

import '../model/search_entry.dart';
import '../providers/navigation_provider.dart';
import '../providers/search_provider.dart';

class SearchConsumerScope extends InheritedWidget {
  final GlobalKey? Function(String id) onGetKey;
  final Set<String> highlightedIds;
  final Stream<Set<String>> onHighlightedIdsUpdated;

  const SearchConsumerScope({
    required this.onGetKey,
    required this.highlightedIds,
    required this.onHighlightedIdsUpdated,
    required super.child,
    super.key,
  });

  static SearchConsumerScope of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<SearchConsumerScope>();
    assert(scope != null, 'No SearchConsumerScope found in context');
    return scope!;
  }

  @override
  bool updateShouldNotify(SearchConsumerScope oldWidget) => false;
}

/// Consumes state from [SearchProvider] and passes data to children that need
/// to use `onGetKey` or `_highlightedIds`.
class SearchConsumer extends StatefulWidget {
  final NavItem page;
  final GlobalKey? Function(String id) onGetKey;
  final void Function(Set<String> highlightedIds)? onHighlightedIdsUpdated;
  final Widget child;

  const SearchConsumer({
    super.key,
    required this.page,
    required this.onGetKey,
    this.onHighlightedIdsUpdated,
    required this.child,
  });

  @override
  State<SearchConsumer> createState() => _SearchConsumerState();
}

class _SearchConsumerState extends State<SearchConsumer> {
  String? _lastFocusRequest;
  List<SearchEntry> _searchResults = [];
  Set<String> _highlightedIds = {};
  final _onHighlightedIdsUpdated = StreamController<Set<String>>.broadcast();

  @override
  void dispose() {
    _onHighlightedIdsUpdated.close();
    super.dispose();
  }

  void _focusSearched(List<SearchEntry> searchResults) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (listEquals(_searchResults, searchResults)) return;
      _searchResults = searchResults;

      _highlightedIds = _searchResults
        .where((entry) => entry.page == widget.page)
        .map((entry) => entry.id)
        .toSet();
      widget.onHighlightedIdsUpdated?.call(_highlightedIds);
      _onHighlightedIdsUpdated.add(_highlightedIds);
    });

    final id = searchResults.isNotEmpty ? searchResults[0].id : null;
    if (id == _lastFocusRequest) return;
    _lastFocusRequest = id;

    if (id == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final targetContext = widget.onGetKey.call(id)?.currentContext;
      if (targetContext == null) return;

      Scrollable.ensureVisible(
        targetContext,
        duration: kDefaultDuration,
        alignment: 0.3,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchProvider>(
      builder: (_, search, _) {
        _focusSearched(search.searchResults);
        return SearchConsumerScope(
          onGetKey: widget.onGetKey,
          highlightedIds: _highlightedIds,
          onHighlightedIdsUpdated: _onHighlightedIdsUpdated.stream,
          child: widget.child,
        );
      },
    );
  }
}

class SearchHighlightBuilder extends StatelessWidget {
  final String id;
  final Widget Function(BuildContext, bool) builder;

  const SearchHighlightBuilder({
    super.key,
    required this.id,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchProvider>(
      builder: (context, search, _) {
        final entry = search.searchResultsById[id];
        return builder(context, entry != null);
      }
    );
  }
}