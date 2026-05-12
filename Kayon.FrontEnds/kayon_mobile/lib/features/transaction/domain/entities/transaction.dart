class Transaction {
  final String id;
  final String reference;
  final String type;
  final String? sousType;
  final String statutPipeline;
  final String agenceId;
  final String agentPrincipalId;
  final int probabiliteSucces;
  final DateTime dateCreation;
  final DateTime? dateCloturePrevue;
  final DateTime? dateClotureReelle;
  final List<String> biensPrincipaux;
  final List<TransactionContact> contacts;
  final Financieres financieres;
  final NotaireInfo? notaire;
  final List<TimelineEvent> timeline;
  final List<Tache> taches;
  final double valeurPipeline;
  final String santeDeal;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaction({
    required this.id,
    required this.reference,
    required this.type,
    this.sousType,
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
    this.timeline = const [],
    this.taches = const [],
    required this.valeurPipeline,
    required this.santeDeal,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
}

class TransactionContact {
  final String contactId;
  final String role;
  final bool principal;
  final bool partageCoordonnees;
  final NotaireSpecialisation? notaire;

  TransactionContact({
    required this.contactId,
    required this.role,
    required this.principal,
    required this.partageCoordonnees,
    this.notaire,
  });
}

class NotaireSpecialisation {
  final String? officeNotarial;
  final String? compromisRef;
  final String? authentiqueRef;
  final DateTime? dateActePrevue;

  NotaireSpecialisation({
    this.officeNotarial,
    this.compromisRef,
    this.authentiqueRef,
    this.dateActePrevue,
  });
}

class Financieres {
  final double prixVenteHT;
  final double prixVenteTTC;
  final double commissionsAgence;

  Financieres({
    required this.prixVenteHT,
    required this.prixVenteTTC,
    required this.commissionsAgence,
  });
}

class NotaireInfo {
  final String? contactId;
  final String? officeNotarial;
  final DateTime? dateActePrevue;

  NotaireInfo({
    this.contactId,
    this.officeNotarial,
    this.dateActePrevue,
  });
}

class TimelineEvent {
  final String etape;
  final DateTime date;
  final String agentId;
  final String? notes;
  final List<String> documentsLies;
  final double? montant;

  TimelineEvent({
    required this.etape,
    required this.date,
    required this.agentId,
    this.notes,
    this.documentsLies = const [],
    this.montant,
  });
}

class Tache {
  final String titre;
  final String assigneId;
  final DateTime deadline;
  final String statut;
  final String priorite;
  final bool notificationEnvoyee;

  Tache({
    required this.titre,
    required this.assigneId,
    required this.deadline,
    required this.statut,
    required this.priorite,
    required this.notificationEnvoyee,
  });
}
