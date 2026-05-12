using Kayon.Api.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public class TransactionService : BaseMongoService<Transaction>, ITransactionService
{
    private readonly IMongoCollection<Contact> _contactsCollection;

    public TransactionService(IMongoDatabase database) : base(database, "transactions")
    {
        _contactsCollection = database.GetCollection<Contact>("contacts");
    }

    public async Task<PagedResult<Transaction>> GetTransactionsAsync(IEnumerable<string> agenceIds, int page = 1, int pageSize = 20, StatutPipeline? statut = null)
    {
        var allowedAgencyIds = (agenceIds ?? Enumerable.Empty<string>())
            .Where(id => !string.IsNullOrWhiteSpace(id))
            .Select(id => id.Trim())
            .Distinct(StringComparer.Ordinal)
            .ToList();

        if (allowedAgencyIds.Count == 0)
        {
            return new PagedResult<Transaction>
            {
                Items = new List<Transaction>(),
                TotalCount = 0,
                Page = page,
                PageSize = pageSize
            };
        }

        var filterBuilder = Builders<Transaction>.Filter;
        var filter = filterBuilder.In(t => t.AgenceId, allowedAgencyIds) & filterBuilder.Eq(t => t.Supprime, false);

        if (statut.HasValue)
            filter &= filterBuilder.Eq(t => t.StatutPipeline, statut.Value);

        var totalCount = await _collection.CountDocumentsAsync(filter);
        var items = await _collection.Find(filter)
            .SortByDescending(t => t.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Limit(pageSize)
            .ToListAsync();

        return new PagedResult<Transaction>
        {
            Items = items,
            TotalCount = (int)totalCount,
            Page = page,
            PageSize = pageSize
        };
    }

    public override async Task<Transaction?> GetByIdAsync(string id)
    {
        Console.WriteLine($"🔍 TransactionService.GetByIdAsync called with id: {id}");
        var transaction = await _collection.Find(t => t.Id == id && !t.Supprime).FirstOrDefaultAsync();
        if (transaction == null)
        {
            Console.WriteLine($"❌ Transaction not found in database: {id}");
            // Vérifions si la transaction existe mais est supprimée
            var deletedTransaction = await _collection.Find(t => t.Id == id).FirstOrDefaultAsync();
            if (deletedTransaction != null)
            {
                Console.WriteLine($"⚠️  Transaction exists but is marked as deleted (Supprime={deletedTransaction.Supprime})");
            }
        }
        else
        {
            Console.WriteLine($"✅ Transaction found: {transaction.Reference}");
        }
        return transaction;
    }

    public override async Task<Transaction> CreateAsync(Transaction transaction)
    {
        try
        {
            Console.WriteLine($"📥 TransactionService.CreateAsync called");
            Console.WriteLine($"   Reference: {transaction.Reference}");
            Console.WriteLine($"   AgenceId: {transaction.AgenceId}");
            Console.WriteLine($"   AgentPrincipalId: {transaction.AgentPrincipalId}");
            
            transaction.CreatedAt = DateTime.UtcNow;
            transaction.UpdatedAt = DateTime.UtcNow;
            
            await _collection.InsertOneAsync(transaction);
            Console.WriteLine($"✅ Transaction created with ID: {transaction.Id}");

            // Lier automatiquement les contacts au deal créé
            if (transaction.Contacts?.Count > 0 && !string.IsNullOrEmpty(transaction.Id))
            {
                foreach (var txContact in transaction.Contacts)
                {
                    if (string.IsNullOrWhiteSpace(txContact.ContactId) ||
                        !ObjectId.TryParse(txContact.ContactId, out _))
                    {
                        continue;
                    }

                    var contactUpdate = Builders<Contact>.Update
                        .AddToSet(c => c.LinkedDealIds, transaction.Id);

                    // Ajouter aussi chaque bien principal aux biens liés du contact
                    foreach (var bienId in transaction.BiensPrincipaux ?? [])
                    {
                        if (!string.IsNullOrEmpty(bienId))
                            contactUpdate = contactUpdate.AddToSet(c => c.LinkedPropertyIds, bienId);
                    }

                    await _contactsCollection.UpdateOneAsync(
                        c => c.Id == txContact.ContactId,
                        contactUpdate
                    );
                }
            }

            return transaction;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Error in CreateAsync: {ex.Message}");
            Console.WriteLine($"   InnerException: {ex.InnerException?.Message}");
            Console.WriteLine($"   Stack: {ex.StackTrace}");
            throw;
        }
    }

    public override async Task<Transaction?> UpdateAsync(string id, Transaction transaction)
    {
        transaction.UpdatedAt = DateTime.UtcNow;
        var result = await _collection.ReplaceOneAsync(t => t.Id == id && !t.Supprime, transaction);
        return result.ModifiedCount > 0 ? transaction : null;
    }

    public override async Task<bool> DeleteAsync(string id)
    {
        var update = Builders<Transaction>.Update.Set(t => t.Supprime, true).Set(t => t.UpdatedAt, DateTime.UtcNow);
        var result = await _collection.UpdateOneAsync(t => t.Id == id, update);
        return result.ModifiedCount > 0;
    }
}
