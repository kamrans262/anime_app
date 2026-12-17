import '../../../core/network/json_contract.dart';

final class Member {
  const Member({
    required this.id,
    required this.name,
    required this.email,
    required this.emailVerified,
  });
  final int id;
  final String name, email;
  final bool emailVerified;
  factory Member.fromJson(Json j) => Member(
    id: integer(j['id']),
    name: string(j['name']),
    email: string(j['email']),
    emailVerified: boolean(j['email_verified']),
  );
}

final class MemberSession {
  MemberSession({
    required this.token,
    required this.expiresAt,
    required this.member,
    Object? scope,
  }) : scope = scope ?? Object() {
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(token)) {
      throw const FormatException('Invalid session token.');
    }
  }
  final String token;
  final DateTime expiresAt;
  final Member member;
  final Object scope;
  bool get expired => !expiresAt.isAfter(DateTime.now());
  MemberSession withMember(Member value) => MemberSession(
    token: token,
    expiresAt: expiresAt,
    member: value,
    scope: scope,
  );
  factory MemberSession.fromJson(Json j) {
    if (j['token_type'] != 'Bearer') {
      throw const FormatException('Unsupported session type.');
    }
    return MemberSession(
      token: string(j['token']),
      expiresAt: DateTime.parse(string(j['expires_at'])),
      member: Member.fromJson(object(j['user'])),
    );
  }
}

final class SavedCredential {
  const SavedCredential(this.token, this.expiresAt);
  final String token;
  final DateTime expiresAt;
}
