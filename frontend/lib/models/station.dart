double? _toDouble(dynamic v) => v == null ? null : double.tryParse(v.toString());

class Produit {
  final int id;
  final String nom;

  Produit({required this.id, required this.nom});

  factory Produit.fromJson(Map<String, dynamic> j) =>
      Produit(id: j['id'], nom: j['nom']);
}

class Disponibilite {
  final int id;
  final Produit produit;
  final String statut; // disponible, stock_faible, rupture
  final double? prix;
  final DateTime? misAJour;

  Disponibilite({
    required this.id,
    required this.produit,
    required this.statut,
    this.prix,
    this.misAJour,
  });

  factory Disponibilite.fromJson(Map<String, dynamic> j) => Disponibilite(
        id: j['id'],
        produit: Produit.fromJson(j['produit']),
        statut: j['statut'],
        prix: _toDouble(j['prix']),
        misAJour: DateTime.tryParse(j['updated_at'] ?? '')?.toLocal(),
      );
}

class Station {
  final int id;
  final String nom;
  final String adresse;
  final double? latitude;
  final double? longitude;
  final String? horaires;
  final List<Disponibilite> disponibilites;
  final double? noteMoyenne;
  final int nbAvis;
  bool estFavori;

  Station({
    required this.id,
    required this.nom,
    required this.adresse,
    this.latitude,
    this.longitude,
    this.horaires,
    required this.disponibilites,
    this.noteMoyenne,
    this.nbAvis = 0,
    this.estFavori = false,
  });

  factory Station.fromJson(Map<String, dynamic> j) => Station(
        id: j['id'],
        nom: j['nom'],
        adresse: j['adresse'],
        latitude: _toDouble(j['latitude']),
        longitude: _toDouble(j['longitude']),
        horaires: j['horaires'],
        disponibilites: (j['disponibilites'] as List? ?? [])
            .map((d) => Disponibilite.fromJson(d))
            .toList(),
        noteMoyenne: _toDouble(j['avis_avg_note']),
        nbAvis: j['avis_count'] ?? 0,
        estFavori: j['est_favori'] == true || j['est_favori'] == 1,
      );
}