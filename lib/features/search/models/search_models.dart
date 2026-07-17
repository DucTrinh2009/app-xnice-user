import '../../../core/http/json_parse.dart';
import '../../../core/utils/public_key.dart';
import '../../branch/models/branch_list_models.dart';

class SearchQueryServiceItem {
  const SearchQueryServiceItem({
    required this.id,
    required this.slug,
    required this.code,
    required this.serviceUrl,
    required this.name,
    required this.groupName,
    required this.brandName,
    this.branchAddress,
    this.imageUrl,
    required this.basePrice,
    required this.durationMinutes,
  });

  factory SearchQueryServiceItem.fromJson(Map<String, dynamic> json) =>
      SearchQueryServiceItem(
        id: jsonStringRequired(json['id']),
        slug: jsonStringRequired(json['slug']),
        code: jsonStringRequired(json['code']),
        serviceUrl: jsonString(json['serviceUrl']) ?? '',
        name: jsonStringRequired(json['name']),
        groupName: jsonString(json['groupName']) ?? '',
        brandName: jsonStringRequired(json['brandName']),
        branchAddress: jsonString(json['branchAddress']),
        imageUrl: jsonString(json['imageUrl']),
        basePrice: jsonInt(json['basePrice']),
        durationMinutes: jsonInt(json['durationMinutes']),
      );

  final String id;
  final String slug;
  final String code;
  final String serviceUrl;
  final String name;
  final String groupName;
  final String brandName;
  final String? branchAddress;
  final String? imageUrl;
  final int basePrice;
  final int durationMinutes;

  String get productRouteSlug => encodeServicePublicKey(slug, code);
}

class SearchTrendItem {
  const SearchTrendItem({
    required this.id,
    required this.keyword,
    this.description,
    required this.resolutionType,
    this.targetEntityType,
    this.targetEntityPath,
  });

  factory SearchTrendItem.fromJson(Map<String, dynamic> json) =>
      SearchTrendItem(
        id: jsonStringRequired(json['id']),
        keyword: jsonStringRequired(json['keyword']),
        description: jsonString(json['description']),
        resolutionType: jsonString(json['resolutionType']) ?? 'free_text',
        targetEntityType: jsonString(json['targetEntityType']),
        targetEntityPath: jsonString(json['targetEntityPath']),
      );

  SearchSuggestionItem toSuggestionItem() => SearchSuggestionItem(
    id: id,
    keyword: keyword,
    description: description,
    resolutionType: resolutionType,
    targetEntityType: targetEntityType,
    targetEntityPath: targetEntityPath,
  );

  final String id;
  final String keyword;
  final String? description;
  final String resolutionType;
  final String? targetEntityType;
  final String? targetEntityPath;
}

class SearchSuggestionsResult {
  const SearchSuggestionsResult({
    required this.items,
    required this.trends,
    required this.mode,
  });

  factory SearchSuggestionsResult.fromJson(Map<String, dynamic> json) {
    final groups = jsonMap(json['groups']) ?? {};
    final items = <SearchSuggestionItem>[];
    final mode = jsonString(json['mode']) ?? 'prefix';

    for (final key in ['freeText', 'branches', 'services', 'staff']) {
      final group = jsonMap(groups[key]);
      final groupItems = jsonMapList(group?['items']);
      for (final raw in groupItems) {
        items.add(SearchSuggestionItem.fromJson(raw));
      }
    }

    final trends = <SearchTrendItem>[];
    if (mode == 'pinned') {
      final freeTextGroup = jsonMap(groups['freeText']);
      final freeTextItems = jsonMapList(freeTextGroup?['items']);
      for (final raw in freeTextItems.take(5)) {
        trends.add(SearchTrendItem.fromJson(raw));
      }
    }

    return SearchSuggestionsResult(items: items, trends: trends, mode: mode);
  }

  final List<SearchSuggestionItem> items;
  final List<SearchTrendItem> trends;
  final String mode;
}

class SearchSuggestionItem {
  const SearchSuggestionItem({
    required this.id,
    required this.keyword,
    this.description,
    required this.resolutionType,
    this.targetEntityType,
    this.targetEntityPath,
  });

  factory SearchSuggestionItem.fromJson(Map<String, dynamic> json) =>
      SearchSuggestionItem(
        id: jsonStringRequired(json['id']),
        keyword: jsonStringRequired(json['keyword']),
        description: jsonString(json['description']),
        resolutionType: jsonString(json['resolutionType']) ?? 'free_text',
        targetEntityType: jsonString(json['targetEntityType']),
        targetEntityPath: jsonString(json['targetEntityPath']),
      );

  final String id;
  final String keyword;
  final String? description;
  final String resolutionType;
  final String? targetEntityType;
  final String? targetEntityPath;
}

class SearchQueryBranchItem {
  const SearchQueryBranchItem({
    required this.id,
    required this.slug,
    required this.code,
    required this.name,
    this.address,
    this.avatar,
    required this.services,
  });

  factory SearchQueryBranchItem.fromJson(Map<String, dynamic> json) =>
      SearchQueryBranchItem(
        id: jsonStringRequired(json['id']),
        slug: jsonStringRequired(json['slug']),
        code: jsonStringRequired(json['code']),
        name: jsonStringRequired(json['name']),
        address: jsonString(json['address']),
        avatar: jsonString(json['avatar']),
        services: jsonObjectList(
          json['services'],
          BranchServicePreview.fromJson,
        ),
      );

  final String id;
  final String slug;
  final String code;
  final String name;
  final String? address;
  final String? avatar;
  final List<BranchServicePreview> services;

  String get shopRouteSlug => encodeBranchPublicKey(slug, code);
}

class SearchQueryStaffItem {
  const SearchQueryStaffItem({
    required this.id,
    required this.code,
    required this.name,
    this.nickName,
    this.roleTitle,
    this.specialties,
    this.avatar,
    required this.branchId,
    required this.branchSlug,
    required this.branchCode,
    required this.branchUrl,
    required this.branchName,
    this.branchAddress,
  });

  factory SearchQueryStaffItem.fromJson(Map<String, dynamic> json) =>
      SearchQueryStaffItem(
        id: jsonStringRequired(json['id']),
        code: jsonStringRequired(json['code']),
        name: jsonStringRequired(json['name']),
        nickName: jsonString(json['nickName']),
        roleTitle: jsonString(json['roleTitle']),
        specialties: jsonString(json['specialties']),
        avatar: jsonString(json['avatar']),
        branchId: jsonStringRequired(json['branchId']),
        branchSlug: jsonStringRequired(json['branchSlug']),
        branchCode: jsonStringRequired(json['branchCode']),
        branchUrl: jsonStringRequired(json['branchUrl']),
        branchName: jsonStringRequired(json['branchName']),
        branchAddress: jsonString(json['branchAddress']),
      );

  final String id;
  final String code;
  final String name;
  final String? nickName;
  final String? roleTitle;
  final String? specialties;
  final String? avatar;
  final String branchId;
  final String branchSlug;
  final String branchCode;
  final String branchUrl;
  final String branchName;
  final String? branchAddress;

  String get shopRouteSlug => encodeBranchPublicKey(branchSlug, branchCode);
}

class SearchQueryResult {
  const SearchQueryResult({
    required this.branches,
    required this.services,
    required this.staff,
    required this.query,
  });

  factory SearchQueryResult.fromJson(Map<String, dynamic> json) {
    final groups = jsonMap(json['groups']) ?? {};
    final branchGroup = jsonMap(groups['branches']) ?? {};
    final serviceGroup = jsonMap(groups['services']) ?? {};
    final staffGroup = jsonMap(groups['staff']) ?? {};
    return SearchQueryResult(
      branches: jsonObjectList(
        branchGroup['items'],
        SearchQueryBranchItem.fromJson,
      ),
      services: jsonObjectList(
        serviceGroup['items'],
        SearchQueryServiceItem.fromJson,
      ),
      staff: jsonObjectList(staffGroup['items'], SearchQueryStaffItem.fromJson),
      query: jsonStringRequired(json['query']),
    );
  }

  final List<SearchQueryBranchItem> branches;
  final List<SearchQueryServiceItem> services;
  final List<SearchQueryStaffItem> staff;
  final String query;
}
