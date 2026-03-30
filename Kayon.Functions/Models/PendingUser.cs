using System;
using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Functions.Models
{
    public class PendingUser
    {
        [BsonId]
        [BsonRepresentation(BsonType.String)]
        public string Id { get; set; }
        public string Email { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}