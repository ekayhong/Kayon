namespace Kayon.Api.Models;

public sealed class PotentialProspectMatch
{
    public Contact Contact { get; set; } = null!;
    public bool IsStrictMatch { get; set; }
    public double Score { get; set; }
    public IReadOnlyList<string> Warnings { get; set; } = Array.Empty<string>();
}
