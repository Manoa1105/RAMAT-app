import 'package:shared_preferences/shared_preferences.dart';

class ProfileStorage {
  static const _keyNomClient = 'profil_nom_client';
  static const _keyEntreprise = 'profil_entreprise';
  static const _keyTelephone = 'profil_telephone';
  static const _keyEmail = 'profil_email';

  Future<void> saveProfile({
    required String nomClient,
    required String entreprise,
    required String telephone,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNomClient, nomClient);
    await prefs.setString(_keyEntreprise, entreprise);
    await prefs.setString(_keyTelephone, telephone);
    await prefs.setString(_keyEmail, email);
  }

  Future<Map<String, String>> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nomClient': prefs.getString(_keyNomClient) ?? 'Nom du client',
      'entreprise': prefs.getString(_keyEntreprise) ?? 'Mon entreprise',
      'telephone': prefs.getString(_keyTelephone) ?? '+261',
      'email': prefs.getString(_keyEmail) ?? '',
    };
  }
}
