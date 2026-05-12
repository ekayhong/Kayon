import '../services/dio_service.dart';
import '../services/validation_service.dart';

/// Exemple 1: Repository pour la gestion des agences
abstract class AgencyRepository {
  Future<Map<String, dynamic>> getAgencies({int page = 1, int limit = 20});
  Future<Map<String, dynamic>> getAgencyById(String id);
  Future<Map<String, dynamic>> createAgency(AgencyCreateRequest request);
  Future<Map<String, dynamic>> updateAgency(
    String id,
    AgencyUpdateRequest request,
  );
  Future<void> deleteAgency(String id);
}

class AgencyRepositoryImpl implements AgencyRepository {
  final DioService _dioService;

  AgencyRepositoryImpl({required DioService dioService})
    : _dioService = dioService;

  @override
  Future<Map<String, dynamic>> getAgencies({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      // ✅ Validation des paramètres
      assert(page > 0, 'Page must be greater than 0');
      assert(limit > 0 && limit <= 100, 'Limit must be between 1 and 100');

      // ✅ Appel API avec validation automatique
      final response = await _dioService.client.get(
        '/api/agencies',
        queryParameters: {'page': page, 'limit': limit},
      );

      // ✅ Réponse déjà validée par DioService
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getAgencyById(String id) async {
    try {
      // ✅ Validation de l'ID
      if (id.isEmpty) {
        throw ValidationException(message: 'Agency ID cannot be empty');
      }

      // ✅ Appel API
      final response = await _dioService.client.get('/api/agencies/$id');

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> createAgency(AgencyCreateRequest request) async {
    try {
      // ✅ Validation du request
      request.validate();

      // ✅ Appel API avec données validées
      final response = await _dioService.client.post(
        '/api/agencies',
        data: request.toJson(),
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> updateAgency(
    String id,
    AgencyUpdateRequest request,
  ) async {
    try {
      // ✅ Validation de l'ID
      if (id.isEmpty) {
        throw ValidationException(message: 'Agency ID cannot be empty');
      }

      // ✅ Validation du request
      request.validate();

      // ✅ Appel API
      final response = await _dioService.client.put(
        '/api/agencies/$id',
        data: request.toJson(),
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteAgency(String id) async {
    try {
      // ✅ Validation de l'ID
      if (id.isEmpty) {
        throw ValidationException(message: 'Agency ID cannot be empty');
      }

      // ✅ Appel API
      await _dioService.client.delete('/api/agencies/$id');
    } catch (e) {
      rethrow;
    }
  }
}

// ✅ Modèles de request avec validation
class AgencyCreateRequest {
  final String name;
  final String email;
  final String phone;
  final String address;
  final String? website;
  final String? description;

  AgencyCreateRequest({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.website,
    this.description,
  });

  /// ✅ Validation locale
  void validate() {
    // Validation name
    final nameError = ValidationService.validateLength(
      name,
      3,
      100,
      'Agency name',
    );
    if (nameError != null) throw ValidationException(message: nameError);

    // Validation email
    final emailError = ValidationService.validateEmail(email);
    if (emailError != null) throw ValidationException(message: emailError);

    // Validation phone
    final phoneError = ValidationService.validatePhone(phone);
    if (phoneError != null) throw ValidationException(message: phoneError);

    // Validation address
    final addressError = ValidationService.validateLength(
      address,
      5,
      200,
      'Address',
    );
    if (addressError != null) throw ValidationException(message: addressError);

    // Validation website (optionnel)
    if (website != null && website!.isNotEmpty) {
      final urlError = ValidationService.validateUrl(website!);
      if (urlError != null) throw ValidationException(message: urlError);
    }

    // Validation description (optionnel)
    if (description != null && description!.isNotEmpty) {
      if (description!.length > 500) {
        throw ValidationException(
          message: 'Description must not exceed 500 characters',
        );
      }
    }
  }

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'email': email.trim(),
    'phone': phone.trim(),
    'address': address.trim(),
    if (website != null && website!.isNotEmpty) 'website': website!.trim(),
    if (description != null && description!.isNotEmpty)
      'description': description!.trim(),
  };
}

class AgencyUpdateRequest {
  final String? name;
  final String? email;
  final String? phone;
  final String? address;
  final String? website;
  final String? description;

  AgencyUpdateRequest({
    this.name,
    this.email,
    this.phone,
    this.address,
    this.website,
    this.description,
  });

  /// ✅ Validation locale
  void validate() {
    // Au moins un champ doit être fourni
    if (name == null &&
        email == null &&
        phone == null &&
        address == null &&
        website == null &&
        description == null) {
      throw ValidationException(
        message: 'At least one field must be provided for update',
      );
    }

    // Validation name (si fourni)
    if (name != null) {
      final nameError = ValidationService.validateLength(
        name!,
        3,
        100,
        'Agency name',
      );
      if (nameError != null) throw ValidationException(message: nameError);
    }

    // Validation email (si fourni)
    if (email != null) {
      final emailError = ValidationService.validateEmail(email!);
      if (emailError != null) throw ValidationException(message: emailError);
    }

    // Validation phone (si fourni)
    if (phone != null) {
      final phoneError = ValidationService.validatePhone(phone!);
      if (phoneError != null) throw ValidationException(message: phoneError);
    }

    // Validation address (si fourni)
    if (address != null) {
      final addressError = ValidationService.validateLength(
        address!,
        5,
        200,
        'Address',
      );
      if (addressError != null) {
        throw ValidationException(message: addressError);
      }
    }

    // Validation website (si fourni)
    if (website != null && website!.isNotEmpty) {
      final urlError = ValidationService.validateUrl(website!);
      if (urlError != null) throw ValidationException(message: urlError);
    }

    // Validation description (si fourni)
    if (description != null && description!.isNotEmpty) {
      if (description!.length > 500) {
        throw ValidationException(
          message: 'Description must not exceed 500 characters',
        );
      }
    }
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (name != null) json['name'] = name!.trim();
    if (email != null) json['email'] = email!.trim();
    if (phone != null) json['phone'] = phone!.trim();
    if (address != null) json['address'] = address!.trim();
    if (website != null && website!.isNotEmpty) {
      json['website'] = website!.trim();
    }
    if (description != null && description!.isNotEmpty) {
      json['description'] = description!.trim();
    }
    return json;
  }
}

/// Exemple 2: Repository pour l'authentification
abstract class AuthRepository {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<Map<String, dynamic>> signup(SignupRequest request);
  Future<void> logout();
}

class AuthRepositoryImpl implements AuthRepository {
  final DioService _dioService;

  AuthRepositoryImpl({required DioService dioService})
    : _dioService = dioService;

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // ✅ Validation des paramètres
      final emailError = ValidationService.validateEmail(email);
      if (emailError != null) throw ValidationException(message: emailError);

      final passwordError = ValidationService.validatePassword(password);
      if (passwordError != null) {
        throw ValidationException(message: passwordError);
      }

      // ✅ Appel API
      final response = await _dioService.client.post(
        '/api/auth/login',
        data: {'email': email.trim(), 'password': password},
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> signup(SignupRequest request) async {
    try {
      request.validate();
      
      final response = await _dioService.client.post(
        '/api/auth/signup',
        data: request.toJson(),
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioService.client.post('/api/auth/logout');
      await _dioService.clearTokens();
    } catch (e) {
      rethrow;
    }
  }
}

class SignupRequest {
  final String email;
  final String password;
  final String firstName;
  final String lastName;

  SignupRequest({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
  });

  void validate() {
    final emailError = ValidationService.validateEmail(email);
    if (emailError != null) throw ValidationException(message: emailError);

    final passwordError = ValidationService.validatePassword(password, strict: true);
    if (passwordError != null) throw ValidationException(message: passwordError);

    final firstNameError = ValidationService.validateLength(firstName, 2, 50, 'First name');
    if (firstNameError != null) throw ValidationException(message: firstNameError);

    final lastNameError = ValidationService.validateLength(lastName, 2, 50, 'Last name');
    if (lastNameError != null) throw ValidationException(message: lastNameError);
  }

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'password': password,
    'firstName': firstName.trim(),
    'lastName': lastName.trim(),
  };
}

class ValidationException implements Exception {
  final String message;
  ValidationException({required this.message});
  
  @override
  String toString() => 'ValidationException: $message';
}