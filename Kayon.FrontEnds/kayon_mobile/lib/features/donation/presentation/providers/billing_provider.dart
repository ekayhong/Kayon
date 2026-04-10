import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/billing_repository.dart';

/// Provider pour le repository de billing
final billingRepositoryProvider = Provider<BillingRepository>((ref) {
  return getIt<BillingRepository>();
});

/// Provider pour récupérer la liste des plans disponibles
final plansProvider = FutureProvider<List<Plan>>((ref) async {
  final repository = ref.watch(billingRepositoryProvider);
  try {
    final plans = await repository.getPlans();
    return plans;
  } catch (e) {
    // Si erreur 401 ou autre, retourner une liste vide
    // L'UI affichera les plans par défaut
    return [];
  }
});

/// Provider pour récupérer un plan spécifique par ID
final planByIdProvider = FutureProvider.family<Plan?, String>((
  ref,
  planId,
) async {
  final repository = ref.watch(billingRepositoryProvider);
  try {
    final plan = await repository.getPlanById(planId);
    return plan;
  } catch (e) {
    return null;
  }
});

/// Provider pour récupérer l'abonnement actuel de l'utilisateur
final currentSubscriptionProvider =
    FutureProvider.family<Subscription?, String>((ref, customerId) async {
      if (customerId.isEmpty) return null;

      final repository = ref.watch(billingRepositoryProvider);
      try {
        final subscription = await repository.getCurrentSubscription(
          customerId,
        );
        return subscription;
      } catch (e) {
        return null;
      }
    });

/// État pour le BillingNotifier
class BillingState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  BillingState({this.isLoading = false, this.error, this.successMessage});

  BillingState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return BillingState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

/// Notifier pour gérer les actions de billing (souscrire, annuler, payer)
class BillingNotifier extends Notifier<BillingState> {
  late final BillingRepository _repository;

  @override
  BillingState build() {
    _repository = ref.read(billingRepositoryProvider);
    return BillingState();
  }

  /// Créer un abonnement pour un client
  Future<Subscription?> createSubscription(
    String customerId,
    String planId,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final subscription = await _repository.createSubscription(
        customerId,
        planId,
      );
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Abonnement créé avec succès',
      );
      return subscription;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création de l\'abonnement: $e',
      );
      return null;
    }
  }

  /// Annuler un abonnement
  Future<Subscription?> cancelSubscription(String subscriptionId) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final subscription = await _repository.cancelSubscription(subscriptionId);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Abonnement annulé avec succès',
      );
      return subscription;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'annulation: $e',
      );
      return null;
    }
  }

  /// Créer un intent de paiement pour un don ponctuel
  Future<Map<String, dynamic>?> createDonationPaymentIntent({
    required int amountMinor,
    required String currency,
    String? userId,
    String? customerEmail,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final result = await _repository.createDonationPaymentIntent(
        amountMinor: amountMinor,
        currency: currency,
        userId: userId,
        customerEmail: customerEmail,
      );
      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création du paiement: $e',
      );
      return null;
    }
  }

  /// Créer un intent de paiement pour un don récurrent
  Future<Map<String, dynamic>?> createDonationSubscriptionIntent({
    required int amountMinor,
    required String currency,
    String? userId,
    String? customerEmail,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final result = await _repository.createDonationSubscriptionIntent(
        amountMinor: amountMinor,
        currency: currency,
        userId: userId,
        customerEmail: customerEmail,
      );
      state = state.copyWith(isLoading: false);
      return result;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création de l\'abonnement: $e',
      );
      return null;
    }
  }

  /// Créer une session de checkout pour un don
  Future<String?> createDonationCheckout({
    required int amountMinor,
    required String currency,
    required bool recurring,
    String? userId,
    String? customerEmail,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final checkoutUrl = await _repository.createDonationCheckout(
        amountMinor: amountMinor,
        currency: currency,
        recurring: recurring,
        userId: userId,
        customerEmail: customerEmail,
      );
      state = state.copyWith(isLoading: false);
      return checkoutUrl;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création du checkout: $e',
      );
      return null;
    }
  }

  /// Réinitialiser les messages d'erreur et de succès
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

/// Provider pour le BillingNotifier
final billingNotifierProvider = NotifierProvider<BillingNotifier, BillingState>(
  () {
    return BillingNotifier();
  },
);
