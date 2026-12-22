double? _nombre(dynamic v) => v == null ? null : double.tryParse(v.toString());

DateTime? _date(dynamic v) => DateTime.tryParse(v?.toString() ?? '')?.toLocal();

/// Un produit dans la station du gérant
class ProduitGerant {
  final int id; // identifiant de la disponibilité
  final String nom;
  final String statut; // disponible, stock_faible, rupture
  final double? prix;
  final double? quantite;
  final double? seuil;

  ProduitGerant({
    required this.id,
    required this.nom,
    required this.statut,
    this.prix,
    this.quantite,
    this.seuil,
  });

  String get unite => nom.toLowerCase().contains('gaz') ? 'bouteilles' : 'L';

  bool get enAlerte =>
      quantite != null && seuil != null && quantite! <= seuil!;

  factory ProduitGerant.fromJson(Map<String, dynamic> j) => ProduitGerant(
        id: j['id'],
        nom: j['produit']['nom'],
        statut: j['statut'],
        prix: _nombre(j['prix']),
        quantite: _nombre(j['stock']?['quantite']),
        seuil: _nombre(j['stock']?['seuil_alerte']),
      );
}

class StationGerant {
  final int id;
  final String nom;
  final String adresse;
  final String? horaires;
  final List<ProduitGerant> produits;

  StationGerant({
    required this.id,
    required this.nom,
    required this.adresse,
    this.horaires,
    required this.produits,
  });

  factory StationGerant.fromJson(Map<String, dynamic> j) => StationGerant(
        id: j['id'],
        nom: j['nom'],
        adresse: j['adresse'],
        horaires: j['horaires'],
        produits: (j['disponibilites'] as List)
            .map((d) => ProduitGerant.fromJson(d))
            .toList(),
      );
}

class ChangementStatut {
  final String produit;
  final String ancien;
  final String nouveau;
  final DateTime? date;

  ChangementStatut(this.produit, this.ancien, this.nouveau, this.date);

  factory ChangementStatut.fromJson(Map<String, dynamic> j) =>
      ChangementStatut(
        j['disponibilite']['produit']['nom'],
        j['ancien_statut'],
        j['nouveau_statut'],
        _date(j['created_at']),
      );
}

class Livraison {
  final String produit;
  final double quantite;
  final DateTime? date;

  Livraison(this.produit, this.quantite, this.date);

  factory Livraison.fromJson(Map<String, dynamic> j) => Livraison(
        j['disponibilite']['produit']['nom'],
        _nombre(j['quantite']) ?? 0,
        _date(j['created_at']),
      );
}

class Historique {
  final List<ChangementStatut> changements;
  final List<Livraison> livraisons;

  Historique(this.changements, this.livraisons);
}
