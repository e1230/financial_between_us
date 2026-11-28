# google_mlkit_text_recognition references every script recognizer, but the
# app only ships the Latin one. Ignore the optional ones so R8 can finish.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
