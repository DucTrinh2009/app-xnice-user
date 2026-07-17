class BranchListFilters {
  const BranchListFilters({
    this.provinceId,
    this.partnerType,
    this.sortBy = 'views',
    this.keyword,
  });

  final String? provinceId;
  final String? partnerType;
  final String sortBy;
  final String? keyword;

  BranchListFilters copyWith({
    String? provinceId,
    bool clearProvince = false,
    String? partnerType,
    bool clearPartnerType = false,
    String? sortBy,
    String? keyword,
    bool clearKeyword = false,
  }) {
    return BranchListFilters(
      provinceId: clearProvince ? null : (provinceId ?? this.provinceId),
      partnerType:
          clearPartnerType ? null : (partnerType ?? this.partnerType),
      sortBy: sortBy ?? this.sortBy,
      keyword: clearKeyword ? null : (keyword ?? this.keyword),
    );
  }

  bool get hasActiveFilters =>
      provinceId != null || partnerType != null || sortBy != 'views';
}
