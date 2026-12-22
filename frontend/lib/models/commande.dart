class Commande {
  final int id;
  final String stationNom;
  final String typeBouteille;
  final int quantite;
  final double montantTotal;
  final String statut; // en_attente, acceptee, prete, livree, annulee
  final DateTime? date;
  final bool paye;

  Commande({
    required this.id,
    required this.stationNom,
    required this.typeBouteille,
    required this.quantite,
    required this.montantTotal,
    required this.statut,
    this.date,
    required this.paye,
  });

  factory Commande.fromJson(Map<String, dynamic> j) => Commande(
        id: j['id'],
        stationNom: j['station']?['nom'] ?? '',
        typeBouteille: j['type_bouteille'],
        quantite: j['quantite'],
        montantTotal: double.tryParse(j['montant_total'].toString()) ?? 0,
        statut: j['statut'],
        date: DateTime.tryParse(j['created_at'] ?? '')?.toLocal(),
        paye: (j['paiements'] as List? ?? []).any((p) => p['statut'] == 'reussi'),
      );
}