# Keep Drift / SQLite / home_widget / Glance / notification receivers safe under R8
-keep class androidx.glance.** { *; }
-keep class androidx.work.** { *; }
-keep class es.antonborri.home_widget.** { *; }
-keep class com.voyzer.daycount.widgets.** { *; }
-keep class com.voyzer.daycount.receivers.** { *; }
-keep class com.voyzer.daycount.workers.** { *; }
