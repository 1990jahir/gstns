/// Model representing company & invoice profile settings synced with GSTSOF backend.
class ProfileSettingsModel {
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String companyName;
  final String gstin;
  final String pan;

  const ProfileSettingsModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.companyName,
    required this.gstin,
    required this.pan,
  });
}
