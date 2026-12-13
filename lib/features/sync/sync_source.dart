import 'package:dio/dio.dart';
import 'package:mc_api/mc_api.dart';

/// The part of /api/v1 the sync engine uses. Behind an interface so tests
/// can script the server.
abstract interface class SyncSource {
  Future<SyncPage> sync(String? since, {int limit = 500});
  Future<List<Conversation>> conversations();

  /// At most 200 ids per call; unknown ids are left out.
  Future<List<Message>> messagesByIds(List<String> ids);
  Future<MessagePage> latestMessages(String conversationId, {int limit = 50});

  /// Every contact (paged in key order by the caller).
  Future<ContactList> contacts({String? after, int limit = 1000});

  /// One contact; null when the server does not know it (404).
  Future<Contact?> contact(String publicKey);

  /// Blocked sender names and contacts.
  Future<Blocklist> blocklist();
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

  @override
  Future<ContactList> contacts({String? after, int limit = 1000}) async =>
      (await api.getContactsApi().listContacts(after: after, limit: limit)).data!;

  @override
  Future<Contact?> contact(String publicKey) async {
    try {
      return (await api.getContactsApi().getContact(publicKey: publicKey)).data!.contact;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 && e.response?.data is Map) return null;
      rethrow;
    }
  }

  @override
  Future<Blocklist> blocklist() async => (await api.getContactsApi().getBlocklist()).data!;
}

/// The writes and extra reads of a conversation view. Behind an interface so
/// tests can script the server. [radio]: the X-MC-Radio header (the radio
/// the local data belongs to); the server answers 409 radio_changed when it
/// now drives another one.
abstract interface class WriteSource {
  Future<Message> send(String conversationId, String text, String clientId, String? radio);
  Future<Message> resend(String messageId, String clientId, String? radio);
  Future<Conversation> markRead(String conversationId, String messageId, String? radio);
  Future<Conversation> markReadAt(String conversationId, int ts, String? radio);
  Future<MessagePage> olderMessages(String conversationId, String before, {int limit = 50});
  Future<RadioLimits> limits();
}

class RemoteWriteSource implements WriteSource {
  RemoteWriteSource(this.api);
  final McApi api;

  @override
  Future<Message> send(String conversationId, String text, String clientId, String? radio) async =>
      (await api.getConversationsApi().sendMessage(
        conversationId: conversationId,
        sendRequest: SendRequest(text: text, clientId: clientId),
        xMCRadio: radio,
      ))
          .data!
          .message;

  @override
  Future<Message> resend(String messageId, String clientId, String? radio) async =>
      (await api.getConversationsApi().resendMessage(
        messageId: messageId,
        resendRequest: ResendRequest(clientId: clientId),
        xMCRadio: radio,
      ))
          .data!
          .message;

  @override
  Future<Conversation> markRead(String conversationId, String messageId, String? radio) async =>
      (await api.getConversationsApi().markConversationRead(
        conversationId: conversationId,
        readRequest: ReadRequest(messageId: messageId),
        xMCRadio: radio,
      ))
          .data!
          .conversation;

  @override
  Future<Conversation> markReadAt(String conversationId, int ts, String? radio) async =>
      (await api.getConversationsApi().markConversationRead(
        conversationId: conversationId,
        readRequest: ReadRequest(ts: ts),
        xMCRadio: radio,
      ))
          .data!
          .conversation;

  @override
  Future<MessagePage> olderMessages(String conversationId, String before, {int limit = 50}) async =>
      (await api.getConversationsApi().listConversationMessages(
        conversationId: conversationId,
        before: before,
        limit: limit,
      ))
          .data!;

  @override
  Future<RadioLimits> limits() async => (await api.getDeviceApi().getDevice()).data!.device.limits;
}
