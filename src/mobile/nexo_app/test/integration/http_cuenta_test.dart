import 'package:nexo_app/core/network/api_exception.dart';
import 'package:nexo_app/core/network/api_client.dart';
import 'package:nexo_app/data/models.dart';
import 'package:nexo_app/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo_app/data/http_nexo_api.dart';

import '../support/fixtures.dart';
import '../support/mock_adapter.dart';

/// Spec 041 · grupo `cuenta`: rutas, métodos y cuerpos contra el contrato.
void main() {
  test('geocodificación y restauración usan rutas reales y conservan zona y coordenadas', () async {
    final adapter = MockAdapter();
    adapter.on('GET', '/v1/discovery/places/search', {
      'items': [
        {'lat': 20.0489, 'lng': -99.3729, 'label': 'Tula de Allende', 'zoneLabel': 'Tula de Allende, Hidalgo'},
      ],
    });
    adapter.on('GET', '/v1/discovery/places/reverse', {
      'place': {'lat': 20.0489, 'lng': -99.3729, 'label': 'Tula de Allende', 'zoneLabel': 'Tula de Allende, Hidalgo'},
    });
    adapter.on('GET', '/v1/discovery/me/location', {
      'searchLocation': {'lat': 20.0489, 'lng': -99.3729},
      'zoneLabel': 'Tula de Allende, Hidalgo',
      'radiusKm': 5,
    });
    final api = HttpNexoApi(testDio(adapter));
    expect(
      (await api.searchPlaces('Tula & Hidalgo', at: const GeoPoint(20.05, -99.34))).single.zoneLabel,
      'Tula de Allende, Hidalgo',
    );
    expect(adapter.last('GET', '/v1/discovery/places/search').query['q'], 'Tula & Hidalgo');
    expect((await api.reversePlace(const GeoPoint(20.0489, -99.3729)))!.point.lng, -99.3729);
    final saved = await api.getLocation();
    expect(saved!.radiusKm, 5);
    expect(saved.zoneLabel, 'Tula de Allende, Hidalgo');
    expect(saved.point.lat, 20.0489);
    expect(adapter.last('GET', '/v1/discovery/me/location').options.extra[kAuth], isTrue);
    expect(adapter.last('GET', '/v1/discovery/places/search').options.extra[kAuth], isFalse);
    expect(adapter.last('GET', '/v1/discovery/places/reverse').options.extra[kAuth], isFalse);
  });
  test('sin ubicación guardada devuelve null sin inventar Centro', () async {
    final adapter = MockAdapter()..on('GET', '/v1/discovery/me/location', null);
    expect(await HttpNexoApi(testDio(adapter)).getLocation(), isNull);
  });

  test('registro envia las coordenadas y radio seleccionados, sin sustituirlos por Centro', () async {
    final adapter = MockAdapter()
      ..on('POST', '/v1/identity/accounts', {'name': 'Ana', 'nextStep': 'home'}, status: 201);
    final repository = AuthRepository(testDio(adapter));
    await repository.createAccount(
      location: const GeoPoint(19.43, -99.13),
      radiusKm: 2,
      ticket: 'ticket',
      name: 'Ana',
      password: testPasswordForFixture(),
      intent: 'client',
      idempotencyKey: 'alta-1',
    );
    final body = adapter.last('POST', '/v1/identity/accounts').body;
    expect(body['searchLocation'], {'lat': 19.43, 'lng': -99.13});
    expect(body['searchRadiusKm'], 2);
  });
  late MockAdapter a;
  late HttpNexoApi api;
  setUp(() {
    a = MockAdapter();
    api = HttpNexoApi(testDio(a));
  });

  test('GET /v1/identity/me', () async {
    a.on('GET', '/v1/identity/me', {
      'name': 'Ana',
      'email': 'ana@x.mx',
      'emailVerifiedAt': '2026-11-09T12:00:00Z',
      'currentMode': 'client',
      'hasProvider': false,
      'status': 'active',
    });
    final s = await api.accountScreen();
    expect(s.name, 'Ana');
    expect(s.emailVerified, isTrue);
    expect(s.mode, 'client');
  });

  test('PATCH /v1/identity/me solo manda lo que cambia', () async {
    a.on('PATCH', '/v1/identity/me', {'name': 'Ana L.'});
    await api.updateMe(name: 'Ana L.');
    expect(a.last('PATCH', '/v1/identity/me').body, {'name': 'Ana L.'});
  });

  test('POST /v1/identity/me/mode devuelve tokens nuevos', () async {
    a.on('POST', '/v1/identity/me/mode', {
      'currentMode': 'provider',
      'hasProvider': true,
      'accessToken': fakeJwt({'sub': 'acc_1', 'mode': 'provider', 'has_provider': true}),
      'refreshToken': 'r2',
      'expiresInSeconds': 600,
    });
    final t = await api.switchMode('provider');
    expect(t, isNotNull);
    expect(t!.refreshToken, 'r2');
    expect(a.last('POST', '/v1/identity/me/mode').body, {'mode': 'provider'});
  });

  test('celular declarado: guarda sin solicitar SMS', () async {
    a.on('POST', '/v1/identity/me/phone', {'phone': '+527715550123', 'phoneVerificationStatus': 'declared'});
    expect(await api.addPhone('+527715550123'), '+527715550123');
    expect(a.calls.length, 1);
  });

  test('cambio de modo renueva mediante OAuth cuando lo exige el backend', () async {
    api = HttpNexoApi(testDio(a), refreshToken: () async => 'refresh-actual');
    a.on('POST', '/v1/identity/me/mode', {'currentMode': 'provider', 'tokenRefreshRequired': true});
    a.on('POST', '/connect/token', {'access_token': 'nuevo', 'refresh_token': 'rotado', 'expires_in': 600});
    final tokens = await api.switchMode('provider');
    expect(tokens!.refreshToken, 'rotado');
    expect(a.calls.last.body['refresh_token'], 'refresh-actual');
  });

  test('eliminación inmediata: la respuesta distingue «ya se borró» de «lo está terminando el servidor»', () async {
    a.on('POST', '/v1/identity/me/deletion', {'status': 'deleted', 'daysRemaining': 0, 'canCancel': false});
    expect((await api.requestDeletion(password: testPasswordForFixture(), reason: 'prueba')).completed, isTrue);

    a.on('POST', '/v1/identity/me/deletion', {
      'status': 'pendingDeletion',
      'daysRemaining': 0,
      'canCancel': false,
    }, status: 202);
    expect((await api.requestDeletion(password: testPasswordForFixture())).completed, isFalse);
  });

  test('eliminación de una baja anterior: DELETE /v1/identity/me/deletion cancela', () async {
    a.on('DELETE', '/v1/identity/me/deletion', null, status: 204);
    await api.cancelDeletion();
    expect(a.calls.map((c) => '${c.method} ${c.path}'), contains('DELETE /v1/identity/me/deletion'));
  });

  group('acceso: rutas y cuerpos contra el contrato', () {
    late MockAdapter adapter;
    late AuthRepository auth;
    setUp(() {
      adapter = MockAdapter();
      auth = AuthRepository(testDio(adapter));
    });

    test('iniciar sesión pide token por contraseña con el correo normalizado', () async {
      adapter.on('POST', '/connect/token', {'access_token': 'acceso', 'refresh_token': 'refresco', 'expires_in': 600});
      final tokens = await auth.login('  Ana.Lopez@Example.COM ', testPasswordForFixture());
      expect(tokens.accessToken, 'acceso');
      expect(tokens.refreshToken, 'refresco');
      final body = adapter.last('POST', '/connect/token').body as Map;
      expect(body['grant_type'], 'password');
      expect(body['username'], 'ana.lopez@example.com');
    });

    test('una contraseña incorrecta conserva el código estable del error', () async {
      adapter.on('POST', '/connect/token', {'error': 'invalid_grant'}, status: 400);
      await expectLater(
        auth.login('ana@example.com', testPasswordForFixture()),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_grant')),
      );
    });

    test('registro y recuperación: pedir código, confirmarlo y cambiar la contraseña', () async {
      adapter.on('POST', '/v1/identity/email/verification', {'expiresInSeconds': 900, 'resendAfterSeconds': 60});
      adapter.on('POST', '/v1/identity/password/forgot', {'expiresInSeconds': 900}, status: 202);
      adapter.on('POST', '/v1/identity/email/verification/confirm', {
        'verificationTicket': 'ticket-1',
        'accountExists': true,
      });
      adapter.on('POST', '/v1/identity/password/reset', null, status: 204);

      expect((await auth.sendSignupCode(' Ana@Example.com')).resendAfterSeconds, 60);
      expect((adapter.last('POST', '/v1/identity/email/verification').body as Map)['purpose'], 'signup');
      expect((await auth.requestPasswordReset('ana@example.com')).expiresInSeconds, 900);
      final confirmed = await auth.confirmCode('ana@example.com', '123456');
      expect(confirmed.ticket, 'ticket-1');
      expect(confirmed.accountExists, isTrue);
      final next = testPasswordForFixture();
      await auth.resetPassword(ticket: confirmed.ticket, password: next, confirm: next);
      final reset = adapter.last('POST', '/v1/identity/password/reset').body as Map;
      expect(reset['verificationTicket'], 'ticket-1');
      expect(reset['password'], reset['passwordConfirm']);
    });
  });
}
