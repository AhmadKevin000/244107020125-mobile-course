import '../../../../core/failures.dart';

/// Port domain untuk berbicara dengan model AI di cloud.
///
/// Implementasinya (Gemini REST API) berada di layer data; domain hanya
/// mengenal kontrak ini. Semua kegagalan sudah diterjemahkan menjadi
/// [Failure] yang ramah pengguna.
abstract interface class AssistantRepository {
  Future<({String? reply, Failure? failure})> ask(String question);
}
