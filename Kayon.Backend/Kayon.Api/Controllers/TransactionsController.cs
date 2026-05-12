using Kayon.Api.Models;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class TransactionsController : ControllerBase
{
    private readonly ITransactionService _transactionService;
    private readonly IUserAgencyService _userAgencyService;
    private readonly ILogger<TransactionsController> _logger;

    public TransactionsController(ITransactionService transactionService, IUserAgencyService userAgencyService, ILogger<TransactionsController> logger)
    {
        _transactionService = transactionService;
        _userAgencyService = userAgencyService;
        _logger = logger;
    }

    [HttpGet]
    public async Task<IActionResult> GetTransactions([FromQuery] int page = 1, [FromQuery] int pageSize = 20, [FromQuery] StatutPipeline? statut = null)
    {
        _logger.LogInformation("GET /api/transactions requested with page={Page}, pageSize={PageSize}, statut={Statut}", page, pageSize, statut);

        var allowedAgencyIds = await ResolveAllowedAgencyIdsAsync();
        if (allowedAgencyIds.Count == 0)
        {
            _logger.LogInformation("No agency resolved for GET /api/transactions, returning empty result");
            return Ok(new PagedResult<Transaction>
            {
                Items = new List<Transaction>(),
                TotalCount = 0,
                Page = page,
                PageSize = pageSize
            });
        }

        _logger.LogInformation("Resolved {AgencyCount} agency memberships for GET /api/transactions", allowedAgencyIds.Count);

        var result = await _transactionService.GetTransactionsAsync(allowedAgencyIds, page, pageSize, statut);
        
        // Log pour déboguer
        if (result.Items.Any())
        {
            var firstTransaction = result.Items.First();
            Console.WriteLine($"🔍 First transaction ID: {firstTransaction.Id}");
            Console.WriteLine($"   Reference: {firstTransaction.Reference}");
        }
        
        return Ok(result);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id)
    {
        var allowedAgencyIds = await ResolveAllowedAgencyIdsAsync();
        if (allowedAgencyIds.Count == 0)
        {
            return Forbid();
        }

        Console.WriteLine($"🔍 TransactionsController.GetById called with id: {id}");
        var transaction = await _transactionService.GetByIdAsync(id);
        if (transaction == null)
        {
            Console.WriteLine($"❌ Transaction not found: {id}");
            return NotFound(new { message = $"Transaction with id {id} not found" });
        }

        if (string.IsNullOrWhiteSpace(transaction.AgenceId) || !allowedAgencyIds.Contains(transaction.AgenceId, StringComparer.Ordinal))
        {
            return Forbid();
        }

        Console.WriteLine($"✅ Transaction found: {transaction.Reference}");
        return Ok(transaction);
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] Transaction transaction)
    {
        Console.WriteLine($"📥 TransactionsController.Create called");
        Console.WriteLine($"   ModelState.IsValid: {ModelState.IsValid}");
        
        if (!ModelState.IsValid)
        {
            foreach (var error in ModelState)
            {
                Console.WriteLine($"   ❌ {error.Key}: {string.Join(", ", error.Value.Errors.Select(e => e.ErrorMessage))}");
            }
            return BadRequest(ModelState);
        }
        
        try
        {
            _logger.LogInformation("POST /api/transactions requested");

            var requestedAgencyId = transaction.AgenceId?.Trim();
            if (string.IsNullOrWhiteSpace(requestedAgencyId))
            {
                return BadRequest(new { message = "AgenceId est obligatoire. Veuillez sélectionner une agence." });
            }

            if (!MongoDB.Bson.ObjectId.TryParse(requestedAgencyId, out _))
            {
                return BadRequest(new { message = "AgenceId invalide. Format ObjectId attendu." });
            }

            var allowedAgencyIds = await ResolveAllowedAgencyIdsAsync();
            if (allowedAgencyIds.Count == 0)
            {
                return Forbid();
            }

            if (!allowedAgencyIds.Contains(requestedAgencyId, StringComparer.Ordinal))
            {
                return Forbid();
            }

            Console.WriteLine($"📥 Creating transaction: {transaction.Reference}");
            Console.WriteLine($"   Type: {transaction.Type.Principal}");
            Console.WriteLine($"   AgentId: {transaction.AgentPrincipalId}");
            Console.WriteLine($"   Prix: {transaction.Financieres.PrixVenteTTC}");

            transaction.AgenceId = requestedAgencyId;
            var created = await _transactionService.CreateAsync(transaction);
            Console.WriteLine($"✅ Transaction created: {created.Id}");
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Error creating transaction: {ex.Message}");
            Console.WriteLine($"   Stack: {ex.StackTrace}");
            return BadRequest(new { error = ex.Message, details = ex.InnerException?.Message });
        }
    }

    private async Task<List<string>> ResolveAllowedAgencyIdsAsync()
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            _logger.LogWarning("NameIdentifier is missing in JWT when resolving allowed agencies");
            return new List<string>();
        }

        var agencies = await _userAgencyService.GetUserAgenciesAsync(userId);
        return agencies
            .Select(a => a.AgencyId)
            .Where(id => !string.IsNullOrWhiteSpace(id))
            .Distinct(StringComparer.Ordinal)
            .ToList();
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> Update(string id, [FromBody] Transaction transaction)
    {
        var allowedAgencyIds = await ResolveAllowedAgencyIdsAsync();
        if (allowedAgencyIds.Count == 0)
        {
            return Forbid();
        }

        var existing = await _transactionService.GetByIdAsync(id);
        if (existing == null)
            return NotFound();

        if (string.IsNullOrWhiteSpace(existing.AgenceId) || !allowedAgencyIds.Contains(existing.AgenceId, StringComparer.Ordinal))
        {
            return Forbid();
        }

        transaction.Id = id;
        transaction.AgenceId = existing.AgenceId;
        var updated = await _transactionService.UpdateAsync(id, transaction);
        if (updated == null)
            return NotFound();

        return Ok(updated);
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(string id)
    {
        var allowedAgencyIds = await ResolveAllowedAgencyIdsAsync();
        if (allowedAgencyIds.Count == 0)
        {
            return Forbid();
        }

        var existing = await _transactionService.GetByIdAsync(id);
        if (existing == null)
            return NotFound();

        if (string.IsNullOrWhiteSpace(existing.AgenceId) || !allowedAgencyIds.Contains(existing.AgenceId, StringComparer.Ordinal))
        {
            return Forbid();
        }

        var deleted = await _transactionService.DeleteAsync(id);
        if (!deleted)
            return NotFound();

        return NoContent();
    }
}
