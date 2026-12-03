import 'package:flutter_test/flutter_test.dart';

import 'package:arthub/core/models/user_profile.dart';

void main() {
  test('user profile stores phone birthdate and gender', () {
    const profile = UserProfile(
      id: '1',
      name: 'Hind',
      email: 'hind@gmail.com',
      phoneNumber: '0501234567',
      birthDate: '1998-06-15',
      gender: 'أنثى',
      interests: ['الرسم', 'النسيج'],
    );

    expect(profile.phoneNumber, '0501234567');
    expect(profile.birthDate, '1998-06-15');
    expect(profile.gender, 'أنثى');
    expect(profile.interests, ['الرسم', 'النسيج']);
  });
}
