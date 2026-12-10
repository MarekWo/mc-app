# mc_api.model.WebSessionCode

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**code** | **String** | One-time, 256 random bits. Redeem within expires_in seconds at signin_path; never log or store it | 
**expiresIn** | **int** | Seconds (60) | 
**signinPath** | **String** | Always /auth/app-signin (a web page, not under /api/v1) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


