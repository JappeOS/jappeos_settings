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

import 'model/navigation_destination.dart';
import 'providers/navigation_provider.dart';
import 'providers/search_provider.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final search = context.watch<SearchProvider>();
    final theme = Theme.of(context);
    final selectedStyle = ButtonStyle.secondary();

    List<NavigationItem> items = [];
    if (search.isSearching) {
      final pages = search.searchResults.map((e) => e.page).toSet();
      final ordered = NavItem.values.where(pages.contains).toList();
      for (final item in ordered) {
        items.add(NavigationItem(
          index: item.index,
          selectedStyle: selectedStyle,
          label: Text(nav.getTitle(item)),
          child: Icon(nav.getIcon(item)),
        ));
      }
      if (!pages.contains(nav.current.page) && ordered.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          nav.current = NavigationDestination(ordered.first);
        });
      }
    } else {
      for (final item in NavItem.values) {
        items.add(NavigationItem(
          index: item.index,
          selectedStyle: selectedStyle,
          label: Text(nav.getTitle(item)),
          child: Icon(nav.getIcon(item)),
        ));
      }
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: NavigationSidebar(
            spacing: 2 * theme.scaling,
            padding: EdgeInsets.all(4 * theme.scaling),
            backgroundColor: Colors.transparent,
            index: nav.current.page.index,
            onSelected: (key) => nav.current = NavigationDestination(NavItem.values[key]),
            children: items,
          ),
        ),
      ],
    );
  }

  /*Widget _buildRedCircle(Widget child, bool enable) {
    if (!enable) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned(
          bottom: 0,
          right: 0,
          child: SizedBox.square(
            dimension: 7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(100),
                border: BoxBorder.all(
                  width: 1,
                  strokeAlign: BorderSide.strokeAlignOutside,
                  color: Theme.of(context).colorScheme.background,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }*/
}