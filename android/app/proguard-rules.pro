# Flutter's Gradle plugin adds this file to the release build type by itself.

# LiteRT-LM reaches its Kotlin classes from JNI (GemmaBridge).
-keep class com.google.ai.edge.litertlm.** { *; }
# Room makes each database by reflection through its no-argument constructor.
# Room 2.6's own rule keeps the class but not that constructor, and with
# AGP 9's optimizing R8 the constructor of WorkManager's WorkDatabase_Impl was
# removed: every release build crashed at launch (NoSuchMethodException).
-keep class * extends androidx.room.RoomDatabase { void <init>(); }
# ML Kit Digital Ink (handwriting) ships pre-shrunk. Optimizing it again broke
# its shared Random subclass, whose setSeed guard field R8 treated as always
# set: release builds crashed on the first RemoteModelManager call with
# "Setting the seed on the shared Random object is not permitted".
-keep class com.google.android.gms.internal.mlkit_vision_digital_ink.** { *; }
