import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../core/config/env.dart';

// getToken / onTokenRefresh / deleteToken sont dépréciés au profit de
// register() / onRegistered (identifiant d'installation), mais l'Edge Function
// notify envoie via l'API HTTP v1 avec un jeton d'appareil : on garde ces
// appels tant qu'ils sont pris en charge.
// ignore_for_file: deprecated_member_use

/// Événement porté par une notification (données envoyées par l'Edge Function notify).
enum PushKind { listSent, shoppingStarted, substitutionRequested, shoppingDone }

class PushNotice {
  const PushNotice({required this.kind, required this.listId, this.substitutionId, this.title, this.body});
  final PushKind kind;
  final String listId;
  final String? substitutionId;
  final String? title;
  final String? body;

  static PushNotice? fromData(Map<String, dynamic> data, {String? title, String? body}) {
    final kind = switch (data['kind']) {
      'list_sent' => PushKind.listSent,
      'shopping_started' => PushKind.shoppingStarted,
      'substitution_requested' => PushKind.substitutionRequested,
      'shopping_done' => PushKind.shoppingDone,
      _ => null,
    };
    final listId = data['list_id'];
    if (kind == null || listId is! String) return null;
    final sub = data['substitution_id'];
    return PushNotice(kind: kind, listId: listId, substitutionId: sub is String ? sub : null, title: title, body: body);
  }
}

enum PushPermission { granted, denied }

/// Notifications push (F10), derrière une interface pour les tests.
abstract interface class PushService {
  /// Faux quand Firebase n'est pas configuré dans ce build.
  bool get available;
  Future<PushPermission> requestPermission();
  Future<String?> token();
  Stream<String> get tokenRefresh;

  /// Reçue pendant que l'application est ouverte.
  Stream<PushNotice> get foreground;

  /// Touchée dans la barre de notifications, application en arrière-plan.
  Stream<PushNotice> get opened;

  /// Touchée alors que l'application était fermée.
  Future<PushNotice?> initial();
  Future<void> deleteToken();
}

class FirebasePushService implements PushService {
  FirebasePushService._();
  static FirebasePushService? _instance;

  /// Initialise Firebase avec les valeurs publiques de [Env] ; null si absentes ou en échec.
  static Future<FirebasePushService?> init() async {
    if (!Env.isFirebaseConfigured || kIsWeb) return null;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    try {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: ios ? Env.firebaseIosApiKey : Env.firebaseAndroidApiKey,
          appId: ios ? Env.firebaseIosAppId : Env.firebaseAndroidAppId,
          messagingSenderId: Env.firebaseSenderId,
          projectId: Env.firebaseProjectId,
          iosBundleId: 'tn.alqadhiya.app',
        ),
      );
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions();
      return _instance ??= FirebasePushService._();
    } catch (e) {
      debugPrint('Firebase indisponible : $e');
      return null;
    }
  }

  FirebaseMessaging get _fm => FirebaseMessaging.instance;

  static PushNotice? _notice(RemoteMessage m) =>
      PushNotice.fromData(m.data, title: m.notification?.title, body: m.notification?.body);

  @override
  bool get available => true;

  @override
  Future<PushPermission> requestPermission() async {
    final s = await _fm.requestPermission();
    return switch (s.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermission.granted,
      _ => PushPermission.denied,
    };
  }

  @override
  Future<String?> token() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Sur iOS, le jeton APNs arrive un peu après l'autorisation.
      for (var i = 0; i < 5 && await _fm.getAPNSToken() == null; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    try {
      return await _fm.getToken();
    } catch (e) {
      debugPrint('Jeton FCM indisponible : $e');
      return null;
    }
  }

  @override
  Stream<String> get tokenRefresh => _fm.onTokenRefresh;

  @override
  Stream<PushNotice> get foreground => FirebaseMessaging.onMessage.map(_notice).where((n) => n != null).cast();

  @override
  Stream<PushNotice> get opened =>
      FirebaseMessaging.onMessageOpenedApp.map(_notice).where((n) => n != null).cast();

  @override
  Future<PushNotice?> initial() async {
    final m = await _fm.getInitialMessage();
    return m == null ? null : _notice(m);
  }

  @override
  Future<void> deleteToken() => _fm.deleteToken();
}

/// Build sans Firebase : pas de notifications, tout le reste marche.
class UnavailablePushService implements PushService {
  const UnavailablePushService();
  @override
  bool get available => false;
  @override
  Future<PushPermission> requestPermission() async => PushPermission.denied;
  @override
  Future<String?> token() async => null;
  @override
  Stream<String> get tokenRefresh => const Stream.empty();
  @override
  Stream<PushNotice> get foreground => const Stream.empty();
  @override
  Stream<PushNotice> get opened => const Stream.empty();
  @override
  Future<PushNotice?> initial() async => null;
  @override
  Future<void> deleteToken() async {}
}
