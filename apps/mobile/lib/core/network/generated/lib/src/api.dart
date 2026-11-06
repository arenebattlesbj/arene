//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'package:dio/dio.dart';
import 'package:arene_api_client/src/auth/api_key_auth.dart';
import 'package:arene_api_client/src/auth/basic_auth.dart';
import 'package:arene_api_client/src/auth/bearer_auth.dart';
import 'package:arene_api_client/src/auth/oauth.dart';
import 'package:arene_api_client/src/api/administration_api.dart';
import 'package:arene_api_client/src/api/administration_des_duels_api.dart';
import 'package:arene_api_client/src/api/authentification_api.dart';
import 'package:arene_api_client/src/api/batailles_api.dart';
import 'package:arene_api_client/src/api/campagnes_sponsorises_api.dart';
import 'package:arene_api_client/src/api/compte_api.dart';
import 'package:arene_api_client/src/api/dfis_entre_crateurs_api.dart';
import 'package:arene_api_client/src/api/dfis_et_qutes_api.dart';
import 'package:arene_api_client/src/api/duels_quotidiens_api.dart';
import 'package:arene_api_client/src/api/fil_pour_toi_api.dart';
import 'package:arene_api_client/src/api/gloire_et_flair_api.dart';
import 'package:arene_api_client/src/api/mdias_api.dart';
import 'package:arene_api_client/src/api/modration_api.dart';
import 'package:arene_api_client/src/api/modration_des_publications_api.dart';
import 'package:arene_api_client/src/api/notifications_api.dart';
import 'package:arene_api_client/src/api/portefeuille_api.dart';
import 'package:arene_api_client/src/api/profils_api.dart';
import 'package:arene_api_client/src/api/publications_api.dart';
import 'package:arene_api_client/src/api/recherche_api.dart';
import 'package:arene_api_client/src/api/rgie_crateurs_api.dart';
import 'package:arene_api_client/src/api/rgie_de_la_gloire_api.dart';
import 'package:arene_api_client/src/api/rgie_des_dfis_api.dart';
import 'package:arene_api_client/src/api/rgie_des_saisons_api.dart';
import 'package:arene_api_client/src/api/rgie_dfis_crateurs_api.dart';
import 'package:arene_api_client/src/api/rgie_duels_api.dart';
import 'package:arene_api_client/src/api/rgie_mdias_des_crateurs_api.dart';
import 'package:arene_api_client/src/api/saisons_api.dart';
import 'package:arene_api_client/src/api/scurit_du_compte_api.dart';
import 'package:arene_api_client/src/api/stories_api.dart';
import 'package:arene_api_client/src/api/verdicts_api.dart';

class AreneApiClient {
  static const String basePath = r'http://localhost';

  final Dio dio;
  AreneApiClient({
    Dio? dio,
    String? basePathOverride,
    List<Interceptor>? interceptors,
  })  : 
        this.dio = dio ??
            Dio(BaseOptions(
              baseUrl: basePathOverride ?? basePath,
              connectTimeout: const Duration(milliseconds: 5000),
              receiveTimeout: const Duration(milliseconds: 3000),
            )) {
    if (interceptors == null) {
      this.dio.interceptors.addAll([
        OAuthInterceptor(),
        BasicAuthInterceptor(),
        BearerAuthInterceptor(),
        ApiKeyAuthInterceptor(),
      ]);
    } else {
      this.dio.interceptors.addAll(interceptors);
    }
  }

  void setOAuthToken(String name, String token) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the OAuth token associated with the given [name].
  ///
  /// If no [OAuthInterceptor] is registered or no token exists for the given
  /// [name], this method has no effect.
  void removeOAuthToken(String name) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor) as OAuthInterceptor).tokens.remove(name);
    }
  }

  void setBearerAuth(String name, String token) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens[name] = token;
    }
  }

  /// Removes the bearer authentication token associated with the given [name].
  ///
  /// If no [BearerAuthInterceptor] is registered or no token exists for the
  /// given [name], this method has no effect.
  void removeBearerAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor) as BearerAuthInterceptor).tokens.remove(name);
    }
  }

  void setBasicAuth(String name, String username, String password) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo[name] = BasicAuthInfo(username, password);
    }
  }

  /// Removes the basic authentication credentials associated with the given [name].
  ///
  /// If no [BasicAuthInterceptor] is registered or no credentials exist for the
  /// given [name], this method has no effect.
  void removeBasicAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor) as BasicAuthInterceptor).authInfo.remove(name);
    }
  }

  void setApiKey(String name, String apiKey) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys[name] = apiKey;
    }
  }

  /// Removes the API key associated with the given [name].
  ///
  /// If no [ApiKeyAuthInterceptor] is registered or no API key exists for the
  /// given [name], this method has no effect.
  void removeApiKey(String name) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((element) => element is ApiKeyAuthInterceptor) as ApiKeyAuthInterceptor).apiKeys.remove(name);
    }
  }

  /// Get AdministrationApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdministrationApi getAdministrationApi() {
    return AdministrationApi(dio);
  }

  /// Get AdministrationDesDuelsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdministrationDesDuelsApi getAdministrationDesDuelsApi() {
    return AdministrationDesDuelsApi(dio);
  }

  /// Get AuthentificationApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AuthentificationApi getAuthentificationApi() {
    return AuthentificationApi(dio);
  }

  /// Get BataillesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  BataillesApi getBataillesApi() {
    return BataillesApi(dio);
  }

  /// Get CampagnesSponsorisesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CampagnesSponsorisesApi getCampagnesSponsorisesApi() {
    return CampagnesSponsorisesApi(dio);
  }

  /// Get CompteApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CompteApi getCompteApi() {
    return CompteApi(dio);
  }

  /// Get DfisEntreCrateursApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  DfisEntreCrateursApi getDfisEntreCrateursApi() {
    return DfisEntreCrateursApi(dio);
  }

  /// Get DfisEtQutesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  DfisEtQutesApi getDfisEtQutesApi() {
    return DfisEtQutesApi(dio);
  }

  /// Get DuelsQuotidiensApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  DuelsQuotidiensApi getDuelsQuotidiensApi() {
    return DuelsQuotidiensApi(dio);
  }

  /// Get FilPourToiApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  FilPourToiApi getFilPourToiApi() {
    return FilPourToiApi(dio);
  }

  /// Get GloireEtFlairApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  GloireEtFlairApi getGloireEtFlairApi() {
    return GloireEtFlairApi(dio);
  }

  /// Get MdiasApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  MdiasApi getMdiasApi() {
    return MdiasApi(dio);
  }

  /// Get ModrationApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ModrationApi getModrationApi() {
    return ModrationApi(dio);
  }

  /// Get ModrationDesPublicationsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ModrationDesPublicationsApi getModrationDesPublicationsApi() {
    return ModrationDesPublicationsApi(dio);
  }

  /// Get NotificationsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  NotificationsApi getNotificationsApi() {
    return NotificationsApi(dio);
  }

  /// Get PortefeuilleApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  PortefeuilleApi getPortefeuilleApi() {
    return PortefeuilleApi(dio);
  }

  /// Get ProfilsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ProfilsApi getProfilsApi() {
    return ProfilsApi(dio);
  }

  /// Get PublicationsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  PublicationsApi getPublicationsApi() {
    return PublicationsApi(dio);
  }

  /// Get RechercheApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RechercheApi getRechercheApi() {
    return RechercheApi(dio);
  }

  /// Get RgieCrateursApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RgieCrateursApi getRgieCrateursApi() {
    return RgieCrateursApi(dio);
  }

  /// Get RgieDeLaGloireApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RgieDeLaGloireApi getRgieDeLaGloireApi() {
    return RgieDeLaGloireApi(dio);
  }

  /// Get RgieDesDfisApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RgieDesDfisApi getRgieDesDfisApi() {
    return RgieDesDfisApi(dio);
  }

  /// Get RgieDesSaisonsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RgieDesSaisonsApi getRgieDesSaisonsApi() {
    return RgieDesSaisonsApi(dio);
  }

  /// Get RgieDfisCrateursApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RgieDfisCrateursApi getRgieDfisCrateursApi() {
    return RgieDfisCrateursApi(dio);
  }

  /// Get RgieDuelsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RgieDuelsApi getRgieDuelsApi() {
    return RgieDuelsApi(dio);
  }

  /// Get RgieMdiasDesCrateursApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  RgieMdiasDesCrateursApi getRgieMdiasDesCrateursApi() {
    return RgieMdiasDesCrateursApi(dio);
  }

  /// Get SaisonsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  SaisonsApi getSaisonsApi() {
    return SaisonsApi(dio);
  }

  /// Get ScuritDuCompteApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ScuritDuCompteApi getScuritDuCompteApi() {
    return ScuritDuCompteApi(dio);
  }

  /// Get StoriesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  StoriesApi getStoriesApi() {
    return StoriesApi(dio);
  }

  /// Get VerdictsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VerdictsApi getVerdictsApi() {
    return VerdictsApi(dio);
  }
}
