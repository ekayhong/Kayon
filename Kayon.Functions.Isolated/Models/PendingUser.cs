using System;
using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Functions.Models
{
    public class PendingUser
    {
        [BsonId]
        [BsonRepresentation(BsonType.String)]
        public required string Id { get; set; }
        public required string Email { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
