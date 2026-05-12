# Flutter Web White Screen Fix

## Problem

When running the app in debug mode on Flutter Web (Chrome), the app would load 3220+ JavaScript modules from the `dlibphonenumber` package (pulled in by `intl_phone_number_input`), causing:

- `ERR_INSUFFICIENT_RESOURCES` errors in the browser console
- White screen after the splash screen
- App crash due to failed module loading

**Root cause:** The `intl_phone_number_input: ^0.7.4` package bundles the entire `libphonenumber` library with per-country metadata files. In Flutter Web debug mode (DDC), each Dart file becomes a separate JS module, resulting in thousands of small files that overwhelm the browser's resource limits.

## Solution

**Replaced `intl_phone_number_input` with a lightweight custom implementation** in `lib/shared/widgets/phone_input_field.dart`.

### Changes Made

1. **Removed package from `pubspec.yaml`:**
   - Removed `intl_phone_number_input: ^0.7.4`
   - This also removed transitive dependencies: `dlibphonenumber`, `protobuf`

2. **Rewrote `PhoneInputField` widget:**
   - Uses a simple country code dropdown + text field
   - Includes 30+ common countries (France, Belgium, Switzerland, etc.)
   - Maintains the same API as the old widget (no changes needed in consuming code)
   - Stores phone numbers in E.164 format (`+33612345678`)
   - Searchable country picker dialog

### Benefits

- **Eliminates the 3220-script problem** — no more `ERR_INSUFFICIENT_RESOURCES`
- **Faster debug builds** — fewer modules to load
- **Smaller bundle size** — no massive libphonenumber metadata
- **Same functionality** — country picker, validation, E.164 format
- **No breaking changes** — drop-in replacement for existing code

### Files Modified

- `Kayon.FrontEnds/kayon_mobile/pubspec.yaml` — removed `intl_phone_number_input`
- `Kayon.FrontEnds/kayon_mobile/lib/shared/widgets/phone_input_field.dart` — custom implementation

### Files Using PhoneInputField (no changes needed)

- `lib/features/user/presentation/screens/register_screen.dart`
- `lib/features/contact/presentation/pages/contact_edit_page.dart`
- `lib/features/contact/presentation/pages/contact_create_page.dart`

## Testing

After applying this fix:

1. Run `flutter pub get` to update dependencies
2. Run `flutter run -d chrome` for debug mode
3. The app should now load without the white screen issue

For production builds, use:
```bash
flutter build web --release
```

## Alternative Solutions (not used)

1. **Use `--profile` or `--release` mode** — dart2js bundles everything into a single JS file, avoiding the module explosion. But this makes debugging harder.

2. **Increase Chrome resource limits** — temporary workaround, doesn't fix the root cause.

3. **Use a different phone input package** — `phone_form_field` is another option, but adds another dependency.

## Notes

- The custom implementation includes 30+ countries. Add more to `_countryCodes` list if needed.
- Phone numbers are stored in E.164 format (`+[country code][local number]`)
- The widget maintains backward compatibility with the old API
