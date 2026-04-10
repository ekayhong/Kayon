using Kayon.Api.Models;

namespace Kayon.Api.Services;

public interface ITransactionService
{
    Task<PagedResult<Transaction>> GetTransactionsAsync(string agenceId, int page = 1, int pageSize = 20, StatutPipeline? statut = null);
    Task<Transaction?> GetByIdAsync(string id);
    Task<Transaction> CreateAsync(Transaction transaction);
    Task<Transaction?> UpdateAsync(string id, Transaction transaction);
    Task<bool> DeleteAsync(string id);
}
