import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/organization_entity.dart';
import '../../domain/repositories/i_organization_repository.dart';

class FirebaseOrganizationRepository implements IOrganizationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<OrganizationEntity?> getOrganization(String id) async {
    final doc = await _firestore.collection('organizations').doc(id).get();
    if (doc.exists) {
      return OrganizationEntity.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Future<OrganizationEntity?> getOrganizationByCode(String code) async {
    final query = await _firestore
        .collection('organizations')
        .where('code', isEqualTo: code)
        .limit(1)
        .get();
    
    if (query.docs.isNotEmpty) {
      return OrganizationEntity.fromJson(query.docs.first.data());
    }
    return null;
  }

  @override
  Future<void> createOrganization(OrganizationEntity organization) async {
    await _firestore
        .collection('organizations')
        .doc(organization.id)
        .set(organization.toJson());
  }
}
