import '../../session/domain/auth_models.dart';
import 'profile_models.dart';

abstract interface class ProfileRepository {
  Future<UserResponse> getCurrentUser();

  Future<CustomerProfileResponse> getCustomerProfile();

  Future<UserResponse> updateUserProfile(UpdateUserProfileRequest request);

  Future<CustomerProfileResponse> updateCustomerProfile(
    UpdateCustomerProfileRequest request,
  );
}
