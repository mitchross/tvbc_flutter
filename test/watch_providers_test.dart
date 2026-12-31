import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

void main() {
  test('WatchProviders parses US categories only', () {
    final p = WatchProviders.fromJson({
      'id': 1396,
      'results': {
        'US': {
          'link': 'https://www.justwatch.com/us/tv-show/breaking-bad',
          'flatrate': [
            {'provider_id': 8, 'provider_name': 'Netflix'}
          ],
          'buy': [
            {'provider_id': 10, 'provider_name': 'Amazon Video'}
          ],
        },
        'GB': {
          'flatrate': [
            {'provider_id': 8, 'provider_name': 'Netflix UK'}
          ]
        }
      }
    });
    expect(p.flatrate.single.providerName, 'Netflix');
    expect(p.buy.single.providerName, 'Amazon Video');
    expect(p.isEmpty, isFalse);
  });

  test('WatchProviders empty when no US data', () {
    final p = WatchProviders.fromJson({'results': {'GB': {}}});
    expect(p.isEmpty, isTrue);
  });
}
