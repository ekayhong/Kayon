import '../../domain/entities/transaction.dart';

class TransactionModel {
  final String id;
  final String reference;
  final Map<String, dynamic> type;
  final String statutPipeline;
  final String agenceId;
  final String agentPrincipalId;
  final int probabiliteSucces;
  final DateTime dateCreation;
  final DateTime? dateCloturePrevue;
  final DateTime? dateClotureReelle;
  final List<String> biensPrincipaux;
  final List<Map<String, dynamic>> contacts;
  final Map<String, dynamic> financieres;
  final Map<String, dynamic>? notaire;
  final List<Map<String, dynamic>> timeline;
  final List<Map<String, dynamic>> taches;
  final double valeurPipeline;
  final String santeDeal;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  TransactionModel({
    required this.id,
    required this.reference,
    required this.type,
    required this.statutPipeline,
    required this.agenceId,
    required this.agentPrincipalId,
    required this.probabiliteSucces,
    required this.dateCreation,
    this.dateCloturePrevue,
    this.dateClotureReelle,
    required this.biensPrincipaux,
    required this.contacts,
    required this.financieres,
    this.notaire,
    required this.timeline,
    required this.taches,
    required this.valeurPipeline,
    required this.santeDeal,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    // MongoDB retourne _id, on le mappe vers id
    final id = json['id'] ?? json['_id'] ?? '';
    
    return TransactionModel(
      id: id,
      reference: json['reference'] ?? '',
      type: json['type'] ?? {},
      statutPipeline: json['statutPipeline'] ?? 'Prospect',
      agenceId: json['agenceId'] ?? '',
      agentPrincipalId: json['agentPrincipalId'] ?? '',
      probabiliteSucces: json['probabiliteSucces'] ?? 0,
      dateCreation: DateTime.parse(json['dateCreation']),
      dateCloturePrevue: json['dateCloturePrevue'] != null ? DateTime.parse(json['dateCloturePrevue']) : null,
      dateClotureReelle: json['dateClotureReelle'] != null ? DateTime.parse(json['dateClotureReelle']) : null,
      biensPrincipaux: List<String>.from(json['biensPrincipaux'] ?? []),
      contacts: List<Map<String, dynamic>>.from(json['contacts'] ?? []),
      financieres: json['financieres'] ?? {},
      notaire: json['notaire'],
      timeline: List<Map<String, dynamic>>.from(json['timeline'] ?? []),
      taches: List<Map<String, dynamic>>.from(json['taches'] ?? []),
      valeurPipeline: (json['valeurPipeline'] ?? 0).toDouble(),
      santeDeal: json['santeDeal'] ?? 'Verte',
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Transaction toEntity() {
    return Transaction(
      id: id,
      reference: reference,
      type: type['principal'] ?? '',
      sousType: type['sousType'],
      statutPipeline: statutPipeline,
      agenceId: agenceId,
      agentPrincipalId: agentPrincipalId,
      probabiliteSucces: probabiliteSucces,
      dateCreation: dateCreation,
      dateCloturePrevue: dateCloturePrevue,
      dateClotureReelle: dateClotureReelle,
      biensPrincipaux: biensPrincipaux,
      contacts: contacts.map((c) => TransactionContact(
        contactId: c['contactId'] ?? '',
        role: c['role'] ?? '',
        principal: c['principal'] ?? false,
        partageCoordonnees: c['partageCoordonnees'] ?? false,
        notaire: c['notaire'] != null ? NotaireSpecialisation(
          officeNotarial: c['notaire']['officeNotarial'],
          compromisRef: c['notaire']['compromisRef'],
          authentiqueRef: c['notaire']['authentiqueRef'],
          dateActePrevue: c['notaire']['dateActePrevue'] != null ? DateTime.parse(c['notaire']['dateActePrevue']) : null,
        ) : null,
      )).toList(),
      financieres: Financieres(
        prixVenteHT: (financieres['prixVenteHT'] ?? 0).toDouble(),
        prixVenteTTC: (financieres['prixVenteTTC'] ?? 0).toDouble(),
        commissionsAgence: (financieres['commissionsAgence'] ?? 0).toDouble(),
      ),
      notaire: notaire != null ? NotaireInfo(
        contactId: notaire!['contactId'],
        officeNotarial: notaire!['officeNotarial'],
        dateActePrevue: notaire!['dateActePrevue'] != null ? DateTime.parse(notaire!['dateActePrevue']) : null,
      ) : null,
      timeline: timeline.map((t) => TimelineEvent(
        etape: t['etape'] ?? '',
        date: DateTime.parse(t['date']),
        agentId: t['agentId'] ?? '',
        notes: t['notes'],
        documentsLies: List<String>.from(t['documentsLies'] ?? []),
        montant: t['montant']?.toDouble(),
      )).toList(),
      taches: taches.map((t) => Tache(
        titre: t['titre'] ?? '',
        assigneId: t['assigneId'] ?? '',
        deadline: DateTime.parse(t['deadline']),
        statut: t['statut'] ?? '',
        priorite: t['priorite'] ?? '',
        notificationEnvoyee: t['notificationEnvoyee'] ?? false,
      )).toList(),
      valeurPipeline: valeurPipeline,
      santeDeal: santeDeal,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
