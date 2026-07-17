import '../../../core/http/json_parse.dart';

class HomeContentTitle {
  const HomeContentTitle({
    required this.visible,
    required this.align,
    required this.placement,
    this.text,
    this.textKey,
    this.textByLocale = const {},
  });

  factory HomeContentTitle.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HomeContentTitle(
        visible: false,
        align: 'left',
        placement: 'outside',
      );
    }
    final localeMap = jsonMap(json['textByLocale']) ?? const {};
    return HomeContentTitle(
      visible: jsonBool(json['visible']),
      align: jsonString(json['align']) ?? 'left',
      placement: jsonString(json['placement']) ?? 'outside',
      text: jsonString(json['text']),
      textKey: jsonString(json['textKey']),
      textByLocale: localeMap.map(
        (key, value) => MapEntry(key.toString(), jsonString(value) ?? ''),
      ),
    );
  }

  final bool visible;
  final String align;
  final String placement;
  final String? text;
  final String? textKey;
  final Map<String, String> textByLocale;

  String resolveTitle({String locale = 'vi'}) {
    if (text != null && text!.trim().isNotEmpty) return text!;
    final localized = textByLocale[locale] ?? textByLocale['vi'];
    if (localized != null && localized.trim().isNotEmpty) return localized;
    return textKey ?? '';
  }
}

class HomeContentViewAll {
  const HomeContentViewAll({
    required this.enabled,
    this.href,
    this.label,
    this.labelByLocale = const {},
    this.labelKey,
  });

  factory HomeContentViewAll.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HomeContentViewAll(enabled: false);
    }
    final localeMap = jsonMap(json['labelByLocale']) ?? const {};
    return HomeContentViewAll(
      enabled: jsonBool(json['enabled']),
      href: jsonString(json['href']),
      label: jsonString(json['label']),
      labelKey: jsonString(json['labelKey']),
      labelByLocale: localeMap.map(
        (key, value) => MapEntry(key.toString(), jsonString(value) ?? ''),
      ),
    );
  }

  final bool enabled;
  final String? href;
  final String? label;
  final Map<String, String> labelByLocale;
  final String? labelKey;

  String resolveLabel({String locale = 'vi'}) {
    if (label != null && label!.trim().isNotEmpty) return label!;
    final localized = labelByLocale[locale] ?? labelByLocale['vi'];
    if (localized != null && localized.trim().isNotEmpty) return localized;
    return labelKey ?? 'Xem tất cả';
  }
}

class HomeContentSource {
  const HomeContentSource({
    required this.kind,
    this.ref,
    this.url,
    this.method,
  });

  factory HomeContentSource.fromJson(Map<String, dynamic> json) {
    return HomeContentSource(
      kind: jsonStringRequired(json['kind']),
      ref: jsonString(json['ref']),
      url: jsonString(json['url']),
      method: jsonString(json['method']),
    );
  }

  final String kind;
  final String? ref;
  final String? url;
  final String? method;
}

class HomeContentBlock {
  const HomeContentBlock({
    required this.id,
    required this.sectionKey,
    required this.order,
    required this.sectionType,
    required this.isActive,
    required this.isView,
    this.title,
    this.viewAll,
    required this.contentSource,
    required this.maxItems,
    this.entityType,
  });

  factory HomeContentBlock.fromJson(Map<String, dynamic> json) {
    return HomeContentBlock(
      id: jsonStringRequired(json['id']),
      sectionKey: jsonStringRequired(json['sectionKey']),
      order: jsonInt(json['order']),
      sectionType: jsonStringRequired(json['sectionType']),
      isActive: jsonBool(json['isActive'], fallback: true),
      isView: jsonBool(json['isView'], fallback: true),
      title: HomeContentTitle.fromJson(jsonMap(json['title'])),
      viewAll: HomeContentViewAll.fromJson(jsonMap(json['viewAll'])),
      contentSource: HomeContentSource.fromJson(
        requireJsonMap(json['contentSource'], field: 'contentSource'),
      ),
      maxItems: jsonInt(json['maxItems'], fallback: 10),
      entityType: jsonString(json['entityType']),
    );
  }

  final String id;
  final String sectionKey;
  final int order;
  final String sectionType;
  final bool isActive;
  final bool isView;
  final HomeContentTitle? title;
  final HomeContentViewAll? viewAll;
  final HomeContentSource contentSource;
  final int maxItems;
  final String? entityType;
}

class HomeContentBlocksResult {
  const HomeContentBlocksResult({
    required this.blocks,
    required this.version,
    required this.source,
    this.layoutKey,
  });

  factory HomeContentBlocksResult.fromJson(Map<String, dynamic> json) {
    final meta = jsonMap(json['meta']) ?? const {};
    return HomeContentBlocksResult(
      blocks: jsonObjectList(json['blocks'], HomeContentBlock.fromJson),
      version: jsonString(meta['version']) ?? '1.0.0',
      source: jsonString(meta['source']) ?? 'static_config',
      layoutKey: jsonString(meta['layoutKey']),
    );
  }

  final List<HomeContentBlock> blocks;
  final String version;
  final String source;
  final String? layoutKey;
}
