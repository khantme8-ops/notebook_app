import 'package:flutter_test/flutter_test.dart';
import 'package:notebook_app/core/constants/developer_info.dart';

void main() {
  group('DeveloperInfo', () {
    test('exposes the developer contact details', () {
      expect(DeveloperInfo.name, 'Hein Min Khant');
      expect(DeveloperInfo.telegramHandle, 'minkhant2031');
      expect(DeveloperInfo.email, 'heinminkhant001y@gmail.com');
    });

    test('builds valid contact URLs', () {
      expect(DeveloperInfo.telegramUrl, 'https://t.me/minkhant2031');
      expect(DeveloperInfo.emailUrl, startsWith('mailto:'));
      expect(DeveloperInfo.emailUrl, contains(DeveloperInfo.email));
    });
  });
}
