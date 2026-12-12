# mc_api.api.DeviceApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getDevice**](DeviceApi.md#getdevice) | **GET** /api/v1/device | The radio
[**getDeviceStats**](DeviceApi.md#getdevicestats) | **GET** /api/v1/device/stats | Last known statistics of the radio


# **getDevice**
> RadioEnvelope getDevice()

The radio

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

final api = McApi().getDeviceApi();

try {
    final response = api.getDevice();
    print(response);
} on DioException catch (e) {
    print('Exception when calling DeviceApi->getDevice: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RadioEnvelope**](RadioEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getDeviceStats**
> RadioStatsEnvelope getDeviceStats()

Last known statistics of the radio

Nothing is sent on air. The battery is read in the background (a local command, about every 5 minutes while connected, battery_read_at); the operation device.stats (owners) reads everything anew.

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

final api = McApi().getDeviceApi();

try {
    final response = api.getDeviceStats();
    print(response);
} on DioException catch (e) {
    print('Exception when calling DeviceApi->getDeviceStats: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RadioStatsEnvelope**](RadioStatsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

