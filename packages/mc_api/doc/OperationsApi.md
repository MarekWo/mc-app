# mc_api.api.OperationsApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**cancelOperation**](OperationsApi.md#canceloperation) | **POST** /api/v1/operations/{op_id}/cancel | Ask an operation to stop
[**getOperation**](OperationsApi.md#getoperation) | **GET** /api/v1/operations/{op_id} | An operation and its result
[**listCapabilities**](OperationsApi.md#listcapabilities) | **GET** /api/v1/capabilities | Operation kinds this server runs
[**listOperations**](OperationsApi.md#listoperations) | **GET** /api/v1/operations | Operations of the last hour
[**startOperation**](OperationsApi.md#startoperation) | **POST** /api/v1/operations | Start an operation


# **cancelOperation**
> OperationEnvelope cancelOperation(opId, xMCRadio)

Ask an operation to stop

A finished operation answers its state as is; 409 when the kind cannot be cancelled.

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getOperationsApi();
final String opId = opId_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.cancelOperation(opId, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OperationsApi->cancelOperation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **opId** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**OperationEnvelope**](OperationEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getOperation**
> OperationResultEnvelope getOperation(opId)

An operation and its result

404 also after a restart: operations live in memory, an hour after they finish.

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getOperationsApi();
final String opId = opId_example; // String | 

try {
    final response = api.getOperation(opId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OperationsApi->getOperation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **opId** | **String**|  | 

### Return type

[**OperationResultEnvelope**](OperationResultEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listCapabilities**
> CapabilityList listCapabilities()

Operation kinds this server runs

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getOperationsApi();

try {
    final response = api.listCapabilities();
    print(response);
} on DioException catch (e) {
    print('Exception when calling OperationsApi->listCapabilities: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CapabilityList**](CapabilityList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listOperations**
> OperationList listOperations(kind, state)

Operations of the last hour

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getOperationsApi();
final String kind = kind_example; // String | Only this kind
final String state = state_example; // String | Only this state

try {
    final response = api.listOperations(kind, state);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OperationsApi->listOperations: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | **String**| Only this kind | [optional] 
 **state** | **String**| Only this state | [optional] 

### Return type

[**OperationList**](OperationList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startOperation**
> OperationResultEnvelope startOperation(operationRequest, xMCRadio)

Start an operation

Validates first (400 starts nothing). 202 with the running operation; a quick kind finished within 5 s is answered 200 with its outcome, succeeded or failed. Follow operation.* events or poll GET. device.configure: radio {freq, bw, sf, cr, repeat?}; with client repeat on the firmware takes only its repeat frequencies. repeat absent: kept; false: turned off.  repeater.* (GET /repeaters; also for room servers, by their key): params and results are the component schemas Repeater<Kind>Params (RepeaterTarget where there is none) and Repeater<Kind>Result: login, logout, status, telemetry, neighbours, neighbour_remove, clock, owner_info (revision 11, feature repeater.owner_info), settings.read, settings.write, regions.read, regions.edit, regions.anonymous (revision 12, feature repeater.regions.anonymous; no login, direct route only, 4 anonymous requests per 3 minutes for all senders together), action, cli. 409 before anything starts: login_required (never for clock since revision 11, nor for regions.anonymous), admin_required, password_required, password_unreadable, not_on_device (the node is not a contact on the radio). 400 for what a room server does not have (neighbours, neighbour_remove, clock, owner_info, regions.anonymous). 429 too_many_operations also while one of the same kind runs for the same node. All of them wait for the radio's one request slot: after 30 s the operation fails with RadioBusy. RadioTimeout: the node did not answer, which is also what a wrong password looks like; a command may have been carried out. Failures of sensitive kinds have only an error_type (RadioTimeout, RadioRejected, RadioBusy, LoginRequired, AdminRequired, RadioChanged, NotOnDevice, RepeaterRefused, NotConnected, Revoked: whoever started it was revoked, signed out or is no owner any more; asked before every command). settings.*: operation.progress info is {field, status, done, total}; a cancel stops before the next field and the operation succeeds with the untried ones failed (cancelled); a field that is not answered ends it too (not_tried). A repeater.login to a room counts for its chat too; repeater.logout ends that session but leaves its auto-login on (POST /rooms/{public_key}/logout switches it off).

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getOperationsApi();
final OperationRequest operationRequest = ; // OperationRequest | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.startOperation(operationRequest, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling OperationsApi->startOperation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **operationRequest** | [**OperationRequest**](OperationRequest.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**OperationResultEnvelope**](OperationResultEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

