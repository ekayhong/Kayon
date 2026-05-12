using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;
using System.ComponentModel.DataAnnotations;

namespace Kayon.Api.Models;

public enum TypeTransactionPrincipal
{
    Vente,
    Location,
    Viager,
    GestionLocative,
    Estimation
}

public enum TypeTransactionSous
{
    VaagerOccupe,
    ViagerLibre,
    Bail36,
    BailCommercial,
    NuePropriete,
    TerrainConstructible
}

public enum StatutPipeline
{
    Prospect,
    Visite,
    Offre,
    Compromis,
    Signature,
    Archive
}

public enum RoleContactTransaction
{
    Vendeur,
    Acheteur,
    Locataire,
    Proprietaire,
    Notaire,
    Diagnostiqueur,
    Banquier,
    Assureur
}

public enum TypeMandat
{
    Exclusif,
    Simple,
    Recherche,
    Delegation
}

public enum SanteDeal
{
    Verte,
    Orange,
    Rouge
}

public enum StatutTache
{
    Todo,
    EnCours,
    Done,
    Bloque
}

public enum PrioriteTache
{
    Haute,
    Moyenne,
    Faible
}

public class TypeTransaction
{
    [BsonElement("principal")]
    public TypeTransactionPrincipal Principal { get; set; }

    [BsonElement("sousType")]
    public TypeTransactionSous? SousType { get; set; }
}

public class NotaireSpecialisation
{
    [BsonElement("officeNotarial")]
    public string? OfficeNotarial { get; set; }

    [BsonElement("compromisRef")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? CompromisRef { get; set; }

    [BsonElement("authentiqueRef")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? AuthentiqueRef { get; set; }

    [BsonElement("dateActePrevue")]
    public DateTime? DateActePrevue { get; set; }
}

public class TransactionContact
{
    [BsonElement("contactId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string ContactId { get; set; } = string.Empty;

    [BsonElement("role")]
    public string Role { get; set; } = string.Empty;

    [BsonElement("principal")]
    public bool Principal { get; set; }

    [BsonElement("partageCoordonnees")]
    public bool PartageCoordonnees { get; set; }

    [BsonElement("notaire")]
    public NotaireSpecialisation? Notaire { get; set; }
}

public class Acompte
{
    [BsonElement("montant")]
    public decimal Montant { get; set; }

    [BsonElement("date")]
    public DateTime Date { get; set; }

    [BsonElement("mode")]
    public string Mode { get; set; } = string.Empty;
}

public class FraisDetails
{
    [BsonElement("diagnostics")]
    public decimal Diagnostics { get; set; }

    [BsonElement("plusValueEstimee")]
    public decimal? PlusValueEstimee { get; set; }

    [BsonElement("ifiImpact")]
    public decimal? IfiImpact { get; set; }
}

public class IndexationRente
{
    [BsonElement("annee")]
    public int Annee { get; set; }

    [BsonElement("coefficientIrpp")]
    public double CoefficientIrpp { get; set; }

    [BsonElement("renteIndexee")]
    public decimal RenteIndexee { get; set; }
}

public class Financieres
{
    [BsonElement("prixVenteHT")]
    public decimal PrixVenteHT { get; set; }

    [BsonElement("prixVenteTTC")]
    public decimal PrixVenteTTC { get; set; }

    [BsonElement("bouquetViager")]
    public decimal? BouquetViager { get; set; }

    [BsonElement("renteMensuelle")]
    public decimal? RenteMensuelle { get; set; }

    [BsonElement("indexation")]
    public string? Indexation { get; set; }

    [BsonElement("commissionsAgence")]
    public decimal CommissionsAgence { get; set; }

    [BsonElement("fraisNotaireEstimes")]
    public decimal? FraisNotaireEstimes { get; set; }

    [BsonElement("acomptes")]
    public List<Acompte> Acomptes { get; set; } = new();

    [BsonElement("rendementBrut")]
    public double? RendementBrut { get; set; }

    [BsonElement("fraisDetails")]
    public FraisDetails? FraisDetails { get; set; }

    [BsonElement("indexationsRentes")]
    public List<IndexationRente> IndexationsRentes { get; set; } = new();
}

public class Conformite
{
    [BsonElement("dpeValide")]
    public bool DpeValide { get; set; }

    [BsonElement("bailAlurCompliant")]
    public bool? BailAlurCompliant { get; set; }

    [BsonElement("encadrementLoyers")]
    public string? EncadrementLoyers { get; set; }

    [BsonElement("diagnostics")]
    public List<string> Diagnostics { get; set; } = new();

    [BsonElement("srpValide")]
    public bool? SrpValide { get; set; }
}

public class Mandat
{
    [BsonElement("numero")]
    public string Numero { get; set; } = string.Empty;

    [BsonElement("type")]
    public TypeMandat Type { get; set; }

    [BsonElement("dateSignature")]
    public DateTime DateSignature { get; set; }

    [BsonElement("dateFin")]
    public DateTime DateFin { get; set; }

    [BsonElement("zoneGeo")]
    public List<string> ZoneGeo { get; set; } = new();

    [BsonElement("horodatageTiers")]
    public string? HorodatageTiers { get; set; }
}

public class Consentement
{
    [BsonElement("type")]
    public string Type { get; set; } = string.Empty;

    [BsonElement("date")]
    public DateTime Date { get; set; }

    [BsonElement("dureeMois")]
    public int DureeMois { get; set; }

    [BsonElement("ipConsent")]
    public string? IpConsent { get; set; }

    [BsonElement("canal")]
    public string Canal { get; set; } = string.Empty;
}

public class Rgpd
{
    [BsonElement("consentements")]
    public List<Consentement> Consentements { get; set; } = new();

    [BsonElement("optOut")]
    public bool OptOut { get; set; }

    [BsonElement("responsableTraitement")]
    public string ResponsableTraitement { get; set; } = string.Empty;
}

public class CompDvf
{
    [BsonElement("idDvf")]
    public string IdDvf { get; set; } = string.Empty;

    [BsonElement("adresse")]
    public string Adresse { get; set; } = string.Empty;

    [BsonElement("prixM2")]
    public decimal PrixM2 { get; set; }

    [BsonElement("surface")]
    public double Surface { get; set; }

    [BsonElement("dateVente")]
    public DateTime DateVente { get; set; }

    [BsonElement("similarite")]
    public int Similarite { get; set; }
}

public class NotaireInfo
{
    [BsonElement("contactId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? ContactId { get; set; }

    [BsonElement("officeNotarial")]
    public string? OfficeNotarial { get; set; }

    [BsonElement("compromisRef")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? CompromisRef { get; set; }

    [BsonElement("authentiqueRef")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? AuthentiqueRef { get; set; }

    [BsonElement("dateActePrevue")]
    public DateTime? DateActePrevue { get; set; }
}

public class TimelineEvent
{
    [BsonElement("etape")]
    public string Etape { get; set; } = string.Empty;

    [BsonElement("date")]
    public DateTime Date { get; set; }

    [BsonElement("agentId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgentId { get; set; } = string.Empty;

    [BsonElement("notes")]
    public string? Notes { get; set; }

    [BsonElement("documentsLies")]
    public List<string> DocumentsLies { get; set; } = new();

    [BsonElement("montant")]
    public decimal? Montant { get; set; }
}

public class Tache
{
    [BsonElement("titre")]
    public string Titre { get; set; } = string.Empty;

    [BsonElement("assigneId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AssigneId { get; set; } = string.Empty;

    [BsonElement("deadline")]
    public DateTime Deadline { get; set; }

    [BsonElement("statut")]
    public StatutTache Statut { get; set; }

    [BsonElement("priorite")]
    public PrioriteTache Priorite { get; set; }

    [BsonElement("notificationEnvoyee")]
    public bool NotificationEnvoyee { get; set; }
}

public class Transaction
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    [BsonElement("reference")]
    [Required]
    public string Reference { get; set; } = string.Empty;

    [BsonElement("type")]
    [Required]
    public TypeTransaction Type { get; set; } = new();

    [BsonElement("statutPipeline")]
    public StatutPipeline StatutPipeline { get; set; }

    [BsonElement("agenceId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgenceId { get; set; } = string.Empty;

    [BsonElement("agentPrincipalId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [Required]
    public string AgentPrincipalId { get; set; } = string.Empty;

    [BsonElement("probabiliteSucces")]
    public int ProbabiliteSucces { get; set; }

    [BsonElement("dateCreation")]
    public DateTime DateCreation { get; set; } = DateTime.UtcNow;

    [BsonElement("dateCloturePrevue")]
    public DateTime? DateCloturePrevue { get; set; }

    [BsonElement("dateClotureReelle")]
    public DateTime? DateClotureReelle { get; set; }

    [BsonElement("biensPrincipaux")]
    public List<string> BiensPrincipaux { get; set; } = new();

    [BsonElement("contacts")]
    public List<TransactionContact> Contacts { get; set; } = new();

    [BsonElement("financieres")]
    public Financieres Financieres { get; set; } = new();

    [BsonElement("conformite")]
    public Conformite? Conformite { get; set; }

    [BsonElement("mandat")]
    public Mandat? Mandat { get; set; }

    [BsonElement("rgpd")]
    public Rgpd? Rgpd { get; set; }

    [BsonElement("compsDVF")]
    public List<CompDvf> CompsDvf { get; set; } = new();

    [BsonElement("notaire")]
    public NotaireInfo? Notaire { get; set; }

    [BsonElement("timeline")]
    public List<TimelineEvent> Timeline { get; set; } = new();

    [BsonElement("taches")]
    public List<Tache> Taches { get; set; } = new();

    [BsonElement("valeurPipeline")]
    public decimal ValeurPipeline { get; set; }

    [BsonElement("santeDeal")]
    public SanteDeal SanteDeal { get; set; }

    [BsonElement("notes")]
    public string? Notes { get; set; }

    [BsonElement("documents")]
    public List<string> Documents { get; set; } = new();

    [BsonElement("supprime")]
    public bool Supprime { get; set; }

    [BsonElement("version")]
    public int Version { get; set; } = 1;

    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
