using System;
using System.Threading.Tasks;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Logging;
using MongoDB.Driver;
using Kayon.Functions.Models;

namespace Kayon.Functions
{
    public class PurgePendingUsersFunction
    {
        private readonly IMongoCollection<PendingUser> _pendingUsers;
        private readonly ILogger _logger;
        private readonly int _maxAgeHours;

        public PurgePendingUsersFunction(ILoggerFactory loggerFactory)
        {
            _logger = loggerFactory.CreateLogger<PurgePendingUsersFunction>();
            var mongoConn = Environment.GetEnvironmentVariable("MongoDb__ConnectionString");
            var dbName = Environment.GetEnvironmentVariable("MongoDb__DatabaseName");
            _maxAgeHours = int.TryParse(Environment.GetEnvironmentVariable("PendingUser__MaxAgeHours"), out var h) ? h : 24;
            var client = new MongoClient(mongoConn);
            var db = client.GetDatabase(dbName);
            _pendingUsers = db.GetCollection<PendingUser>("pendingUsers");
        }

        [Function("PurgePendingUsersFunction")]
        public async Task Run([TimerTrigger("0 0 3 * * *")] TimerInfo myTimer)
        {
            var threshold = DateTime.UtcNow.AddHours(-_maxAgeHours);
            var filter = Builders<PendingUser>.Filter.Lt(u => u.CreatedAt, threshold);
            var result = await _pendingUsers.DeleteManyAsync(filter);
            _logger.LogInformation($"PurgePendingUsersFunction: {result.DeletedCount} pending users supprimés (avant {threshold:yyyy-MM-dd HH:mm})");
        }
    }
}