import '../../../core/http/json_parse.dart';
import '../../../core/utils/public_key.dart';

class ServiceInfoLookup {
  const ServiceInfoLookup.seo({
    required this.serviceSlug,
    required this.serviceCode,
  }) : mappingId = null,
       branchId = null,
       serviceId = null;

  const ServiceInfoLookup.byMapping({required this.mappingId})
    : serviceSlug = null,
      serviceCode = null,
      branchId = null,
      serviceId = null;

  final String? mappingId;
  final String? serviceSlug;
  final String? serviceCode;
  final String? branchId;
  final String? serviceId;
}


class ServiceInfoSeo {
  const ServiceInfoSeo({this.canonicalPath});

  factory ServiceInfoSeo.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ServiceInfoSeo();
    return ServiceInfoSeo(canonicalPath: jsonString(json['canonicalPath']));
  }

  final String? canonicalPath;
}

class ServiceInfoDetail {
  const ServiceInfoDetail({
    required this.mappingId,
    required this.id,
    this.code,
    this.internalCode,
    this.slug,
    required this.name,
    this.description,
    this.avatar,
    this.banner,
    required this.durationMinutes,
    required this.basePrice,
    required this.currency,
    required this.isOnlineBookable,
    required this.totalLikes,
    required this.totalViews,
    required this.totalBookings,
    required this.totalReviews,
    this.groupName,
    this.seo,
  });

  factory ServiceInfoDetail.fromJson(Map<String, dynamic> json) {
    final group = jsonMap(json['group']);
    final service = jsonMap(json['service']) ?? json;
    return ServiceInfoDetail(
      mappingId: jsonStringRequired(service['mappingId']),
      id: jsonStringRequired(service['id']),
      code: jsonString(service['code']),
      internalCode: jsonString(service['internalCode']),
      slug: jsonString(service['slug']),
      name: jsonStringRequired(service['name']),
      description: jsonString(service['description']),
      avatar: jsonString(service['avatar']),
      banner: jsonString(service['banner']),
      durationMinutes: jsonInt(service['durationMinutes']),
      basePrice: jsonInt(service['basePrice']),
      currency: jsonString(service['currency']) ?? 'VND',
      isOnlineBookable: jsonBool(service['isOnlineBookable'], fallback: true),
      totalLikes: jsonInt(service['totalLikes']),
      totalViews: jsonInt(service['totalViews']),
      totalBookings: jsonInt(service['totalBookings']),
      totalReviews: jsonInt(service['totalReviews']),
      groupName: jsonString(group?['name']),
      seo: ServiceInfoSeo.fromJson(jsonMap(json['seo'])),
    );
  }

  final String mappingId;
  final String id;
  final String? code;
  final String? internalCode;
  final String? slug;
  final String name;
  final String? description;
  final String? avatar;
  final String? banner;
  final int durationMinutes;
  final int basePrice;
  final String currency;
  final bool isOnlineBookable;
  final int totalLikes;
  final int totalViews;
  final int totalBookings;
  final int totalReviews;
  final String? groupName;
  final ServiceInfoSeo? seo;

  String? get productRouteSlug {
    if (slug != null && code != null) {
      return encodeServicePublicKey(slug!, code!);
    }
    return null;
  }

  String get displayCode => internalCode ?? code ?? '';
}

class ServicePageContextWorkflowStep {
  const ServicePageContextWorkflowStep({
    required this.sortOrder,
    required this.name,
    this.description,
    this.imageUrl,
  });

  factory ServicePageContextWorkflowStep.fromJson(Map<String, dynamic> json) =>
      ServicePageContextWorkflowStep(
        sortOrder: jsonInt(json['sortOrder'], fallback: 1),
        name: jsonStringRequired(json['name']),
        description: jsonString(json['description']),
        imageUrl: jsonString(json['imageUrl']),
      );

  final int sortOrder;
  final String name;
  final String? description;
  final String? imageUrl;
}

class ServicePageContextWorkflow {
  const ServicePageContextWorkflow({
    this.name,
    this.shortDescription,
    required this.stepCount,
    required this.steps,
  });

  factory ServicePageContextWorkflow.fromJson(Map<String, dynamic> json) =>
      ServicePageContextWorkflow(
        name: jsonString(json['name']),
        shortDescription: jsonString(json['shortDescription']),
        stepCount: jsonInt(json['stepCount']),
        steps: jsonObjectList(
          json['steps'],
          ServicePageContextWorkflowStep.fromJson,
        ),
      );

  final String? name;
  final String? shortDescription;
  final int stepCount;
  final List<ServicePageContextWorkflowStep> steps;
}

class ServicePageContext {
  const ServicePageContext({
    this.branch,
    this.profileImages = const [],
    this.workflow,
    this.articleHtml,
    this.summary,
  });

  factory ServicePageContext.fromJson(Map<String, dynamic> json) {
    final profile = jsonMap(json['profile']);
    return ServicePageContext(
      branch: jsonObject(json['branch'], ServicePageContextBranch.fromJson),
      profileImages: jsonStringList(profile?['images']),
      workflow: jsonObject(
        profile?['workflow'],
        ServicePageContextWorkflow.fromJson,
      ),
      articleHtml: jsonString(profile?['articleHtml']),
      summary: jsonString(profile?['summary']),
    );
  }

  final ServicePageContextBranch? branch;
  final List<String> profileImages;
  final ServicePageContextWorkflow? workflow;
  final String? articleHtml;
  final String? summary;
}

class ServicePageContextBranch {
  const ServicePageContextBranch({
    required this.id,
    required this.slug,
    required this.code,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    required this.workSchedules,
  });

  factory ServicePageContextBranch.fromJson(Map<String, dynamic> json) =>
      ServicePageContextBranch(
        id: jsonStringRequired(json['id']),
        slug: jsonStringRequired(json['slug']),
        code: jsonStringRequired(json['code']),
        name: jsonStringRequired(json['name']),
        address: jsonString(json['address']),
        latitude: jsonDouble(json['latitude']),
        longitude: jsonDouble(json['longitude']),
        workSchedules: jsonObjectList(
          json['workSchedules'],
          BranchWorkScheduleRef.fromJson,
        ),
      );

  final String id;
  final String slug;
  final String code;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final List<BranchWorkScheduleRef> workSchedules;

  String get shopRouteSlug => encodeBranchPublicKey(slug, code);
}

class BranchWorkScheduleRef {
  const BranchWorkScheduleRef({
    required this.dayOfWeek,
    required this.isClosed,
    this.openTime,
    this.closeTime,
  });

  factory BranchWorkScheduleRef.fromJson(Map<String, dynamic> json) =>
      BranchWorkScheduleRef(
        dayOfWeek: jsonInt(json['dayOfWeek'], fallback: 1),
        isClosed: jsonBool(json['isClosed']),
        openTime: jsonString(json['openTime']),
        closeTime: jsonString(json['closeTime']),
      );

  final int dayOfWeek;
  final bool isClosed;
  final String? openTime;
  final String? closeTime;
}
