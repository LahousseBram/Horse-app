# 🐎 Paardenbeheer - Horse Management App

Een professionele app voor het beheren van paarden, activiteiten en afspraken.

## ✨ Functies

- **📅 Weekkalender**: Overzicht van alle paarden en hun activiteiten per dag
- **🐴 Paardenbeheer**: Voeg paarden toe met foto's, rassen en contactgegevens
- **🏃‍♂️ Activiteiten**: Vijf activiteittypes (Vrij, Trainen, Wedstrijd, Longeren, Les)
- **🏥 Afspraken**: Plan afspraken met dierenarts, hoefsmid en tandarts
- **🔔 Meldingen**: Automatische herinneringen voor aankomende afspraken
- **📱 Offline**: Alle gegevens lokaal opgeslagen, geen internet vereist

## 🚀 Installatie

### Android
1. Installeer de APK: `build/app/outputs/flutter-apk/app-debug.apk`
2. Bij eerste keer opstarten:
   - Sta meldingen toe wanneer gevraagd
   - Voor Android 12+: Ga naar Instellingen > Apps > Paardenbeheer > Speciale app-toegang > Exacte alarmen en sta dit toe

### iOS
```bash
flutter build ios
```
Open het Xcode project in `ios/Runner.xcworkspace` om te deployen.

## 🎯 Gebruik

### Hoofdscherm - Weekkalender
- **Navigatie**: Gebruik de pijltjes om tussen weken te bladeren
- **Vandaag**: Tik op het kalender-icoon om naar de huidige week te gaan
- **Activiteit toevoegen**: Tik op een dag/paard cel om een activiteit toe te voegen

### Paarden Beheren
- **Nieuw paard**: Tik op de + knop in de navigatiebalk
- **Bewerken**: Tik op een paard in de lijst
- **Foto**: Tik op het foto-icoon om een afbeelding toe te voegen

### Afspraken
- **Nieuwe afspraak**: Gebruik het tabblad "Afspraken" onderaan
- **Types**: Dierenarts, Hoefsmid, Tandarts, Andere
- **Meldingen**: Krijg automatisch een melding 2 dagen van tevoren

## 🛠️ Development

### Commands
```bash
# Dependencies installeren
flutter pub get

# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# iOS build
flutter build ios

# Tests draaien
flutter test

# Code analyse
flutter analyze
```

## 📱 Platform Support

- ✅ **Android 6.0+**: Volledig ondersteund
- ✅ **iOS 11.0+**: Volledig ondersteund
- ✅ **Offline**: Werkt zonder internetverbinding
- ✅ **Nederlands**: Volledige Nederlandse interface

## 🐛 Probleemoplossing

### Meldingen werken niet
1. **Android**: Controleer of app meldingen zijn ingeschakeld in instellingen
2. **Android 12+**: Sta "Exacte alarmen" toe in app instellingen
3. **iOS**: Sta meldingen toe wanneer gevraagd bij eerste keer opstarten

### Foto's laden niet
- **Android**: Controleer of storage permissies zijn toegestaan
- **iOS**: Sta toegang tot foto's toe in iOS instellingen

---

**Gemaakt met ❤️ en Flutter** 🐎
