using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Models;
using MongoDB.Driver;

namespace Kayon.Billing.Api.Services;

public class PaymentService
{
    private readonly IMongoCollection<Payment> _collection;

    public PaymentService(IMongoDatabase database)
    {
        _collection = database.GetCollection<Payment>("billing_payments");
    }

    public async Task<Payment?> GetByIdAsync(string id)
        => await _collection.Find(payment => payment.Id == id).FirstOrDefaultAsync();

    public async Task<Payment?> GetByProviderIdAsync(string providerPaymentIntentId)
        => await _collection.Find(payment => payment.ProviderPaymentIntentId == providerPaymentIntentId)
            .FirstOrDefaultAsync();

    public async Task<Payment> CreateAsync(CreatePaymentIntentRequest request, string providerPaymentIntentId)
    {
        var payment = new Payment
        {
            CustomerId = request.CustomerId,
            AmountMinor = request.AmountMinor,
            Currency = request.Currency.Trim().ToUpperInvariant(),
            Status = PaymentStatus.Pending,
            ProviderPaymentIntentId = providerPaymentIntentId,
            CreatedAtUtc = DateTime.UtcNow,
            UpdatedAtUtc = DateTime.UtcNow
        };

        await _collection.InsertOneAsync(payment);
        return payment;
    }

    public Task<Payment?> UpdateStatusByProviderIdAsync(string providerPaymentIntentId, PaymentStatus status)
    {
        var update = Builders<Payment>.Update
            .Set(payment => payment.Status, status)
            .Set(payment => payment.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Payment, Payment?>(
            payment => payment.ProviderPaymentIntentId == providerPaymentIntentId,
            update,
            new FindOneAndUpdateOptions<Payment, Payment?> { ReturnDocument = ReturnDocument.After });
    }
}
