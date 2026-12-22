class Commande {
  final int id;
  final String stationNom;
  final String typeBouteille;
  final int quantite;
  final double montantTotal;
  final String statut; // en_attente, acceptee, prete, livree, annulee
  final DateTime? date;
  final bool paye;
  final bool paiementEnAttente; // espèces à régler à la livraison

  Commande({
    required this.id,
    required this.stationNom,
    required this.typeBouteille,
    required this.quantite,
    required this.montantTotal,
    required this.statut,
    this.date,
    required this.paye,
    required this.paiementEnAttente,
  });

  factory Commande.fromJson(Map<String, dynamic> j) {
    final paiements = (j['paiements'] as List? ?? []);
    return Commande(
      id: j['id'],
      stationNom: j['station']?['nom'] ?? '',
      typeBouteille: j['type_bouteille'],
      quantite: j['quantite'],
      montantTotal: double.tryParse(j['montant_total'].toString()) ?? 0,
      statut: j['statut'],
      date: DateTime.tryParse(j['created_at'] ?? '')?.toLocal(),
      paye: paiements.any((p) => p['statut'] == 'reussi'),
      paiementEnAttente: paiements.any((p) => p['statut'] == 'en_attente'),
    );
  }
}