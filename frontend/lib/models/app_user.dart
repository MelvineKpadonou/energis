class AppUser {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String role; 
  final bool valide;

  AppUser({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    required this.valide,
  });

  String get nomComplet => '$prenom $nom';

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'],
        nom: j['nom'],
        prenom: j['prenom'],
        email: j['email'],
        role: j['role'],
        valide: j['valide'] == true || j['valide'] == 1,
      );
}