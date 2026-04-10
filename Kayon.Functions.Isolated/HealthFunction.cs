using System;
using System.Net;
using System.Text.Json;
using System.Threading.Tasks;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Azure.Functions.Worker.Http;
using Microsoft.Extensions.Logging;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Functions.Isolated
{
    public class HealthFunction
    {
        private readonly ILogger<HealthFunction> _logger;

        public HealthFunction(ILogger<HealthFunction> logger)
        {
            _logger = logger;
        }

        [Function("HealthFunction")]
        public async Task<HttpResponseData> Run(
            [HttpTrigger(AuthorizationLevel.Function, "get", Route = "health")] HttpRequestData req)
        {
            var mongoConn = Environment.GetEnvironmentVariable("MongoDb__ConnectionString");
            var dbName = Environment.GetEnvironmentVariable("MongoDb__DatabaseName");

            if (string.IsNullOrWhiteSpace(mongoConn) || string.IsNullOrWhiteSpace(dbName))
            {
                _logger.LogWarning("Health check failed: MongoDB configuration is missing.");
                var badConfigResponse = req.CreateResponse(HttpStatusCode.ServiceUnavailable);
                await badConfigResponse.WriteStringAsync(JsonSerializer.Serialize(new
                {
                    status = "unhealthy",
                    service = "kayon-functions-purge",
                    reason = "MongoDb configuration missing",
                    timestampUtc = DateTime.UtcNow
                }));
                return badConfigResponse;
            }

            try
            {
                var client = new MongoClient(mongoConn);
                var db = client.GetDatabase(dbName);
                await db.RunCommandAsync<BsonDocument>(new BsonDocument("ping", 1));

                var okResponse = req.CreateResponse(HttpStatusCode.OK);
                await okResponse.WriteStringAsync(JsonSerializer.Serialize(new
                {
                    status = "healthy",
                    service = "kayon-functions-purge",
                    mongo = "ok",
                    timestampUtc = DateTime.UtcNow
                }));
                return okResponse;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Health check failed: MongoDB ping error.");
                var koResponse = req.CreateResponse(HttpStatusCode.ServiceUnavailable);
                await koResponse.WriteStringAsync(JsonSerializer.Serialize(new
                {
                    status = "unhealthy",
                    service = "kayon-functions-purge",
                    mongo = "error",
                    reason = ex.Message,
                    timestampUtc = DateTime.UtcNow
                }));
                return koResponse;
            }
        }
    }
}
