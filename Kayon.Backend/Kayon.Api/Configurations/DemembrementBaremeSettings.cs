namespace Kayon.Api.Configurations;

public class DemembrementBaremeSettings
{
    // Fallback values used when no active bareme is found in MongoDB collection
    // "demembrement_baremes".
    public List<AgeBracket> LifeUsufructByAge { get; set; } = new();
    public List<FixedTermBracket> FixedTermUsufructByYears { get; set; } = new();
    public decimal? DefaultUsufructPercentage { get; set; } = 50m;
}

public class AgeBracket
{
    public int MaxAge { get; set; }
    public decimal UsufructPercentage { get; set; }
}

public class FixedTermBracket
{
    public int MaxYears { get; set; }
    public decimal UsufructPercentage { get; set; }
}
