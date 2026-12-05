import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseEstablishmentDataSource {
  SupabaseEstablishmentDataSource(this.client);
  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> myEstablishments() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return [];

    final memberships = await client
        .from('establishment_members')
        .select('establishment_id')
        .eq('user_id', userId);

    final ids = memberships
        .map((row) => row['establishment_id'] as String)
        .toList();

    if (ids.isEmpty) return [];

    final response = await client
        .from('establishments')
        .select()
        .inFilter('id', ids)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<String?> membershipRole(String establishmentId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return null;

    final row = await client
        .from('establishment_members')
        .select('membership_role')
        .eq('establishment_id', establishmentId)
        .eq('user_id', userId)
        .maybeSingle();

    return row?['membership_role'] as String?;
  }

  Future<Map<String, dynamic>?> establishment(String id) async {
    if (await membershipRole(id) == null) return null;
    final response = await client
        .from('establishments')
        .select()
        .eq('id', id)
        .maybeSingle();
    return response;
  }

  Future<List<Map<String, dynamic>>> members(String establishmentId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return [];

    if (await membershipRole(establishmentId) == null) return [];

    final response = await client
        .from('establishment_members')
        .select('*, profiles(id, full_name, phone, avatar_url, status)')
        .eq('establishment_id', establishmentId)
        .order('created_at');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> updateEstablishment(
    String id,
    Map<String, dynamic> fields,
  ) async {
    final role = await membershipRole(id);
    if (role != 'owner' && role != 'manager') {
      throw StateError('No tienes permisos para editar este establecimiento.');
    }

    await client
        .from('establishments')
        .update(fields)
        .eq('id', id)
        .select('id')
        .single();
  }
}
