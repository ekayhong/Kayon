# 📋 Guide: Créer une nouvelle migration MongoDB

## 📚 Vue d'ensemble
Les migrations sont exécutées **automatiquement au démarrage** et enregistrées dans l'historique pour éviter les doublons.

---

## 🔄 Processus (3 étapes)

### **Étape 1: Créer la classe IMigration**

Créer un fichier: `Services/Migrations/Migration_YYYYMMDD_Description.cs`

```csharp
using MongoDB.Driver;
using Kayon.Api.Models;
using Kayon.Api.Configurations;
using System.Diagnostics;

namespace Kayon.Api.Services.Migrations;

/// <summary>
/// Migration: [Votre description]
/// Date: YYYYMMDD
/// </summary>
public class Migration20260215AddNewField : IMigration
{
    public string Name => "20260215_AddNewField";
    public string Description => "Add new field to User collection";

    private readonly IMongoCollection<User> _users;
    private readonly IMigrationHistoryService _historyService;
    private readonly ILogger<Migration20260215AddNewField> _logger;

    public Migration20260215AddNewField(
        IMongoDatabase database,
        IMigrationHistoryService historyService,
        ILogger<Migration20260215AddNewField> logger)
    {
        _users = database.GetCollection<User>(MongoDbSettings.Collections.Users);
        _historyService = historyService;
        _logger = logger;
    }

    public async Task ExecuteAsync()
    {
        var stopwatch = Stopwatch.StartNew();

        try
        {
            _logger.LogInformation("Executing migration...");

            // Votre logique de migration ici
            var update = Builders<User>.Update.Set(u => u.PhoneNumber, null);
            var result = await _users.UpdateManyAsync(
                Builders<User>.Filter.Empty,
                update
            );

            stopwatch.Stop();

            _logger.LogInformation($"Migration completed: {result.ModifiedCount} items updated");
            await _historyService.RecordMigrationAsync(
                Name,
                stopwatch.ElapsedMilliseconds,
                (int)result.ModifiedCount,
                $"Updated {result.ModifiedCount} users"
            );
        }
        catch (Exception ex)
        {
            stopwatch.Stop();
            _logger.LogError($"Migration error: {ex.Message}");
            await _historyService.RecordMigrationErrorAsync(Name, stopwatch.ElapsedMilliseconds, ex.Message);
            throw;
        }
    }
}
```

---

### **Étape 2: Enregistrer dans Program.cs**

Dans `Program.cs`, ajouter:

```csharp
// Migrations
builder.Services.AddScoped<Migration20260215AddNewField>();
builder.Services.AddScoped<IMigration>(sp => sp.GetRequiredService<Migration20260215AddNewField>());
```

**C'est tout!** Le `MigrationRunner` découvrira automatiquement la nouvelle migration.

---

### **Étape 3: Tester**

1. Redémarrer l'application
2. Vérifier les logs pour:
   ```
   ▶️  Running migration: 20260215_AddNewField
   Description: Add new field to User collection
   ✅ Migration '20260215_AddNewField' completed in XXXms
   ```

3. Vérifier l'historique dans MongoDB:
   ```javascript
   db.migrationHistories.find().sort({ appliedAt: -1 })
   ```

---

## 📋 Naming convention

```
YYYYMMDD_PascalCaseDescription

Exemples:
✅ 20260203_MigrateUserToUserAgencies
✅ 20260215_AddPhoneNumberToUser
✅ 20260220_CreateIndexOnAgencyId
```

---

## 🛠️ Patterns courants

### **Pattern 1: Ajouter/Modifier un champ**
```csharp
var update = Builders<User>.Update.Set(u => u.NewField, value);
var result = await _users.UpdateManyAsync(filter, update);
```

### **Pattern 2: Renommer un champ**
```csharp
var result = await _users.UpdateManyAsync(
    Builders<User>.Filter.Empty,
    Builders<User>.Update.Rename("oldField", "newField")
);
```

### **Pattern 3: Créer des indices**
```csharp
var indexModel = new CreateIndexModel<User>(
    Builders<User>.IndexKeys.Ascending(u => u.Email),
    new CreateIndexOptions { Unique = true }
);
await _users.Indexes.CreateOneAsync(indexModel);
```

### **Pattern 4: Supprimer des documents**
```csharp
var result = await _collection.DeleteManyAsync(filter);
```

---

## ✅ Avantages du système

✅ **Idempotent**: Sûr de relancer l'app  
✅ **Automatique**: Découverte et exécution auto  
✅ **Historisé**: Trace complète de chaque migration  
✅ **Ordonné**: Exécution par nom (YYYYMMDD)  
✅ **Extensible**: Ajouter une migration = 2 étapes  
✅ **Sécurisé**: Rollback enregistré en cas d'erreur  

---

## ⚠️ Bonnes pratiques

1. **Testez en local** avant de déployer
2. **Sauvegardez les données** avant une migration critique
3. **Utilisez des transactions** si possible (Replica Set)
4. **Enregistrez tout** (logs, historique)
5. **Rendez idempotente** la migration (peut relancer plusieurs fois)
6. **Vérifiez les indices** pour performance

---

## 🔍 Déboguer une migration

Vérifier l'historique:
```javascript
// Toutes les migrations
db.migrationHistories.find()

// Les erreurs
db.migrationHistories.find({ status: "Error" })

// Durée d'exécution
db.migrationHistories.find().sort({ durationMs: -1 })
```

Rejouer une migration (supprimer l'historique):
```javascript
db.migrationHistories.deleteOne({ name: "20260215_AddNewField" })
// Redémarrer l'app
```
