import 'package:flutter_test/flutter_test.dart';
import 'package:kopinusa/models/coffee.dart';

void main() {
  test('Coffee.fromJson membaca data JSON dengan benar', () {
    final c = Coffee.fromJson({
      'id': 1,
      'name': 'Gayo Aceh',
      'origin': 'Aceh Tengah, Aceh',
      'category': 'Arabika',
      'roast': 'Medium',
      'altitude': '1.200-1.600 mdpl',
      'price': 135000,
      'rating': 4,
      'year': 2024,
      'color': 4284558381,
      'flavor': ['Cokelat', 'Rempah'],
      'description': 'Uji coba',
      'tips': 'Uji coba',
    });
    expect(c.name, 'Gayo Aceh');
    expect(c.rating, 4.0);
    expect(c.flavor.length, 2);
  });
}
