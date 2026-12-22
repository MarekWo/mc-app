//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:mc_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:mc_api/src/model/analyzer_list.dart';
import 'package:mc_api/src/model/conversation_envelope.dart';
import 'package:mc_api/src/model/conversation_list.dart';
import 'package:mc_api/src/model/echo_list.dart';
import 'package:mc_api/src/model/error.dart';
import 'package:mc_api/src/model/message_envelope.dart';
import 'package:mc_api/src/model/message_list.dart';
import 'package:mc_api/src/model/message_page.dart';
import 'package:mc_api/src/model/read_request.dart';
import 'package:mc_api/src/model/resend_request.dart';
import 'package:mc_api/src/model/search_page.dart';
import 'package:mc_api/src/model/send_request.dart';

class ConversationsApi {

  final Dio _dio;

  const ConversationsApi(this._dio);

  /// One conversation
  /// 
  ///
  /// Parameters:
  /// * [conversationId] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ConversationEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ConversationEnvelope>> getConversation({ 
    required String conversationId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/conversations/{conversation_id}'.replaceAll('{' r'conversation_id' '}', Uri.encodeComponent(conversationId.toString()),);
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ConversationEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ConversationEnvelope, ConversationEnvelope>(rawData, 'ConversationEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ConversationEnvelope>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// One message
  /// 
  ///
  /// Parameters:
  /// * [messageId] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MessageEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MessageEnvelope>> getMessage({ 
    required String messageId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/messages/{message_id}'.replaceAll('{' r'message_id' '}', Uri.encodeComponent(messageId.toString()),);
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MessageEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<MessageEnvelope, MessageEnvelope>(rawData, 'MessageEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MessageEnvelope>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Messages by id (after a message.* event)
  /// 
  ///
  /// Parameters:
  /// * [ids] - Comma-separated cm:<n> / dm:<n>, at most 200; unknown ones are left out
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MessageList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MessageList>> getMessagesByIds({ 
    String? ids,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/messages';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (ids != null) r'ids': ids,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MessageList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<MessageList, MessageList>(rawData, 'MessageList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MessageList>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Packet analyzer links
  /// Enabled ones only: an analyzer switched off in the web UI is not listed. Owners learn of changes from analyzer.* events; viewers read it again when needed. Writes (revision 10, feature analyzers.write): POST /analyzers, PATCH and DELETE /analyzers/{analyzer_id}, PUT and DELETE /analyzers/default.
  ///
  /// Parameters:
  /// * [includeDisabled] - Revision 10, owners: the switched-off ones too (with is_disabled), for Settings > Analyzer. Ignored for viewers
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AnalyzerList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AnalyzerList>> listAnalyzers({ 
    bool? includeDisabled,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/analyzers';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (includeDisabled != null) r'include_disabled': includeDisabled,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AnalyzerList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<AnalyzerList, AnalyzerList>(rawData, 'AnalyzerList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AnalyzerList>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// A page of messages, oldest first
  /// Without before/after/at: the newest messages. Keyset-paged, stable while new messages arrive.
  ///
  /// Parameters:
  /// * [conversationId] 
  /// * [before] - A message id of this conversation: the messages just older than it
  /// * [after] - A message id of this conversation: the messages just newer than it (not with before)
  /// * [at] - Unix seconds: the first messages from then on, e.g. to open a day (not with before or after). Go on with after, and back with before
  /// * [limit] - Messages per page
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MessagePage] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MessagePage>> listConversationMessages({ 
    required String conversationId,
    String? before,
    String? after,
    int? at,
    int? limit = 50,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/conversations/{conversation_id}/messages'.replaceAll('{' r'conversation_id' '}', Uri.encodeComponent(conversationId.toString()),);
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (before != null) r'before': before,
      if (after != null) r'after': after,
      if (at != null) r'at': at,
      if (limit != null) r'limit': limit,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MessagePage? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<MessagePage, MessagePage>(rawData, 'MessagePage', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MessagePage>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Channels and direct conversations
  /// 
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ConversationList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ConversationList>> listConversations({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/conversations';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ConversationList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ConversationList, ConversationList>(rawData, 'ConversationList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ConversationList>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// The copies of a message this radio heard
  /// Channel messages; incoming DMs since revision 13 (feature message.dm_echoes): the copies of its packet, matched on the server, in the order heard (the first is normally the one delivered; a flood path runs sender to this radio, a direct-routed DM has one copy with an empty path). Empty for a sent DM and for an incoming one whose packet was not heard. Re-read after message.echoes_changed.
  ///
  /// Parameters:
  /// * [messageId] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [EchoList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<EchoList>> listMessageEchoes({ 
    required String messageId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/messages/{message_id}/echoes'.replaceAll('{' r'message_id' '}', Uri.encodeComponent(messageId.toString()),);
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    EchoList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<EchoList, EchoList>(rawData, 'EchoList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<EchoList>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Move the read marker
  /// There is one read marker per conversation on the server, shared by everyone who reads: the web UI, owner and viewer apps, and on a demo server every demo device and anonymous visitor too.
  ///
  /// Parameters:
  /// * [conversationId] 
  /// * [readRequest] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ConversationEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ConversationEnvelope>> markConversationRead({ 
    required String conversationId,
    required ReadRequest readRequest,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/conversations/{conversation_id}/read'.replaceAll('{' r'conversation_id' '}', Uri.encodeComponent(conversationId.toString()),);
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xMCRadio != null) r'X-MC-Radio': xMCRadio,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(readRequest);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ConversationEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ConversationEnvelope, ConversationEnvelope>(rawData, 'ConversationEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ConversationEnvelope>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Put an own channel message on air again
  /// The same packet, so only repeaters that missed it pass it on; no new message. 409 not_resendable: not an own channel message with a stored packet (can_resend). 409 firmware_too_old: the radio has no raw send. 502: the radio refused, 504: no answer from it; either way the packet may have gone out. 410 message_deleted: it was sent, and the message is gone. Repeats with a client_id as for sendMessage.
  ///
  /// Parameters:
  /// * [messageId] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [resendRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MessageEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MessageEnvelope>> resendMessage({ 
    required String messageId,
    String? xMCRadio,
    ResendRequest? resendRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/messages/{message_id}/resend'.replaceAll('{' r'message_id' '}', Uri.encodeComponent(messageId.toString()),);
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xMCRadio != null) r'X-MC-Radio': xMCRadio,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(resendRequest);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MessageEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<MessageEnvelope, MessageEnvelope>(rawData, 'MessageEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MessageEnvelope>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Search in messages
  /// In the messages the caller may read, as the pages of messages show them. Newest first, by when they reached this server. 429 busy: too many searches at a time.
  ///
  /// Parameters:
  /// * [q] - Required. Every word of it must be in the text, the last one may be the start of a word (from two characters on). Case and accents do not matter (letters that are not accented ones, like l with stroke, do); anything but letters and digits only separates words
  /// * [conversation] - Only in this conversation
  /// * [before] - The next of the page before
  /// * [limit] - Results per page
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SearchPage] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SearchPage>> searchMessages({ 
    String? q,
    String? conversation,
    String? before,
    int? limit = 50,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/search';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (q != null) r'q': q,
      if (conversation != null) r'conversation': conversation,
      if (before != null) r'before': before,
      if (limit != null) r'limit': limit,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    SearchPage? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SearchPage, SearchPage>(rawData, 'SearchPage', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SearchPage>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Send a message
  /// 201 once the radio took it, 200 for a repeat of a client_id that was sent, 410 message_deleted when that message is gone. 504 radio_timeout: no answer from the radio, or it was swapped right after; 502: a refusal; the message may still have gone out (replies of the radio name no command). 504 scope_timeout: no answer to the region command that comes first, nothing was sent. 409 radio_changed, also without the header: the radio or the channel changed while the send waited, nothing was sent. A DM is then retried in the background; follow message.updated events and delivery. Viewers only with viewer_can_send, and only to chat contacts and to rooms shared with viewers post (403 for repeaters, sensors and other rooms). Revision 14 (feature dm.not_on_device): a known contact that is not on the radio is 409 not_on_device, nothing was sent; POST /contacts/{public_key}/push puts it there, and the client_id may be used again (404 not_found before). A room post: 409 login_required without a session, 409 read_only for the guest role, before anything is sent. A reply in a prefix conversation d:&lt;12 hex&gt; (revision 4, owners only) goes to the one contact of the radio with that key prefix; the conversation then moves to d:&lt;public key&gt; (conversation.relinked) and the answer names that. 404 recipient_unknown when the radio holds no such contact (it cannot address a DM by prefix), 400 when several share it; nothing is sent.
  ///
  /// Parameters:
  /// * [conversationId] 
  /// * [sendRequest] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MessageEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MessageEnvelope>> sendMessage({ 
    required String conversationId,
    required SendRequest sendRequest,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/conversations/{conversation_id}/messages'.replaceAll('{' r'conversation_id' '}', Uri.encodeComponent(conversationId.toString()),);
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xMCRadio != null) r'X-MC-Radio': xMCRadio,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(sendRequest);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MessageEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<MessageEnvelope, MessageEnvelope>(rawData, 'MessageEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MessageEnvelope>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
