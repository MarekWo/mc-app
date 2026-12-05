# mc_api.api.ServerApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getOpenApi**](ServerApi.md#getopenapi) | **GET** /api/v1/openapi.json | This document
[**getServer**](ServerApi.md#getserver) | **GET** /api/v1/server | What this server is and supports


# **getOpenApi**
> Map<String, Object> getOpenApi()

This document

### Example
```dart
import 'package:mc_api/api.dart';

final api = McApi().getServerApi();

try {
    final response = api.getOpenApi();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ServerApi->getOpenApi: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

**Map&lt;String, Object&gt;**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getServer**
> ServerInfo getServer()

What this server is and supports

The first call of a client: features and auth setup, no credentials needed.

### Example
```dart
import 'package:mc_api/api.dart';

final api = McApi().getServerApi();

try {
    final response = api.getServer();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ServerApi->getServer: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ServerInfo**](ServerInfo.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

