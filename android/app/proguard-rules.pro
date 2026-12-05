# R8 rules of mc-app (release builds). Plugins ship their own consumer rules;
# these cover what they are known to miss.

# flutter_local_notifications stores notification details with Gson, which
# needs the generic signatures of its classes.
-keepattributes Signature
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# flutter_foreground_task starts the service and its Dart entry point by name.
-keep class com.pravera.flutter_foreground_task.** { *; }
