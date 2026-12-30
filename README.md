# HIITbox

Een intervaltimer voor workouts op Android, volledig in het Nederlands.

- Een opwarming met eigen oefeningen, en een pauze erna.
- Een naam voor elke oefening, per ronde. Tijdens de rust staat de volgende groot in beeld.
- Een spreuk om je klaar te maken en een schouderklop bij de cooling-down.
- Eigen tijden, kleuren en geluiden per timer.
- Muziek van andere apps gaat even stiller bij elk signaal.
- De teller loopt door als het scherm uit staat.

HIITbox is gebaseerd op [OpenHIIT](https://github.com/a-mabe/OpenHIIT) van Abby Mabe. De app heeft een eigen app-ID (`app.hiitbox.timer`) en staat dus naast OpenHIIT. Timers neem je mee via export in OpenHIIT en import in HIITbox.

## De code

| Map | Wat erin zit |
|---|---|
| `lib/models` | De timer en de stappen die eruit volgen |
| `lib/data` | Bewaren, importeren en exporteren |
| `lib/home` | Het startscherm met al je timers |
| `lib/editor` | Een timer instellen |
| `lib/workout` | Het scherm tijdens de workout |
| `lib/settings` | Het uiterlijk van de app |

`flutter test` controleert de code. `integration_test` doet een volledige workout op een toestel.

## Automatische builds

Bij elke wijziging op `main` bouwt GitHub Actions een getekende APK (arm64) en zet die bij [Releases](../../releases). Daarvoor is één geheim nodig, `ANDROID_SIGNING`: een tar.gz in base64 met `hiitbox.jks` en `signing.properties`. Een update installeert enkel over de vorige versie als ze met dezelfde sleutel getekend is.

## Zelf bouwen

`flutter build apk --release --target-platform android-arm64` met Flutter 3.47.9, Java 17 en de Android SDK. Zet voor een getekende APK `storeFile`, `storePassword`, `keyPassword` en `keyAlias` in `android/key.properties` (niet in git).

## Licentie

MIT, zie [LICENSE](LICENSE). Het lettertype DM Mono valt onder de [SIL Open Font License](google_fonts/OFL.txt).
