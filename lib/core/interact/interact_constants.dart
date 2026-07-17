class InteractApiPaths {
  static const listForUser = '/v1/interact/list-for-user';
  static const customerInteractList = '/v1/customer/interact/list';

  static String serviceInteract(String mappingId) =>
      '/v1/service/$mappingId/interact';

  static String branchInteract(String branchId) =>
      '/v1/branch/$branchId/interact';
}

const kInteractListMaxRequestItems = 12;
const kInteractViewTtlMs = 24 * 60 * 60 * 1000;
const kCustomerInteractListPageSize = 6;
