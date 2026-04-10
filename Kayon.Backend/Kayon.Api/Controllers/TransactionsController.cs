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
    private readonly IUserService _userService;
    private readonly ILogger<TransactionsController> _logger;

    public TransactionsController(ITransactionService transactionService, IUserService userService, ILogger<TransactionsController> logger)
    {
        _transactionService = transactionService;
        _userService = userService;
        _logger = logger;
    }

    [HttpGet]
    public async Task<IActionResult> GetTransactions([FromQuery] int page = 1, [FromQuery] int pageSize = 20, [FromQuery] StatutPipeline? statut = null)
    {
        _logger.LogInformation("GET /api/transactions requested with page={Page}, pageSize={PageSize}, statut={Statut}", page, pageSize, statut);

        var agenceId = await ResolveAgencyIdAsync();
        if (string.IsNullOrEmpty(agenceId))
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

        _logger.LogInformation("Resolved agencyId {AgencyId} for GET /api/transactions", agenceId);

        var result = await _transactionService.GetTransactionsAsync(agenceId, page, pageSize, statut);
        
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
        Console.WriteLine($"🔍 TransactionsController.GetById called with id: {id}");
        var transaction = await _transactionService.GetByIdAsync(id);
        if (transaction == null)
        {
            Console.WriteLine($"❌ Transaction not found: {id}");
            return NotFound(new { message = $"Transaction with id {id} not found" });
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

            var agenceId = await ResolveAgencyIdAsync();
            if (string.IsNullOrEmpty(agenceId))
            {
                _logger.LogInformation("No agency resolved for POST /api/transactions, returning empty response");
                return NoContent();
            }

            Console.WriteLine($"📥 Creating transaction: {transaction.Reference}");
            Console.WriteLine($"   Type: {transaction.Type.Principal}");
            Console.WriteLine($"   AgentId: {transaction.AgentPrincipalId}");
            Console.WriteLine($"   Prix: {transaction.Financieres.PrixVenteTTC}");

            transaction.AgenceId = agenceId;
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

    private async Task<string?> ResolveAgencyIdAsync()
    {
        var agencyId = User.FindFirst("agencyId")?.Value
            ?? User.FindFirst("AgencyId")?.Value
            ?? User.FindFirst("agency_id")?.Value;

        if (!string.IsNullOrWhiteSpace(agencyId))
        {
            _logger.LogDebug("agencyId resolved from token claim: {AgencyId}", agencyId);
            return agencyId;
        }

        var userId = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            _logger.LogWarning("No agencyId claim found and NameIdentifier is missing in the JWT");
            return null;
        }

        _logger.LogDebug("No agencyId claim found, falling back to primary agency lookup for user {UserId}", userId);

        var primaryAgencyId = await _userService.GetUserPrimaryAgencyIdAsync(userId);
        if (string.IsNullOrWhiteSpace(primaryAgencyId))
            _logger.LogWarning("Primary agency lookup returned no result for user {UserId}", userId);
        else
            _logger.LogInformation("Primary agency lookup resolved agencyId {AgencyId} for user {UserId}", primaryAgencyId, userId);

        return primaryAgencyId;
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> Update(string id, [FromBody] Transaction transaction)
    {
        transaction.Id = id;
        var updated = await _transactionService.UpdateAsync(id, transaction);
        if (updated == null)
            return NotFound();

        return Ok(updated);
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(string id)
    {
        var deleted = await _transactionService.DeleteAsync(id);
        if (!deleted)
            return NotFound();

        return NoContent();
    }
}
