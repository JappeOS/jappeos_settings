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

import '../model/search_entry.dart';
import '../pages/appearance/appearance_page.dart';
import '../pages/network/network_page.dart';

class SearchProvider extends ChangeNotifier {
  String _searchQuery = "";
  final Map<String, SearchEntry> _searchIndex = {
    ...AppearancePage.searchEntries.entries,
    ...NetworkPage.searchEntries.entries,
  };
  List<SearchEntry> _searchResults = [];
  Map<String, SearchEntry> _searchResultsMap = {};

  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.isNotEmpty;
  List<SearchEntry> get searchResults
      => List<SearchEntry>.unmodifiable(_searchResults);
  Map<String, SearchEntry> get searchResultsById
      => Map<String, SearchEntry>.unmodifiable(_searchResultsMap);

  void updateSearchQuery([String query = '']) {
    _searchQuery = query;

    if (_searchQuery.isEmpty) {
      _searchResults = [];
      _searchResultsMap = {};
      notifyListeners();
      return;
    }

    final terms = query.toLowerCase().trim().split(
      RegExp(r'\s+'),
    ).where((term) => term.isNotEmpty);

    if (terms.isEmpty) {
      _searchResults = [];
      _searchResultsMap = {};
      notifyListeners();
      return;
    }

    final results = _searchIndex.values.where((setting) {
      final searchableText = [
        setting.title,
        setting.description,
        setting.section,
        ...setting.keywords,
      ].join(' ').toLowerCase();

      return terms.every(searchableText.contains);
    }).toList();

    _searchResults = results;
    _searchResultsMap.clear();
    for (final entry in results) {
      _searchResultsMap[entry.id] = entry;
    }
    notifyListeners();
  }
}