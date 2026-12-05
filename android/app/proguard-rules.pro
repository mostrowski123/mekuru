# Flutter's Gradle plugin adds this file to the release build type by itself.

# LiteRT-LM reaches its Kotlin classes from JNI (GemmaBridge).
-keep class com.google.ai.edge.litertlm.** { *; }
# Room makes each database by reflection through its no-argument constructor.
# Room 2.6's own rule keeps the class but not that constructor, and with
# AGP 9's optimizing R8 the constructor of WorkManager's WorkDatabase_Impl was
# removed: every release build crashed at launch (NoSuchMethodException).
-keep class * extends androidx.room.RoomDatabase { void <init>(); }
