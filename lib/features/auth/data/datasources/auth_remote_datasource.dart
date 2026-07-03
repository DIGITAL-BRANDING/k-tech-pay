import 'package:dio/dio.dart';
import '../../../../core/config/app_endpoints.dart';
import '../../../../core/error/error_handler.dart';
import '../../../../core/error/exceptions.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String identifier,
    required String password,
  });

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? referralCode,
  });

  Future<void> sendOtp({required String destination, required String purpose});

  Future<AuthResponseModel> verifyOtp({
    required String destination,
    required String otp,
    required String purpose,
  });

  Future<void> forgotPassword({required String email});

  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  });

  Future<UserModel> getProfile();

  Future<void> logout();

  Future<void> setPin({required String pin});

  Future<bool> verifyPin({required String pin});

  Future<void> changePin({required String oldPin, required String newPin});

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthResponseModel> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        AppEndpoints.login,
        data: {
          'identifier': identifier,
          'password': password,
        },
      );
      return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? referralCode,
  }) async {
    try {
      await _dio.post(
        AppEndpoints.register,
        data: {
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          if (referralCode != null && referralCode.isNotEmpty)
            'referral_code': referralCode,
        },
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> sendOtp({
    required String destination,
    required String purpose,
  }) async {
    try {
      await _dio.post(
        AppEndpoints.sendOtp,
        data: {'destination': destination, 'purpose': purpose},
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<AuthResponseModel> verifyOtp({
    required String destination,
    required String otp,
    required String purpose,
  }) async {
    try {
      final response = await _dio.post(
        AppEndpoints.verifyOtp,
        data: {
          'destination': destination,
          'otp': otp,
          'purpose': purpose,
        },
      );
      return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await _dio.post(AppEndpoints.forgotPassword, data: {'email': email});
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        AppEndpoints.resetPassword,
        data: {
          'email': email,
          'token': token,
          'password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await _dio.get(AppEndpoints.userProfile);
      final data = response.data['data'] ?? response.data;
      return UserModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post(AppEndpoints.logout);
    } on DioException catch (_) {
      // Ignore network errors on logout — local cleanup still proceeds
    }
  }

  @override
  Future<void> setPin({required String pin}) async {
    try {
      await _dio.post(AppEndpoints.setPin, data: {'pin': pin});
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<bool> verifyPin({required String pin}) async {
    try {
      final response = await _dio.post(
        AppEndpoints.verifyPin,
        data: {'pin': pin},
      );
      return response.data['status'] == true ||
          response.data['valid'] == true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 400 || e.response?.statusCode == 401) {
        return false;
      }
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    try {
      await _dio.post(
        AppEndpoints.changePin,
        data: {'old_pin': oldPin, 'new_pin': newPin},
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        AppEndpoints.changePassword,
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }
}
