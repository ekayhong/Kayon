# Guide de Validation - DioService & ValidationService

## 📋 Vue d'ensemble

Ce guide couvre les validations améliorées implementées dans le DioService et ValidationService pour sécuriser votre application.

---

## 🔐 DioService - Validations HTTP

### 1. Validation des Requêtes

#### ✅ Validation du chemin (Path)
```dart
// Automatique pour tous les appels
void _validateRequestPath(String path) {
  if (path.isEmpty) {
    throw ValidationException(message: 'Request path cannot be empty');
  }
  if (path.contains('..')) {
    throw ValidationException(message: 'Invalid path traversal detected');
  }
}
```

**Cas d'usage** :
```dart
// ❌ Jettera une exception
await dioService.get('');  // Path vide

// ❌ Bloquera path traversal attack
await dioService.get('../../admin/users');  // Contient '..'

// ✅ OK
await dioService.get('/api/users');
```

#### ✅ Validation des Query Parameters
```dart
void _validateQueryParameters(Map<String, dynamic> params) {
  for (final key in params.keys) {
    if (key.isEmpty) {
      throw ValidationException(message: 'Query parameter key cannot be empty');
    }
    final value = params[key];
    if (value == null) {
      throw ValidationException(
        message: 'Query parameter "$key" cannot be null',
      );
    }
  }
}
```

**Cas d'usage** :
```dart
// ✅ OK
await dioService.get('/api/users', queryParameters: {
  'page': 1,
  'limit': 20,
});

// ❌ Exception - clé vide
await dioService.get('/api/users', queryParameters: {
  '': 'value',
});

// ❌ Exception - valeur null
await dioService.get('/api/users', queryParameters: {
  'page': null,
});
```

#### ✅ Validation des données POST/PUT
```dart
void _validateRequestData(dynamic data) {
  if (data is Map) {
    for (final key in (data as Map).keys) {
      if (key is! String || (key as String).isEmpty) {
        throw ValidationException(message: 'Request data keys must be non-empty strings');
      }
    }
  } else if (data is! String && data is! List) {
    throw ValidationException(
      message: 'Request data must be a Map, String, or List, got ${data.runtimeType}',
    );
  }
}
```

**Cas d'usage** :
```dart
// ✅ OK - Map
await dioService.post('/api/users', data: {
  'name': 'John',
  'email': 'john@example.com',
});

// ✅ OK - List
await dioService.post('/api/users', data: [1, 2, 3]);

// ❌ Exception - clé vide
await dioService.post('/api/users', data: {
  '': 'value',
});

// ❌ Exception - type invalide
await dioService.post('/api/users', data: UserModel());  // Objet non sérialisable
```

### 2. Validation des Réponses

#### ✅ Validation complète
```dart
Map<String, dynamic> _validateResponse(Response response) {
  // 1. Vérification du status code
  if (response.statusCode == null) {
    throw ValidationException(message: 'Response status code is null');
  }

  // 2. Gestion des erreurs HTTP
  if (response.statusCode! >= 400) {
    if (response.statusCode == 401) {
      throw AuthenticationException(message: 'Unauthorized');
    } else if (response.statusCode! >= 500) {
      throw ApiException(message: 'Server error', statusCode: response.statusCode);
    } else {
      throw ApiException(message: 'HTTP error', statusCode: response.statusCode);
    }
  }

  // 3. Vérification que data n'est pas null
  if (response.data == null) {
    throw ValidationException(message: 'Response data is null');
  }

  // 4. Vérification du type
  if (response.data is! Map) {
    throw ValidationException(
      message: 'Response data is not a Map, got ${response.data.runtimeType}',
    );
  }

  return response.data as Map<String, dynamic>;
}
```

**Cas d'usage** :
```dart
try {
  final data = await dioService.get('/api/users/1');
  print(data);  // Map<String, dynamic>
} on AuthenticationException catch (e) {
  // Gestion erreur 401
  print('Session expired: ${e.message}');
} on ApiException catch (e) {
  // Gestion erreur API générale
  print('API Error: ${e.message} (${e.statusCode})');
} on ValidationException catch (e) {
  // Gestion erreur validation
  print('Validation error: ${e.message}');
} on NetworkException catch (e) {
  // Gestion erreur réseau
  print('Network error: ${e.message}');
}
```

### 3. Token Refresh avec Validation

```dart
Future<void> _refreshToken() async {
  // 1. Vérification du refresh token
  final refreshToken = await TokenService.getRefreshToken();
  if (refreshToken == null || refreshToken.isEmpty) {
    throw AuthenticationException(message: 'No refresh token available');
  }

  try {
    final response = await _dio.post('/api/auth/refresh', ...);

    // 2. Validation de la réponse
    final data = _validateResponse(response);

    // 3. Extraction et validation des tokens
    final tokenData = data['data'];
    if (tokenData == null || tokenData is! Map) {
      throw ValidationException(message: 'Invalid token response format');
    }

    final newAccessToken = tokenData['accessToken'];
    if (newAccessToken == null || (newAccessToken as String).isEmpty) {
      throw ValidationException(message: 'Access token is empty');
    }

    // 4. Sauvegarde sécurisée
    await TokenService.saveTokens(
      accessToken: newAccessToken,
      refreshToken: tokenData['refreshToken'],
    );
  } catch (e) {
    // Gestion d'erreur spécifique
    rethrow;
  }
}
```

---

## ✅ ValidationService - Validations métier

### 1. Validation Email

```dart
// ✅ RFC 5322 compliant
String? error = ValidationService.validateEmail('user@example.com');
// null - valide

error = ValidationService.validateEmail('');
// 'Email is required'

error = ValidationService.validateEmail('invalid-email');
// 'Please enter a valid email address'

error = ValidationService.validateEmail('a' * 260 + '@example.com');
// 'Email must not exceed 254 characters'
```

### 2. Validation Password

```dart
// Mode normal (8+ caractères)
String? error = ValidationService.validatePassword('MyPassword123');
// null - valide

error = ValidationService.validatePassword('short');
// 'Password must be at least 8 characters'

// Mode strict (majuscule, minuscule, chiffre, caractère spécial)
error = ValidationService.validatePassword('weak', strict: true);
// 'Password must contain an uppercase letter'

error = ValidationService.validatePassword('WeakPass', strict: true);
// 'Password must contain a number'

error = ValidationService.validatePassword('WeakPass123', strict: true);
// 'Password must contain a special character'

// ✅ Mode strict réussi
error = ValidationService.validatePassword('SecureP@ss123', strict: true);
// null
```

### 3. Validation Phone

```dart
String? error = ValidationService.validatePhone('+1 (555) 123-4567');
// null - valide

error = ValidationService.validatePhone('555');
// 'Phone number must be between 10 and 15 digits'

error = ValidationService.validatePhone('invalid');
// 'Please enter a valid phone number'
```

### 4. Validation Nombres

```dart
// Entier
String? error = ValidationService.validateNumber('42', min: 0, max: 100);
// null - valide

error = ValidationService.validateNumber('-5', min: 0, max: 100);
// 'Number must be at least 0'

// Décimal (prices)
error = ValidationService.validateDouble('99.99', min: 0, max: 1000);
// null - valide

error = ValidationService.validateDouble('2000', min: 0, max: 1000);
// 'Value must not exceed 1000'
```

### 5. Validation Longueur Texte

```dart
String? error = ValidationService.validateLength(
  'Hello',
  minLength: 2,
  maxLength: 10,
  fieldName: 'Name',
);
// null - valide

error = ValidationService.validateLength(
  'a',
  minLength: 2,
  maxLength: 10,
  fieldName: 'Name',
);
// 'Name must be at least 2 characters'
```

### 6. Validation URL

```dart
String? error = ValidationService.validateUrl('https://example.com');
// null - valide

error = ValidationService.validateUrl('not-a-url');
// 'Please enter a valid URL'
```

### 7. Validation Carte Bancaire (Luhn)

```dart
String? error = ValidationService.validateCreditCard('4532015112830366');
// null - valide (numéro réel valide)

error = ValidationService.validateCreditCard('1234567890123456');
// 'Invalid card number' (Luhn check échoue)
```

### 8. Validation Date

```dart
String? error = ValidationService.validateDate(
  DateTime.now(),
  minDate: DateTime.now().subtract(Duration(days: 30)),
  maxDate: DateTime.now(),
);
// null - valide

final futureDate = DateTime.now().add(Duration(days: 5));
error = ValidationService.validateDate(
  futureDate,
  maxDate: DateTime.now(),
);
// 'Date must be before 2026-02-01'
```

### 9. Protection contre l'injection SQL

```dart
// ✅ Sanitation
String input = "User's name";
String safe = ValidationService.sanitize(input);
// "User&#x27;s name"

// ✅ Détection
bool suspicious = ValidationService.isSuspiciousInput(
  "John'; DROP TABLE users; --"
);
// true

suspicious = ValidationService.isSuspiciousInput(
  "John Doe"
);
// false
```

---

## 🎯 Exemples d'intégration

### Exemple 1 : Formulaire de connexion

```dart
class LoginForm extends StatefulWidget {
  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // ✅ Email avec validation
          TextFormField(
            controller: _emailController,
            validator: (value) => ValidationService.validateEmail(value),
            decoration: InputDecoration(
              labelText: 'Email',
              errorText: null,
            ),
          ),
          SizedBox(height: 16),
          
          // ✅ Password avec validation stricte
          TextFormField(
            controller: _passwordController,
            validator: (value) => ValidationService.validatePassword(
              value,
              strict: true,
            ),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Min 8 chars: A-Z, a-z, 0-9, special',
              errorText: null,
            ),
            obscureText: true,
          ),
          SizedBox(height: 24),
          
          // ✅ Bouton Login avec gestion d'erreur
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                try {
                  final dioService = DioService();
                  final response = await dioService.post(
                    '/api/auth/login',
                    data: {
                      'email': _emailController.text.trim(),
                      'password': _passwordController.text,
                    },
                  );
                  
                  // ✅ Réponse validée automatiquement
                  print('Login successful: ${response['user']['name']}');
                } on AuthenticationException catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Auth failed: ${e.message}')),
                  );
                } on ValidationException catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Invalid data: ${e.message}')),
                  );
                } on NetworkException catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Network error: ${e.message}')),
                  );
                }
              }
            },
            child: Text('Login'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
```

### Exemple 2 : Création d'agence

```dart
Future<void> createAgency({
  required String name,
  required String email,
  required String phone,
  required String address,
}) async {
  try {
    // ✅ Validation côté client
    final nameError = ValidationService.validateRequired(name, 'Agency name');
    if (nameError != null) throw ValidationException(message: nameError);

    final emailError = ValidationService.validateEmail(email);
    if (emailError != null) throw ValidationException(message: emailError);

    final phoneError = ValidationService.validatePhone(phone);
    if (phoneError != null) throw ValidationException(message: phoneError);

    // ✅ Appel API avec validation serveur intégrée
    final dioService = DioService();
    final response = await dioService.post(
      '/api/agencies',
      data: {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
      },
    );

    // ✅ Réponse validée automatiquement
    return response['data']['agency'];
  } on ValidationException catch (e) {
    throw AppError.validation(e.message);
  } on ApiException catch (e) {
    throw AppError.server(e.message);
  } on NetworkException catch (e) {
    throw AppError.network(e.message);
  }
}
```

---

## 📊 Résumé des validations

| Type | Validation | Sécurité |
|------|-----------|----------|
| **Email** | RFC 5322 + longueur max | ✅ |
| **Password** | 8+ chars + mode strict | ✅✅ |
| **Phone** | Format international | ✅ |
| **URL** | Format RFC valide | ✅ |
| **Numbers** | Type + plages min/max | ✅ |
| **Carte** | Luhn algorithm | ✅✅ |
| **Path** | Pas de traversal | ✅✅ |
| **Query Params** | Pas de null | ✅ |
| **Response Data** | Type checking + null safety | ✅✅ |
| **SQL Injection** | Détection + sanitization | ✅✅ |

---

## 🚀 Bonnes pratiques

1. **Toujours valider côté client ET serveur**
2. **Utiliser mode strict pour passwords sensibles**
3. **Sanitizer les entrées utilisateur** avant sauvegarde
4. **Logger les tentatives suspectes**
5. **Capturer les exceptions spécifiques** en ordre (AuthenticationException → ApiException → Exception)
6. **Ne jamais afficher d'erreurs techniques** aux utilisateurs
7. **Utiliser HTTPS** en production
8. **Rotationner les tokens** régulièrement
