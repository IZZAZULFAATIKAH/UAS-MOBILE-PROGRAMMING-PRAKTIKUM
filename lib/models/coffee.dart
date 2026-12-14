/// Model data kopi. Parser dibuat toleran agar aman dipakai untuk
/// respons JSON dari API (angka bisa int/double, field opsional).
class Coffee {
  final int id;
  final String name, origin, category, roast, altitude, description, tips;
  final String? image;
  final int price, year, colorValue;
  final double rating;
  final List<String> flavor;

  const Coffee({
    required this.id,
    required this.name,
    required this.origin,
    required this.category,
    required this.roast,
    required this.altitude,
    required this.description,
    required this.tips,
    this.image,
    required this.price,
    required this.year,
    required this.colorValue,
    required this.rating,
    required this.flavor,
  });

  factory Coffee.fromJson(Map<String, dynamic> j) => Coffee(
    id: (j['id'] as num).toInt(),
    name: j['name'] as String,
    origin: (j['origin'] ?? '-') as String,
    category: (j['category'] ?? '-') as String,
    roast: (j['roast'] ?? '-') as String,
    altitude: (j['altitude'] ?? '-') as String,
    description: (j['description'] ?? '') as String,
    tips: (j['tips'] ?? '') as String,
    image: j['image'] as String?,
    price: ((j['price'] ?? 0) as num).toInt(),
    year: ((j['year'] ?? 0) as num).toInt(),
    colorValue: ((j['color'] ?? 0xFF4E342E) as num).toInt(),
    rating: ((j['rating'] ?? 0) as num).toDouble(),
    flavor: List<String>.from(j['flavor'] ?? const []),
  );
}