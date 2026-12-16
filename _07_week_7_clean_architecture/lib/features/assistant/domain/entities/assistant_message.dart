/// Satu bubble percakapan antara pengguna dan asisten AI.
///
/// Murni Dart: tidak ada import Flutter maupun Dio, sesuai dependency rule.
enum MessageRole { user, assistant }

class AssistantMessage {
  const AssistantMessage({required this.role, required this.text});

  final MessageRole role;
  final String text;
}
