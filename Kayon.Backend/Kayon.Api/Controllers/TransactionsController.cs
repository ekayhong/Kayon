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

    public TransactionsController(ITransactionService transactionService)
    {
        _transactionService = transactionService;
    }

    [HttpGet]
    public async Task<IActionResult> GetTransactions([FromQuery] int page = 1, [FromQuery] int pageSize = 20, [FromQuery] StatutPipeline? statut = null)
    {
        var agenceId = User.FindFirst("AgencyId")?.Value;
        if (string.IsNullOrEmpty(agenceId))
            return BadRequest("AgencyId manquant");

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
            var agenceId = User.FindFirst("AgencyId")?.Value;
            if (string.IsNullOrEmpty(agenceId))
            {
                Console.WriteLine("❌ AgencyId manquant dans le token");
                return BadRequest("AgencyId manquant");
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
