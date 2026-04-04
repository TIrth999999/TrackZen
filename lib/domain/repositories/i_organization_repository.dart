import '../entities/organization_entity.dart';

abstract class IOrganizationRepository {
  Future<OrganizationEntity?> getOrganization(String id);
  Future<OrganizationEntity?> getOrganizationByCode(String code);
  Future<void> createOrganization(OrganizationEntity organization);
}
