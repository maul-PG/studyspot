import 'package:flutter_test/flutter_test.dart';
import 'package:studyspot/services/database_service.dart';

void main() {
  test('Supabase DatabaseService connection test', () async {
    final spots = await DatabaseService.getSpots();
    expect(spots, isNotNull);
    expect(spots!.isNotEmpty, isTrue);
  });
}
