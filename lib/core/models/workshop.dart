class Workshop {
  const Workshop({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.time,
    required this.price,
    required this.seatsLeft,
    required this.description,
    required this.imageLabel,
    required this.tags,
    this.rating = 4.8,
    this.distanceKm = 1.0,
  });

  final String id;
  final String title;
  final String category;
  final String location;
  final String time;
  final String price;
  final int seatsLeft;
  final String description;
  final String imageLabel;
  final List<String> tags;
  final double rating;
  final double distanceKm;

  factory Workshop.fromJson(Map<String, dynamic> json) {
    final dynamic rawTags = json['tags'];
    final dynamic rawDistance = json['distance'];
    final dynamic rawSeats = json['seats_left'] ?? json['seatsLeft'];
    final dynamic rawRating = json['rating'];
    final city = (json['city'] ?? '').toString().trim();
    final venue = (json['venue'] ?? '').toString().trim();
    final locationFromParts = [venue, city].where((part) => part.isNotEmpty).join('، ');
    final category = (json['category'] ?? '').toString();

    return Workshop(
      id: (json['id'] ?? '').toString(),
      title: (json['name'] ?? json['title'] ?? '').toString(),
      category: category,
      location: locationFromParts.isNotEmpty
          ? locationFromParts
          : (json['location'] ?? '').toString(),
      time: (json['duration'] ?? json['time'] ?? '').toString(),
      price: _formatPrice(json['price']),
      seatsLeft: rawSeats is num ? rawSeats.toInt() : 0,
      description: (json['description'] ?? '').toString(),
      imageLabel: (json['image_label'] ?? json['imageLabel'] ?? category).toString(),
      tags: rawTags is List
          ? rawTags.map((tag) => tag.toString()).toList()
          : (category.isEmpty ? const <String>[] : <String>[category]),
      rating: rawRating is num ? rawRating.toDouble() : 4.8,
      distanceKm: rawDistance is num ? rawDistance.toDouble() : 0.0,
    );
  }

  static String _formatPrice(dynamic rawPrice) {
    if (rawPrice == null) {
      return '';
    }
    if (rawPrice is num) {
      final value = rawPrice % 1 == 0 ? rawPrice.toInt().toString() : rawPrice.toString();
      return '$value ر.س.';
    }
    return rawPrice.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'location': location,
      'time': time,
      'price': price,
      'seats_left': seatsLeft,
      'description': description,
      'image_label': imageLabel,
      'tags': tags,
      'rating': rating,
      'distance': distanceKm,
    };
  }
}
