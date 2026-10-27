# shared_preferences_android calls suspend methods through JNI. Keep the
# coroutine bridge types so R8 does not change native lookup signatures or
# remove coroutine intrinsics loaded by name (including CoroutineSingletons).
-keep class kotlin.coroutines.** { *; }

# Other Kotlin types looked up by package:jni and generated preferences bindings.
-keep class kotlin.Result { *; }
-keep class kotlin.Result$Failure { *; }
-keep class kotlin.Unit { *; }
-keep class kotlin.jvm.internal.DefaultConstructorMarker { *; }
