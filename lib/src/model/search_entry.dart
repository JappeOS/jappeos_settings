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

import 'package:flutter/foundation.dart';

import '../providers/navigation_provider.dart';

class SearchEntry {
  final String id;
  final NavItem page;
  final String section;
  final String title;
  final String description;
  final List<String> keywords;

  const SearchEntry({
    required this.id,
    required this.page,
    required this.section,
    required this.title,
    required this.description,
    this.keywords = const [],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchEntry &&
          id == other.id &&
          page == other.page &&
          section == other.section &&
          title == other.title &&
          description == other.description &&
          listEquals(keywords, other.keywords);

  @override
  int get hashCode => Object.hash(
        id,
        page,
        section,
        title,
        description,
        Object.hashAll(keywords), // keywords is a List, so hash its contents
      );
}