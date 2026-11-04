enum SocialProvider { google, facebook }

class AuthenticatedUser {
  const AuthenticatedUser({
    required this.id,
    required this.email,
    required this.pseudo,
    required this.roles,
  });

  final String id;
  final String email;
  final String pseudo;
  final List<String> roles;
}

class PendingLoginChallenge {
  const PendingLoginChallenge({
    required this.challengeId,
    required this.emailMasked,
  });

  final String challengeId;
  final String emailMasked;
}

class AuthFlowResult {
  const AuthFlowResult.authenticated(AuthenticatedUser authenticatedUser)
    : user = authenticatedUser,
      challenge = null,
      pendingEmail = null,
      cancelled = false;

  const AuthFlowResult.challenge(PendingLoginChallenge loginChallenge)
    : user = null,
      challenge = loginChallenge,
      pendingEmail = null,
      cancelled = false;

  const AuthFlowResult.verificationRequired(String email)
    : user = null,
      challenge = null,
      pendingEmail = email,
      cancelled = false;

  const AuthFlowResult.cancelled()
    : user = null,
      challenge = null,
      pendingEmail = null,
      cancelled = true;

  final AuthenticatedUser? user;
  final PendingLoginChallenge? challenge;
  final String? pendingEmail;
  final bool cancelled;
}

class SignupDraft {
  const SignupDraft({
    this.pseudo = '',
    this.email = '',
    this.password = '',
    this.phone = '',
    this.codeSentMessage = false,
  });

  final String pseudo;
  final String email;
  final String password;
  final String phone;
  final bool codeSentMessage;
}

class AuthSessionState {
  const AuthSessionState({
    this.isLoading = false,
    this.user,
    this.errorMessage,
    this.pendingEmail,
    this.pendingChallenge,
  });

  final bool isLoading;
  final AuthenticatedUser? user;
  final String? errorMessage;
  final String? pendingEmail;
  final PendingLoginChallenge? pendingChallenge;

  bool get isAuthenticated => user != null;

  AuthSessionState copyWith({
    bool? isLoading,
    AuthenticatedUser? user,
    String? errorMessage,
    String? pendingEmail,
    PendingLoginChallenge? pendingChallenge,
  }) => AuthSessionState(
    isLoading: isLoading ?? this.isLoading,
    user: user ?? this.user,
    errorMessage: errorMessage ?? this.errorMessage,
    pendingEmail: pendingEmail ?? this.pendingEmail,
    pendingChallenge: pendingChallenge ?? this.pendingChallenge,
  );
}
