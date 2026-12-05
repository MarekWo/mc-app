import 'package:mc_api/mc_api.dart';

/// The part of /api/v1 the sync engine uses. Behind an interface so tests
/// can script the server.
abstract interface class SyncSource {
  Future<SyncPage> sync(String? since, {int limit = 500});
  Future<List<Conversation>> conversations();

  /// At most 200 ids per call; unknown ids are left out.
  Future<List<Message>> messagesByIds(List<String> ids);
  Future<MessagePage> latestMessages(String conversationId, {int limit = 50});
}

class RemoteSyncSource implements SyncSource {
  RemoteSyncSource(this.api);
  final McApi api;

  @override
  Future<SyncPage> sync(String? since, {int limit = 500}) async =>
      (await api.getSyncApi().getSync(since: since, limit: limit)).data!;

  @override
  Future<List<Conversation>> conversations() async =>
      (await api.getConversationsApi().listConversations()).data!.conversations;

  @override
  Future<List<Message>> messagesByIds(List<String> ids) async =>
      (await api.getConversationsApi().getMessagesByIds(ids: ids.join(',')))
          .data!
          .messages;

  @override
  Future<MessagePage> latestMessages(String conversationId, {int limit = 50}) async =>
      (await api
              .getConversationsApi()
              .listConversationMessages(conversationId: conversationId, limit: limit))
          .data!;
}
