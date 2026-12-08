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

import 'package:provider/provider.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'content_switcher.dart';
import 'providers/navigation_provider.dart';
import 'providers/search_provider.dart';
import 'sidebar.dart';

class MainScaffold extends StatefulWidget {
  final String title;

  const MainScaffold({super.key, required this.title});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  bool _showSearch = false;
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChange);
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_searchFocusNode.hasFocus && !context.read<SearchProvider>().isSearching) {
      setState(() {
        _showSearch = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navigation = context.watch<NavigationProvider>();
    final search = context.read<SearchProvider>();
    return Scaffold(
      backgroundColor: theme.colorScheme.background
          .withAlpha(((theme.surfaceOpacity ?? 1) * 255).toInt()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 240,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WindowHeaderBar(
                  title: widget.title,
                  centerTitle: true,
                  backgroundColor: Colors.transparent,
                  noBorder: true,
                  isClosable: false,
                  isMaximizable: false,
                  isRestorable: false,
                  isMinimizable: false,
                  leading: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton.ghost(
                        icon: Icon(Icons.search),
                        variance: _showSearch
                            ? ButtonVariance.secondary
                            : ButtonVariance.ghost,
                        onPressed: () {
                          setState(() {
                            _showSearch = !_showSearch;
                            if (_showSearch) {
                              _searchFocusNode.requestFocus();
                            } else {
                              search.updateSearchQuery();
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  actions: [
                    IconButton.ghost(
                      icon: Icon(Icons.menu),
                      onPressed: () {},
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: kDefaultDuration,
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: _showSearch ? Padding(
                    padding: EdgeInsets.only(
                      left: 8 * theme.scaling,
                      bottom: 8 * theme.scaling,
                      right: 8 * theme.scaling,
                    ),
                    child: TextField(
                      focusNode: _searchFocusNode,
                      placeholder: Text("Search"),
                      onChanged: (value) {
                        search.updateSearchQuery(value);
                      },
                    ),
                  ) : const SizedBox(width: double.infinity, height: 0),
                ),
                const Divider(),
                Expanded(child: const Sidebar()),
              ],
            ),
          ),
          VerticalDivider(
            padding: EdgeInsets.zero,
            color: theme.colorScheme.sidebarBorder,
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.background,
              ),
              child: Column(
                children: [
                  WindowHeaderBar(
                    title: navigation.getTitle(navigation.current.page),
                    centerTitle: true,
                    backgroundColor: Colors.transparent,
                    leading: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ButtonGroup(
                          children: [
                            IconButton.ghost(
                              icon: Icon(Icons.chevron_left),
                              onPressed: navigation.canGoBack ? navigation.goBack : null,
                            ),
                            IconButton.ghost(
                              icon: Icon(Icons.chevron_right),
                              onPressed: navigation.canGoForward ? navigation.goForward : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Expanded(child: ContentSwitcher()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}