namespace Kayon.Billing.Api.Models;

/// <summary>Période de facturation pour les plans d'abonnement</summary>
public enum BillingInterval
{
    /// <summary>Facturation mensuelle</summary>
    Month,
    
    /// <summary>Facturation annuelle</summary>
    Year
}

/// <summary>Statut d'un abonnement client</summary>
public enum SubscriptionStatus
{
    /// <summary>Abonnement actif et en bon état</summary>
    Active,
    
    /// <summary>Paiement en retard</summary>
    PastDue,
    
    /// <summary>Abonnement annulé</summary>
    Canceled,
    
    /// <summary>Abonnement inachevé (rarement utilisé)</summary>
    Incomplete
}

/// <summary>Statut d'un paiement (transaction financière)</summary>
public enum PaymentStatus
{
    /// <summary>En attente de traitement par Stripe</summary>
    Pending,
    
    /// <summary>Paiement accepté avec succès</summary>
    Succeeded,
    
    /// <summary>Paiement refusé/échoué</summary>
    Failed
}

/// <summary>Type de don (unique ou récurrent)</summary>
public enum DonationInterval
{
    /// <summary>Don unique (ponctuel)</summary>
    OneTime,
    
    /// <summary>Don récurrent/abonnement mensuel</summary>
    Monthly
}

/// <summary>Statut d'un don</summary>
public enum DonationStatus
{
    /// <summary>Don en cours de traitement Stripe</summary>
    Pending,
    
    /// <summary>Don accepté avec succès</summary>
    Succeeded,
    
    /// <summary>Don refusé/échoué</summary>
    Failed,
    
    /// <summary>Don annulé par l'utilisateur ou l'administrateur</summary>
    Canceled
}
