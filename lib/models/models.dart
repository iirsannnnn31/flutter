class Kost {
  final String id;
  String name;
  String city;
  String area;
  int price;
  String type; // Putra, Putri, Campur
  String description;
  List<String> facilities;
  String imageUrl;
  String ownerUsername;
  bool isAvailable;

  Kost({
    required this.id,
    required this.name,
    required this.city,
    required this.area,
    required this.price,
    required this.type,
    required this.description,
    required this.facilities,
    required this.imageUrl,
    required this.ownerUsername,
    this.isAvailable = true,
  });
}

class AppUser {
  final String username;
  final String password;
  final String role; // admin, owner
  final String displayName;

  const AppUser({
    required this.username,
    required this.password,
    required this.role,
    required this.displayName,
  });
}
