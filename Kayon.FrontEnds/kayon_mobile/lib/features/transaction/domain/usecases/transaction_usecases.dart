import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class GetTransactionsUseCase {
  final TransactionRepository repository;

  GetTransactionsUseCase(this.repository);

  Future<List<Transaction>> call({
    int page = 1,
    int pageSize = 20,
    String? statut,
  }) {
    return repository.getTransactions(
      page: page,
      pageSize: pageSize,
      statut: statut,
    );
  }
}

class GetTransactionByIdUseCase {
  final TransactionRepository repository;

  GetTransactionByIdUseCase(this.repository);

  Future<Transaction> call(String id) {
    return repository.getTransactionById(id);
  }
}

class CreateTransactionUseCase {
  final TransactionRepository repository;

  CreateTransactionUseCase(this.repository);

  Future<Transaction> call(Transaction transaction) {
    return repository.createTransaction(transaction);
  }
}

class UpdateTransactionUseCase {
  final TransactionRepository repository;

  UpdateTransactionUseCase(this.repository);

  Future<Transaction> call(String id, Transaction transaction) {
    return repository.updateTransaction(id, transaction);
  }
}

class DeleteTransactionUseCase {
  final TransactionRepository repository;

  DeleteTransactionUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteTransaction(id);
  }
}

enum DealPrimaryRole { buyer, tenant, sellerOwner }

class DealPropertyContext {
  const DealPropertyContext({
    required this.agencyId,
    required this.negotiatorUserId,
  });

  final String agencyId;
  final String negotiatorUserId;
}

class DealContactContext {
  const DealContactContext({
    required this.agencyId,
    required this.canBeBuyer,
    required this.canBeTenant,
    required this.canBeSellerOwner,
  });

  final String agencyId;
  final bool canBeBuyer;
  final bool canBeTenant;
  final bool canBeSellerOwner;
}

class CreateDealFromContactRequest {
  const CreateDealFromContactRequest({
    required this.currentUserId,
    required this.currentAgencyId,
    required this.transactionType,
    required this.statutPipeline,
    required this.primaryRole,
    required this.probabiliteSucces,
    required this.prixCible,
    required this.closingDays,
    required this.selectedBienId,
    required this.selectedContactId,
    required this.partageCoordonnees,
    required this.notaireId,
    required this.officeNotarial,
    required this.dateActePrevue,
    required this.notes,
    required this.now,
    required this.loadPropertyContext,
    required this.loadContactContext,
    this.preferredReference,
  });

  final String currentUserId;
  final String currentAgencyId;
  final String transactionType;
  final String statutPipeline;
  final DealPrimaryRole primaryRole;
  final int probabiliteSucces;
  final double prixCible;
  final int closingDays;
  final String selectedBienId;
  final String selectedContactId;
  final bool partageCoordonnees;
  final String? notaireId;
  final String? officeNotarial;
  final DateTime? dateActePrevue;
  final String? notes;
  final DateTime now;
  final String? preferredReference;
  final Future<DealPropertyContext?> Function(String propertyId)
  loadPropertyContext;
  final Future<DealContactContext?> Function(String contactId)
  loadContactContext;
}

class CreateDealFromContactResult {
  const CreateDealFromContactResult({
    required this.transaction,
    required this.resolvedAgencyId,
    required this.resolvedAgentPrincipalId,
  });

  final Transaction transaction;
  final String resolvedAgencyId;
  final String resolvedAgentPrincipalId;
}

class CreateDealFromContactUseCase {
  Future<CreateDealFromContactResult> call(
    CreateDealFromContactRequest request,
  ) async {
    final selectedBienId = request.selectedBienId.trim();
    final selectedContactId = request.selectedContactId.trim();

    if (selectedBienId.isEmpty || selectedContactId.isEmpty) {
      throw Exception('Bien et contact sont requis pour créer le deal.');
    }

    var resolvedAgentPrincipalId = request.currentUserId.trim();
    var resolvedAgencyId = request.currentAgencyId.trim();

    final propertyContext = await request.loadPropertyContext(selectedBienId);
    if (propertyContext != null) {
      final negotiator = propertyContext.negotiatorUserId.trim();
      if (negotiator.isNotEmpty) {
        resolvedAgentPrincipalId = negotiator;
      }

      final propertyAgencyId = propertyContext.agencyId.trim();
      if (propertyAgencyId.isNotEmpty) {
        resolvedAgencyId = propertyAgencyId;
      }
    }

    final contactContext = await request.loadContactContext(selectedContactId);
    if (contactContext == null) {
      throw Exception('Impossible de valider l\'agence du contact.');
    }

    final contactAgencyId = contactContext.agencyId.trim();
    if (resolvedAgencyId.isNotEmpty &&
        contactAgencyId.isNotEmpty &&
        resolvedAgencyId != contactAgencyId) {
      throw Exception(
        'Le contact sélectionné n\'est pas dans la même agence que le bien.',
      );
    }

    if (resolvedAgencyId.isEmpty && contactAgencyId.isNotEmpty) {
      resolvedAgencyId = contactAgencyId;
    }

    if (!_contactMatchesPrimaryRole(contactContext, request.primaryRole)) {
      throw Exception(
        'Le contact ne correspond pas au rôle principal sélectionné (${_primaryRoleLabel(request.primaryRole)}).',
      );
    }

    if (resolvedAgentPrincipalId.isEmpty) {
      throw Exception(
        'Impossible de déterminer l\'agent principal (négociateur du bien).',
      );
    }

    final txNow = request.now;
    final preferredReference = (request.preferredReference ?? '').trim();
    final cleanNotaryId = (request.notaireId ?? '').trim();
    final cleanOffice = (request.officeNotarial ?? '').trim();
    final cleanNotes = (request.notes ?? '').trim();

    final transaction = Transaction(
      id: '',
      reference: preferredReference.isNotEmpty
          ? preferredReference
          : 'TX-${txNow.millisecondsSinceEpoch}',
      type: request.transactionType,
      sousType: null,
      statutPipeline: request.statutPipeline,
      agenceId: resolvedAgencyId,
      agentPrincipalId: resolvedAgentPrincipalId,
      probabiliteSucces: request.probabiliteSucces,
      dateCreation: txNow,
      dateCloturePrevue: txNow.add(Duration(days: request.closingDays)),
      dateClotureReelle: null,
      biensPrincipaux: [selectedBienId],
      contacts: [
        TransactionContact(
          contactId: selectedContactId,
          role: _primaryRoleLabel(request.primaryRole),
          principal: true,
          partageCoordonnees: request.partageCoordonnees,
        ),
      ],
      financieres: Financieres(
        prixVenteHT: request.prixCible,
        prixVenteTTC: request.prixCible * 1.2,
        commissionsAgence: request.prixCible * 0.05,
      ),
      notaire:
          cleanOffice.isNotEmpty ||
              request.dateActePrevue != null ||
              cleanNotaryId.isNotEmpty
          ? NotaireInfo(
              contactId: cleanNotaryId.isEmpty ? null : cleanNotaryId,
              officeNotarial: cleanOffice.isEmpty ? null : cleanOffice,
              dateActePrevue: request.dateActePrevue,
            )
          : null,
      valeurPipeline: request.prixCible,
      santeDeal: 'Verte',
      notes: cleanNotes,
      createdAt: txNow,
      updatedAt: txNow,
    );

    return CreateDealFromContactResult(
      transaction: transaction,
      resolvedAgencyId: resolvedAgencyId,
      resolvedAgentPrincipalId: resolvedAgentPrincipalId,
    );
  }

  bool _contactMatchesPrimaryRole(
    DealContactContext contact,
    DealPrimaryRole role,
  ) {
    switch (role) {
      case DealPrimaryRole.buyer:
        return contact.canBeBuyer;
      case DealPrimaryRole.tenant:
        return contact.canBeTenant;
      case DealPrimaryRole.sellerOwner:
        return contact.canBeSellerOwner;
    }
  }

  String _primaryRoleLabel(DealPrimaryRole role) {
    switch (role) {
      case DealPrimaryRole.buyer:
        return 'Acquereur';
      case DealPrimaryRole.tenant:
        return 'Locataire';
      case DealPrimaryRole.sellerOwner:
        return 'Vendeur/Proprietaire';
    }
  }
}
