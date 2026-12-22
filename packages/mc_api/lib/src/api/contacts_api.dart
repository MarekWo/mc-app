//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:mc_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:mc_api/src/model/block_name.dart';
import 'package:mc_api/src/model/blocklist.dart';
import 'package:mc_api/src/model/cleanup_preview.dart';
import 'package:mc_api/src/model/cleanup_preview_request.dart';
import 'package:mc_api/src/model/cleanup_request.dart';
import 'package:mc_api/src/model/cleanup_settings_envelope.dart';
import 'package:mc_api/src/model/cleanup_settings_update.dart';
import 'package:mc_api/src/model/contact_create.dart';
import 'package:mc_api/src/model/contact_deleted.dart';
import 'package:mc_api/src/model/contact_envelope.dart';
import 'package:mc_api/src/model/contact_keys.dart';
import 'package:mc_api/src/model/contact_list.dart';
import 'package:mc_api/src/model/contact_outcomes.dart';
import 'package:mc_api/src/model/contact_policy_envelope.dart';
import 'package:mc_api/src/model/contact_policy_update.dart';
import 'package:mc_api/src/model/contact_update.dart';
import 'package:mc_api/src/model/contact_uri.dart';
import 'package:mc_api/src/model/deleted_count.dart';
import 'package:mc_api/src/model/device_path.dart';
import 'package:mc_api/src/model/error.dart';
import 'package:mc_api/src/model/operation_envelope.dart';
import 'package:mc_api/src/model/pending_list.dart';
import 'package:mc_api/src/model/saved_path_create.dart';
import 'package:mc_api/src/model/saved_path_envelope.dart';
import 'package:mc_api/src/model/saved_path_list.dart';
import 'package:mc_api/src/model/saved_path_order.dart';
import 'package:mc_api/src/model/saved_path_update.dart';
import 'package:mc_api/src/model/unblock_name.dart';

class ContactsApi {

  final Dio _dio;

  const ContactsApi(this._dio);

  /// Add a contact to the radio or to the cache
  /// The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 contact_exists: it is on the radio (or, for the cache, known) already; 409 contacts_full: the radio has no room; 409 own_key: it is the radio itself. A contact that is ignored or blocked stays so. After an error nothing is stored; after a 504 it may be on the radio: repeating the request adds no second one.
  ///
  /// Parameters:
  /// * [contactCreate] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> addContact({ 
    required ContactCreate contactCreate,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts';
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
      _bodyData = jsonEncode(contactCreate);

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

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Save a path
  /// 409 duplicate_path: the contact has it (same path and hash_size); 409 too_many_paths: 50.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [savedPathCreate] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SavedPathEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SavedPathEnvelope>> addContactPath({ 
    required String publicKey,
    required SavedPathCreate savedPathCreate,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/paths'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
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
      _bodyData = jsonEncode(savedPathCreate);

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

    SavedPathEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SavedPathEnvelope, SavedPathEnvelope>(rawData, 'SavedPathEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SavedPathEnvelope>(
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

  /// Make a saved path the path of the contact on the radio
  /// The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 not_on_device.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [pathId] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> applyContactPath({ 
    required String publicKey,
    required int pathId,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/paths/{path_id}/apply'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),).replaceAll('{' r'path_id' '}', Uri.encodeComponent(pathId.toString()),);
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Add pending contacts to the radio
  /// Starts the operation contacts.approve (cancellable between contacts; progress per contact). Its result: {\&quot;outcomes\&quot;: [{\&quot;public_key\&quot;, \&quot;outcome\&quot;}]}, outcome approved, on_device, not_pending, contacts_full, radio_rejected, radio_timeout, not_connected, radio_changed or failed. Once the radio is full, gone or another one, the rest gets that outcome untried.
  ///
  /// Parameters:
  /// * [contactKeys] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [OperationEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<OperationEnvelope>> approvePendingContacts({ 
    required ContactKeys contactKeys,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/pending/approve';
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
      _bodyData = jsonEncode(contactKeys);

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

    OperationEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<OperationEnvelope, OperationEnvelope>(rawData, 'OperationEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<OperationEnvelope>(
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

  /// Block a sender name
  /// For senders whose key is not known; the name must match exactly. Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.
  ///
  /// Parameters:
  /// * [blockName] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Blocklist] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Blocklist>> blockName({ 
    required BlockName blockName,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/blocklist/names';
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
      _bodyData = jsonEncode(blockName);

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

    Blocklist? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Blocklist, Blocklist>(rawData, 'Blocklist', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Blocklist>(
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

  /// Delete every saved path
  /// 
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [DeletedCount] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<DeletedCount>> clearContactPaths({ 
    required String publicKey,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/paths'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
    final _options = Options(
      method: r'DELETE',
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    DeletedCount? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<DeletedCount, DeletedCount>(rawData, 'DeletedCount', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<DeletedCount>(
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

  /// Remove a contact
  /// The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. Nothing to do on the radio is no error. 409 protected. The radio first: after an error nothing is forgotten here. A forgotten contact is not ignored or blocked any more; its messages stay and come back with it.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [scope] - Required. device: off the radio, still known here; cache: forget a contact that is not on the radio (409 on_device otherwise); all: both, which needs the radio
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactDeleted] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactDeleted>> deleteContact({ 
    required String publicKey,
    String? xMCRadio,
    String? scope,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
    final _options = Options(
      method: r'DELETE',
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
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (scope != null) r'scope': scope,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ContactDeleted? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactDeleted, ContactDeleted>(rawData, 'ContactDeleted', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactDeleted>(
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

  /// Delete a saved path
  /// 404 also for a path of another contact.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [pathId] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [DeletedCount] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<DeletedCount>> deleteContactPath({ 
    required String publicKey,
    required int pathId,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/paths/{path_id}'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),).replaceAll('{' r'path_id' '}', Uri.encodeComponent(pathId.toString()),);
    final _options = Options(
      method: r'DELETE',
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    DeletedCount? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<DeletedCount, DeletedCount>(rawData, 'DeletedCount', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<DeletedCount>(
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

  /// Blocked sender names and contacts
  /// Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Blocklist] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Blocklist>> getBlocklist({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/blocklist';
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

    Blocklist? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Blocklist, Blocklist>(rawData, 'Blocklist', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Blocklist>(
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

  /// One contact
  /// 
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> getContact({ 
    required String publicKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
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

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// The nightly contact cleanup
  /// Revision 14 (feature contacts.cleanup.nightly). Off by default. It deletes every night, without a preview, by its own copy of the filters; the same contacts are kept back. Read again after setting.changed with the id contact_cleanup.
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CleanupSettingsEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CleanupSettingsEnvelope>> getContactCleanupSettings({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/cleanup/settings';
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

    CleanupSettingsEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<CleanupSettingsEnvelope, CleanupSettingsEnvelope>(rawData, 'CleanupSettingsEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CleanupSettingsEnvelope>(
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

  /// How new contacts are handled
  /// Revision 5 (feature contacts.policy): one resource for manual approval, auto-ignore of new adverts and the auto-add config of the firmware, which are also in PATCH /settings (contacts.*) and the operations device.autoadd(.set); those stay. Asks the radio when it is connected.
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactPolicyEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactPolicyEnvelope>> getContactPolicy({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/policy';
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

    ContactPolicyEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactPolicyEnvelope, ContactPolicyEnvelope>(rawData, 'ContactPolicyEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactPolicyEnvelope>(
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

  /// A contact as a link
  /// From what is stored here; the radio is not asked.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactUri] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactUri>> getContactUri({ 
    required String publicKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/uri'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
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

    ContactUri? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactUri, ContactUri>(rawData, 'ContactUri', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactUri>(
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

  /// Saved paths of a contact
  /// Read again after contact.paths_changed (its id is the contact).
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SavedPathList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SavedPathList>> listContactPaths({ 
    required String publicKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/paths'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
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

    SavedPathList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SavedPathList, SavedPathList>(rawData, 'SavedPathList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SavedPathList>(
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

  /// Known contacts
  /// Revision 5: a client that keeps the contacts reads them once and then only changed_since&#x3D;&lt;as_of&gt;. On the test server (6243 contacts) the full list is about 3 MB of JSON; the contacts heard in an hour were about 100 (50 kB).
  ///
  /// Parameters:
  /// * [limit] - Page size, in key order; without it every contact (it can be thousands)
  /// * [after] - The last public key of the page before
  /// * [type] - Only this node type
  /// * [source_] - Only this source, e.g. device
  /// * [changedSince] - Revision 5 (feature contacts.changed_since): only the contacts whose stored row changed at or after this time, unix seconds on the server clock: pass the as_of of an earlier answer, never a client clock. Covers what is no event (last_seen, last_advert: heard again) and the row changes that are (contact.changed). Not covered, follow the events: hard deletes (contact.deleted), ignored and blocked (contact.changed, blocklist.changed), on_device and pending (contact.changed, contact.pending_changed). After resync_required or a radio change, read everything again. Combines with the other parameters
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactList>> listContacts({ 
    int? limit,
    String? after,
    int? type,
    String? source_,
    int? changedSince,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts';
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
      if (limit != null) r'limit': limit,
      if (after != null) r'after': after,
      if (type != null) r'type': type,
      if (source_ != null) r'source': source_,
      if (changedSince != null) r'changed_since': changedSince,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ContactList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactList, ContactList>(rawData, 'ContactList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactList>(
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

  /// Contacts waiting for approval
  /// Heard while the radio does not add contacts by itself; without the ignored and blocked ones. The list lives in memory: a reconnect empties it. Read it again after contact.pending_changed (its id is the contact, or \&quot;*\&quot; for many: read the contact or the contacts again too) and after contact.changed.
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [PendingList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<PendingList>> listPendingContacts({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/pending';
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

    PendingList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<PendingList, PendingList>(rawData, 'PendingList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<PendingList>(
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

  /// Take a contact off the radio
  /// The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. Not on the radio: 200. 409 protected.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> moveContactToCache({ 
    required String publicKey,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/move-to-cache'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Order the saved paths
  /// 
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [savedPathOrder] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SavedPathList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SavedPathList>> orderContactPaths({ 
    required String publicKey,
    required SavedPathOrder savedPathOrder,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/paths/order'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
    final _options = Options(
      method: r'PUT',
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
      _bodyData = jsonEncode(savedPathOrder);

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

    SavedPathList? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SavedPathList, SavedPathList>(rawData, 'SavedPathList', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SavedPathList>(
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

  /// Which contacts a cleanup would delete
  /// Revision 14 (feature contacts.cleanup). Changes nothing and does not ask the radio. 400 invalid_request carries field and reason: filters no_filter (nothing is on), filters.no_position exclusive, filters.&lt;name&gt; unknown, else invalid. 409 own_position_unknown: farther_than_km, and the radio has no position.
  ///
  /// Parameters:
  /// * [cleanupPreviewRequest] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CleanupPreview] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CleanupPreview>> previewContactCleanup({ 
    required CleanupPreviewRequest cleanupPreviewRequest,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/cleanup/preview';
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
      _bodyData = jsonEncode(cleanupPreviewRequest);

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

    CleanupPreview? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<CleanupPreview, CleanupPreview>(rawData, 'CleanupPreview', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CleanupPreview>(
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

  /// Put a known contact on the radio
  /// The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. Without its earlier flags. On the radio already: 200. 409 contacts_full. 409 contact_hidden: it is ignored or blocked. 400: it has no name.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> pushContact({ 
    required String publicKey,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/push'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Take contacts off the pending list
  /// Nothing is sent. The next advert of a contact brings it back: ignore it to keep it out.
  ///
  /// Parameters:
  /// * [contactKeys] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactOutcomes] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactOutcomes>> rejectPendingContacts({ 
    required ContactKeys contactKeys,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/pending/reject';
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
      _bodyData = jsonEncode(contactKeys);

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

    ContactOutcomes? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactOutcomes, ContactOutcomes>(rawData, 'ContactOutcomes', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactOutcomes>(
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

  /// Back to flood
  /// The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 not_on_device. The saved paths stay.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> resetContactPath({ 
    required String publicKey,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/path'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
    final _options = Options(
      method: r'DELETE',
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Set the path of a contact on the radio
  /// The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 not_on_device.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [devicePath] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> setContactPath({ 
    required String publicKey,
    required DevicePath devicePath,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/path'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
    final _options = Options(
      method: r'PUT',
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
      _bodyData = jsonEncode(devicePath);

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

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Send the last advert of a contact to direct neighbours
  /// One zero-hop packet. 409 not_on_device. 502: the radio has kept no advert of it (or no room to send). 504: it may have gone out.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> shareContact({ 
    required String publicKey,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/share'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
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
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Delete contacts in bulk
  /// Revision 14 (feature contacts.cleanup). Starts the operation contacts.cleanup, one at a time (429). 503 without the radio for the scopes device and all. A backup of the database comes first; when that fails nothing is deleted. Contacts kept back by the preview are kept back here too. Result: {\&quot;deleted\&quot;, \&quot;failed\&quot;, \&quot;outcomes\&quot;: {&lt;outcome&gt;: &lt;count&gt;}, \&quot;failures\&quot;: [{\&quot;public_key\&quot;, \&quot;name\&quot;, \&quot;outcome\&quot;}] (the first 200), \&quot;backup\&quot;: &lt;file name, null when there was nothing to delete&gt;}. Outcomes: deleted; the reasons of kept_back; not_found; on_device (scope cache); not_on_device (scope device); radio_timeout, radio_rejected, failed; not_connected and radio_changed, which the rest gets untried (so does radio_timeout after five in a row). Cancellable: what is deleted stays deleted, the counts are in progress. Each contact has its usual event (contact.changed or contact.deleted); thousands may come within a minute.
  ///
  /// Parameters:
  /// * [cleanupRequest] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [OperationEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<OperationEnvelope>> startContactCleanup({ 
    required CleanupRequest cleanupRequest,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/cleanup';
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
      _bodyData = jsonEncode(cleanupRequest);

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

    OperationEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<OperationEnvelope, OperationEnvelope>(rawData, 'OperationEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<OperationEnvelope>(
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

  /// Unblock a sender name
  /// A name that is not blocked is no error. Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.
  ///
  /// Parameters:
  /// * [unblockName] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Blocklist] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Blocklist>> unblockName({ 
    required UnblockName unblockName,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/blocklist/names/remove';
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
      _bodyData = jsonEncode(unblockName);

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

    Blocklist? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Blocklist, Blocklist>(rawData, 'Blocklist', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Blocklist>(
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

  /// Protect, ignore or block a contact, keep its path
  /// ignored and blocked exclude each other, and 409 protected refuses both for a protected contact (unless protected: false comes along). The switches are stored first, all or none; a contact on the radio that is now ignored or blocked is then removed from it, and stays known here. When the radio fails that, the error has stored: true, the switches are in effect, and the same request again finishes it. Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [contactUpdate] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactEnvelope>> updateContact({ 
    required String publicKey,
    required ContactUpdate contactUpdate,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),);
    final _options = Options(
      method: r'PATCH',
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
      _bodyData = jsonEncode(contactUpdate);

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

    ContactEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactEnvelope, ContactEnvelope>(rawData, 'ContactEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactEnvelope>(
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

  /// Change the nightly contact cleanup
  /// Revision 14. 400 with field and reason, as in the preview; filters.not_heard_days required: it cannot be on without that filter. Everything is checked first, a 400 changes nothing.
  ///
  /// Parameters:
  /// * [cleanupSettingsUpdate] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CleanupSettingsEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CleanupSettingsEnvelope>> updateContactCleanupSettings({ 
    required CleanupSettingsUpdate cleanupSettingsUpdate,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/cleanup/settings';
    final _options = Options(
      method: r'PATCH',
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
      _bodyData = jsonEncode(cleanupSettingsUpdate);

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

    CleanupSettingsEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<CleanupSettingsEnvelope, CleanupSettingsEnvelope>(rawData, 'CleanupSettingsEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CleanupSettingsEnvelope>(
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

  /// Change a saved path
  /// 404 also for a path of another contact. 409 duplicate_path.
  ///
  /// Parameters:
  /// * [publicKey] 
  /// * [pathId] 
  /// * [savedPathUpdate] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SavedPathEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SavedPathEnvelope>> updateContactPath({ 
    required String publicKey,
    required int pathId,
    required SavedPathUpdate savedPathUpdate,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/{public_key}/paths/{path_id}'.replaceAll('{' r'public_key' '}', Uri.encodeComponent(publicKey.toString()),).replaceAll('{' r'path_id' '}', Uri.encodeComponent(pathId.toString()),);
    final _options = Options(
      method: r'PATCH',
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
      _bodyData = jsonEncode(savedPathUpdate);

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

    SavedPathEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SavedPathEnvelope, SavedPathEnvelope>(rawData, 'SavedPathEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SavedPathEnvelope>(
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

  /// Change how new contacts are handled
  /// Revision 5. Everything is checked first (400 changes nothing). Then in this order: auto_add on the radio (503 when it is not connected), manual_approval on the radio and stored, auto_ignore_new_adverts stored. A failure stops there and leaves what came before it changed: read GET again. Answers the policy after the change. manual_approval and auto_ignore_new_adverts give the setting.changed of PATCH /settings; the auto-add config of the radio has no event.
  ///
  /// Parameters:
  /// * [contactPolicyUpdate] 
  /// * [xMCRadio] - Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ContactPolicyEnvelope] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ContactPolicyEnvelope>> updateContactPolicy({ 
    required ContactPolicyUpdate contactPolicyUpdate,
    String? xMCRadio,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/contacts/policy';
    final _options = Options(
      method: r'PATCH',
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
      _bodyData = jsonEncode(contactPolicyUpdate);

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

    ContactPolicyEnvelope? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<ContactPolicyEnvelope, ContactPolicyEnvelope>(rawData, 'ContactPolicyEnvelope', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ContactPolicyEnvelope>(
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
