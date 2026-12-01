import 'package:nexo_app/features/common/actions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexo_app/app/router.dart';

/// Spec 043/046 · H: un aviso o enlace no puede llevar fuera de la app ni a
/// rutas no previstas.
void main() {
  test('shared profiles and publications use only real application routes', () {
    expect(shareableAppLink('/p/profile-id'), 'https://nexolocalapp.com.mx/provider/profile-id');
    final work = shareableAppLink('/provider/profile-id/work/work-id');
    expect(work, 'https://nexolocalapp.com.mx/provider/profile-id/work/work-id');
    // Lo privado nunca se comparte como enlace web.
    expect(shareableAppLink('/orders/ord_1'), isNull);
    expect(shareableAppLink('/chat/c_1'), isNull);
    expect(Routes.fromDeepLink(work), '/provider/profile-id/work/work-id');
    expect(shareableAppLink('/w/work-id'), isNull);
    expect(shareableAppLink('https://nexolocal.mx/p/id'), isNull);
    expect(Routes.fromDeepLink('nexolocal://provider/id/unexpected/path'), isNull);
  });
  test('acepta el esquema propio hacia secciones conocidas', () {
    expect(Routes.fromDeepLink('nexolocal://orders/ord_1'), '/orders/ord_1');
    expect(Routes.fromDeepLink('nexolocal://requests/ra1/interested'), '/requests/ra1/interested');
    expect(Routes.fromDeepLink('/chat/cnv_9'), '/chat/cnv_9');
  });

  test('del dominio propio solo entran perfiles y publicaciones', () {
    const base = 'https://nexolocalapp.com.mx';
    expect(Routes.fromDeepLink('$base/provider/p1'), '/provider/p1');
    expect(Routes.fromDeepLink('$base/provider/p1/work/w1/'), '/provider/p1/work/w1');
    expect(Routes.fromDeepLink('https://www.nexolocalapp.com.mx/profile/abc-1'), '/profile/abc-1');
    // Las redes sociales añaden parámetros: no estorban ni se usan.
    expect(Routes.fromDeepLink('$base/provider/p1?fbclid=${'x' * 300}#a'), '/provider/p1');
    for (final bad in [
      '$base/orders/1',
      '$base/chat/c_1',
      '$base/saved',
      '$base/',
      base,
      '$base/provider/../orders/1',
      '$base/provider/p1%2F..',
      '$base/provider/p1/unexpected',
      'https://nexolocalapp.com.mx.evil.example/provider/p1',
      'https://evil.example@nexolocalapp.com.mx/provider/p1',
      'https://nexolocalapp.com.mx:8443/provider/p1',
      'http://nexolocalapp.com.mx/provider/p1',
    ]) {
      expect(Routes.fromDeepLink(bad), isNull, reason: bad);
    }
  });

  test('rechaza otros esquemas, hosts y rutas', () {
    for (final bad in [
      'https://evil.example/orders/1',
      'http://nexolocal.mx/orders/1',
      'javascript:alert(1)',
      '//evil.example/orders/1',
      'nexolocal://admin/users',
      'nexolocal://orders/../account',
      'nexolocal://orders/1%2F..',
      'nexolocal://orders/<script>',
      'nexolocal://orders//1',
      '',
      null,
      'nexolocal://orders/${'a' * 300}',
    ]) {
      expect(Routes.fromDeepLink(bad), isNull, reason: '$bad');
    }
  });
}
