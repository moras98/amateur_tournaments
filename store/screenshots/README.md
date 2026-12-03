# Store screenshots

Rendered from the real widgets with the demo store, at **1440 × 2560** (9:16), Spanish UI.

| File | Screen |
|---|---|
| `01-explorar.png` | Explore list with nearby tournaments |
| `02-detalle.png` | Tournament detail (info, spots, organizer) |
| `03-inscripciones.png` | Player inscriptions and statuses |
| `04-organizar.png` | Organizer dashboard |
| `05-solicitudes.png` | Sign-up requests + confirm/reject |
| `06-perfil.png` | Completed player profile |

Regenerate after a UI change:

```bash
flutter test test/store_screenshots_test.dart \
  --dart-define=STORE_SCREENSHOTS=true --update-goldens
```

The map is omitted on purpose: the widget tests replace tiles with a
transparent fake, so a map shot would ship a grey rectangle. Capture that one
on a device with the real basemap. `02-detalle.png` therefore uses the same
demo event without a pin so the layout stays honest and clean.
