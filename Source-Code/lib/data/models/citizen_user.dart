/// Represents either a registered citizen or a guest session in Savevia.
class CitizenUser {
  const CitizenUser({
    required this.fullName,
    required this.contact,
    required this.isGuest,
  });

  const CitizenUser.guest()
      : fullName = 'Guest Citizen',
        contact = 'guest@savevia.local',
        isGuest = true;

  final String fullName;
  final String contact;
  final bool isGuest;
}
