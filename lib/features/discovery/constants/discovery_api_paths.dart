class DiscoveryApiPaths {
  static const branchList = '/v1/branch/list';
  static const branchInfo = '/v1/branch/info';
  static String branchServices(String branchId) =>
      '/v1/branch/$branchId/service';
  static String branchStaff(String branchId) => '/v1/branch/$branchId/staff';
  static const serviceList = '/v1/service/list';
  static const serviceGroupList = '/v1/service/group';
  static const serviceInfo = '/v1/service/info';
  static const servicePageContext = '/v1/service/page-context-for-user';
  static const provinces = '/v1/location/provinces';
  static const searchSuggestions = '/v1/search/suggestions';
  static const searchQuery = '/v1/search/query';
  static const blogHome = '/v1/blog/home';
  static const homeContentBlocks = '/v1/home/content-blocks';
  static String homeSectionItems(String sectionKey) =>
      '/v1/home/sections/$sectionKey/items';
}
