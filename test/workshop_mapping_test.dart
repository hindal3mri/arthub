import 'package:arthub/core/models/workshop.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Workshop.fromJson maps a workshop row correctly', () {
    final workshop = Workshop.fromJson({
      'id': 'w-1',
      'title': 'ورشة الرسم',
      'category': 'رسم',
      'location': 'المدينة المنورة',
      'time': 'الأحد • 18:00',
      'price': '180 ر.س.',
      'seats_left': 8,
      'description': 'وصف تجريبي',
      'image_label': 'رسم',
      'tags': ['رسم', 'للمبتدئين'],
      'distance': 2.5,
      'rating': 4.9,
    });

    expect(workshop.id, 'w-1');
    expect(workshop.title, 'ورشة الرسم');
    expect(workshop.location, 'المدينة المنورة');
    expect(workshop.distanceKm, 2.5);
    expect(workshop.seatsLeft, 8);
    expect(workshop.tags, ['رسم', 'للمبتدئين']);
  });
}
