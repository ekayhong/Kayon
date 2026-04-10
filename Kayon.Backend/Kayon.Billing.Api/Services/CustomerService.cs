using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Models;
using MongoDB.Driver;

namespace Kayon.Billing.Api.Services;

public class CustomerService
{
    private readonly IMongoCollection<Customer> _collection;

    public CustomerService(IMongoDatabase database)
    {
        _collection = database.GetCollection<Customer>("billing_customers");
    }

    public async Task<Customer?> GetByIdAsync(string id)
        => await _collection.Find(customer => customer.Id == id).FirstOrDefaultAsync();

    public async Task<Customer?> GetByExternalUserAsync(string tenantId, string externalUserId)
        => await _collection.Find(customer => customer.TenantId == tenantId && customer.ExternalUserId == externalUserId)
            .FirstOrDefaultAsync();

    public async Task<Customer> CreateAsync(CreateCustomerRequest request, string? providerCustomerId)
    {
        var customer = new Customer
        {
            TenantId = request.TenantId.Trim(),
            ExternalUserId = request.ExternalUserId.Trim(),
            Email = request.Email.Trim(),
            ProviderCustomerId = providerCustomerId ?? string.Empty,
            CreatedAtUtc = DateTime.UtcNow
        };

        await _collection.InsertOneAsync(customer);
        return customer;
    }
}
