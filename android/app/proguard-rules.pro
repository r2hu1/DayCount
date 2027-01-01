# Keep Jetpack Glance / WorkManager
-keep class androidx.glance.** { *; }
-keep class androidx.work.** { *; }

# Keep home_widget and DayCount widget/receiver/worker classes
-keep class es.antonborri.home_widget.** { *; }
-keep class com.voyzer.daycount.widgets.** { *; }
-keep class com.voyzer.daycount.receivers.** { *; }
-keep class com.voyzer.daycount.workers.** { *; }

# Keep flutter_local_notifications & Gson/TypeToken reflection models
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.google.gson.** { *; }
-dontwarn com.google.gson.**

# Keep Drift / sqlite3 native bindings
-keep class eu.simonbinder.sqlite3.** { *; }
-keep class org.sqlite.** { *; }
-keep class com.github.nicktgn.** { *; }
-dontwarn org.sqlite.**
-dontwarn java.lang.management.**
