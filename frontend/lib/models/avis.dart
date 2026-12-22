class Avis {
  final int id;
  final int note;
  final String? commentaire;
  final String auteur;
  final DateTime? date;

  Avis({
    required this.id,
    required this.note,
    this.commentaire,
    required this.auteur,
    this.date,
  });

  factory Avis.fromJson(Map<String, dynamic> j) => Avis(
        id: j['id'],
        note: j['note'],
        commentaire: j['commentaire'],
        auteur: j['auteur'],
        date: DateTime.tryParse(j['date'] ?? '')?.toLocal(),
      );
}

class AvisResume {
  final double? moyenne;
  final int total;
  final Avis? monAvis;
  final List<Avis> avis;

  AvisResume({
    this.moyenne,
    required this.total,
    this.monAvis,
    required this.avis,
  });

  factory AvisResume.fromJson(Map<String, dynamic> j) => AvisResume(
        moyenne:
            j['moyenne'] == null ? null : double.tryParse(j['moyenne'].toString()),
        total: j['total'] ?? 0,
        monAvis: j['mon_avis'] == null ? null : Avis.fromJson(j['mon_avis']),
        avis: (j['avis'] as List? ?? []).map((e) => Avis.fromJson(e)).toList(),
      );
}