####################
## FLUTTER & FIREBASE
####################
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }

# Flutter plugins
-keep class io.flutter.plugins.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

####################
## CUSTOM MODELS
####################
# Replace with your actual package
-keep class your.package.models.** { *; }

####################
## GEOFIRE + FIRESTORE MODEL SERIALIZATION
####################
# Keep Firestore model field names during minification
-keepclassmembers class ** {
    @com.google.firebase.firestore.PropertyName <methods>;
    @com.google.firebase.firestore.PropertyName <fields>;
}
-keepattributes *Annotation*

####################
## GENERAL RECOMMENDATIONS
####################
# Keep line numbers for better crash reporting
-keepattributes SourceFile,LineNumberTable

# Ignore warnings (common for Flutter)
-ignorewarnings

# Don’t strip classes with public/private members
-keep class * {
    public private *;
}
