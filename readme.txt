================================================================================
                                  SAFEPLATE
              Personal Health & Food-Safety Assistant (Flutter App)
================================================================================

1. WHAT THIS APP DOES
--------------------------------------------------------------------------------
SafePlate helps people with dietary health conditions decide what to eat.
The user sets up a health profile (age, conditions such as Acidic / GERD, UTI,
Kidney Stones, or High Blood Pressure, vegetable preference, and location).
The app then:

  - Checks a dish (and optional side dish or drink) and gives a verdict:
    SAFE, EAT IN MODERATION, or AVOID, with an estimated calorie count.
    When multiple conditions conflict (for example, safe for GERD but high
    in sodium for High Blood Pressure), SafePlate applies the strictest
    constraint (AVOID > MODERATION > SAFE) and names which condition
    triggered the warning.
  - Lists "The Dos" (how to make the dish safer) and "The Don'ts" (triggers to
    avoid for the user's conditions).
  - Suggests a "Local Smart Swap", a safer local alternative dish.
  - Shows the ingredients and step-by-step cooking instructions.
  - Gives condition care guides (safe foods, foods to cut out, recovery habits,
    and warning signs that need a doctor).
  - Tracks daily water intake.
  - Builds a safe recipe from ingredients the user already has.
  - Keeps an offline grocery checklist.

The UI follows the "SafePlate Design System Document" project made in
Google Stitch (colors, typography, spacing, card styles, and screen layouts).


2. TECH STACK
--------------------------------------------------------------------------------
  - Flutter (Dart 3.13+), Material 3
  - google_fonts        : Plus Jakarta Sans (headings) and Inter (body text)
  - shared_preferences    : saves setup status, conditions, guides, hydration,
                            kitchen, and market list
  - flutter_secure_storage: encrypted storage for the Gemini API key (with
                            automatic migration from plain SharedPreferences)
  - http                : calls Gemini REST API with JSON Structured Outputs
  - image_picker        : camera/gallery photo capture for label & menu scans
  - speech_to_text      : hands-free voice input on Android
  - State management    : one ChangeNotifier (SafePlateState) with
                          ListenableBuilder; no extra state package


3. PROJECT STRUCTURE
--------------------------------------------------------------------------------
  assets/images/logo.jpg              App logo & Android launcher icon source
  lib/
    main.dart                         App entry; loads saved settings, then
                                      shows Setup or the main app
    models/safeplate_models.dart      Data classes (guides with isQuickItem &
                                      safePortionTip, verdicts, recipes,
                                      market items, meal ideas, etc.)
    state/safeplate_state.dart        All app state, food analysis rules,
                                      sample data, and saving to
                                      SharedPreferences
    theme/safeplate_theme.dart        5 color themes, spacing, radii, and
                                      typography tokens
    widgets/safeplate_widgets.dart    Shared UI parts (cards, buttons, chips,
                                      verdict badge, input style)
    services/connectivity_probe*.dart Online/offline check (mobile/desktop
                                      and web versions)
    services/gemini_service.dart      Gemini API client with JSON Schema
                                      Structured Outputs & key verification
    screens/                          All screens (see section 4)
  test/widget_test.dart               Widget and persistence tests


4. SCREENS
--------------------------------------------------------------------------------

4.1 First-Time Setup  (first_time_setup_screen.dart)
    Shown only the first time the app opens.
    - Health Profile: age, health condition chips (+ Add Other for custom
      conditions), and a 3-step vegetable preference slider
      (Loves Veggies / Minimal / No Veggies).
    - Local Availability: city/location field.
    - AI Engine: Gemini API key field with show/hide toggle.
    - Medical Disclaimer Gate: required acknowledgment confirming SafePlate
      provides general dietary guidance, not medical diagnosis or treatment.
    - "Start Checking Food" saves the profile and opens the main app.
      "Skip for now" opens the main app without saving the entered fields.
    After this, the setup screen does not appear again (saved in
    SharedPreferences).

4.2 Main Navigation  (main_shell.dart)
    Bottom navigation bar with 4 tabs: Home, Condition Guide, Saved, Settings.

4.3 Home  (home_screen.dart)
    - Header with a profile summary pill (tap to open Settings) and location.
    - Offline banner with a Retry button when the device has no internet.
    - "What do you want to eat?" form: dish name, side dish/drink, extra
      details, and portion size (Small Snack / Regular / Large Meal).
      "Check Dos, Don'ts & Calories" opens the Food Safety Result.
      "Scan Label, Menu or Stall" lets you take or upload a photo of a
      nutrition label, packaged food, or menu for multimodal Gemini checking.
    - Conflict Filter banner showing which conditions are checked together.
    - Daily Hydration card: progress bar out of 8 glasses, +1 Water,
      +1 Buko Juice, and Log Coffee/Soda.
    - "Need safe meal ideas?": 4 categories (Safe Breakfast, Light Lunch,
      Gentle Dinner, Soothing Snacks). Each opens a list of dishes.
    - Shortcuts to My Kitchen and Market List.

4.4 Safe Meal Ideas  (safe_meal_ideas_screen.dart)
    A list of 4 dishes for the chosen category, each with a short description,
    calories, and side dish. Tapping a dish opens its Food Safety Result with
    ingredients and cooking steps.

4.5 Food Safety Result  (food_safety_result_screen.dart)
    - Dish title, verdict badge, and calorie/portion pill.
    - For standalone fruits, drinks, and snacks (isQuickItem == true), shows
      a streamlined "Quick Fruit / Snack Check" layout with a SAFE PORTION TIP
      highlight card, The Dos & Don'ts, and Local Smart Swap (hiding Ingredients
      and How to Cook It).
    - The Dos card and The Don'ts card (each Don't shows a conditionTag pill
      such as "High Sodium • High Blood Pressure" or "High Acid • GERD").
    - Local Smart Swap card.
    - Ingredients card and How to Cook It card (for cooked meals).
    - Check a Side Dish or Drink: quick safe / moderation check.
    - Bookmark button, Regenerate, and Save Guide Offline.

4.6 Condition Care Guide  (condition_care_guide_screen.dart)
    - Tabs show only the user's active conditions. If a condition is removed
      in Settings, it also disappears here.
    - For the selected condition: Dos (safe everyday foods), Don'ts (foods and
      drinks to cut out), Recovery Habits, and "When to See a Doctor
      Immediately" warning signs.
    - + Add Condition, refresh button, and an offline status strip.
    - Empty state message when no conditions are active.

4.7 Saved Guides  (saved_guides_screen.dart)
    - Search box and filter chips (All, Safe, Moderation, Avoid, UTI, Acidic).
    - List of saved food guides. Tapping one opens its full result.

4.8 Profile & Settings  (profile_settings_screen.dart)
    - Appearance & Theme: 5 themes
        * Emerald Light    - default light theme
        * Midnight Dark    - dark mode
        * High Contrast    - black background, white text, strong outlines
        * Botanical Floral - soft rose and plum colors
        * Ocean Breeze     - light blue coastal colors
    - Text Size (Near-Sighted): slider from 100% to 150% that enlarges text
      across the whole app.
    - Health & Diet Preferences: age, active conditions (swipe left to remove,
      with a 10-second Undo), add custom condition, vegetable preference,
      location, and Explanation Language (Simple English, Taglish (Warm &
      Simple), or Tagalog for both UI labels and generated food advice).
    - Gemini API Configuration: live Online / Offline / Checking status pill,
      API key field, Test Key button, and model selector.
    - Local Storage Controls: Export Saved Guides (JSON) and
      Clear Local History.

4.9 What's in My Kitchen?  (whats_in_my_kitchen_screen.dart)
    - Add or remove ingredients you already have.
    - Shows which conditions and vegetable preference are respected.
    - "Generate Safe Recipe & Calories" creates a recipe with a title,
      calories, an Ingredients card, and a step-by-step How to Cook It card.
    - "+ Add Missing Items to Market List" adds items and opens the list.

4.10 Safe Market List  (safe_market_list_screen.dart)
    - Grocery checklist grouped by Proteins, Drinks & Hydration, and
      Pantry Staples. Checked items are crossed out.
    - "+ Add Custom Item" with a category picker.


5. WHAT IS SAVED ON THE DEVICE
--------------------------------------------------------------------------------
Saved in encrypted secure storage (FlutterSecureStorage):
  - Gemini API key (migrated automatically from older plain SharedPreferences)

Saved with SharedPreferences (kept after closing the app):
  - Whether first-time setup is done
  - Selected Gemini model
  - Age, location, vegetable preference
  - Selected theme, text size, and response language & tone
  - Active and custom health conditions
  - Saved guides and bookmarks (stored as JSON)
  - Daily hydration count with date stamp (auto-resets to 0 after midnight)
  - Kitchen ingredients list
  - Market list items and check marks (stored as JSON)

NOT saved (reset every time the app restarts):
  - Generated kitchen recipe output (regenerated on tap)


6. HOW TO RUN
--------------------------------------------------------------------------------
  flutter pub get
  flutter run

  To run checks:
  flutter analyze
  flutter test


7. LIMITATIONS
--------------------------------------------------------------------------------
  1. OFFLINE FALLBACK USES KEYWORD RULES. When online with a valid Gemini API
     key, SafePlate calls Gemini (gemini-2.5-flash / gemini-2.5-pro) using
     JSON Schema Structured Outputs to catch hidden triggers (like sodium in
     patis/soy sauce for High Blood Pressure) and detect standalone fruits,
     drinks, or snacks (isQuickItem + safePortionTip). When offline or without
     a key, it automatically falls back to local rules in safeplate_state.dart
     covering common Filipino fruits/snacks (mangga, saging/saba, pinya,
     pakwan, papaya, buko, dalandan, pandesal, kakanin, chicharon, kape) and
     Filipino dishes (adobo, sinigang, sisig, tinola, nilaga, lugaw, pancit,
     daing/tuyo).

  2. "Test Key" checks both internet connectivity and sends a lightweight GET
     request to the Gemini models endpoint to verify the key with Google.

  3. The model selector switches between gemini-2.5-flash and gemini-2.5-pro
     for live Gemini calls; it has no effect in offline fallback mode.

  4. Calories are AI or rule-based estimates, not lab-measured nutrition data.

  5. Built-in care guides cover all 4 flagship conditions: UTI, Kidney Stones,
     Acidic / GERD, and High Blood Pressure (with DASH/sodium guidance,
     patis/bagoong swaps, and hypertensive crisis red flags). Only custom
     user-added conditions (e.g. Gout) use the generic fallback guide.

  6. Core user data (conditions, saved guides, hydration, kitchen ingredients,
     and market list) is stored in SharedPreferences, while the generated
     kitchen recipe card resets until you tap Generate again.

  7. Hydration is capped at 8 glasses (250 ml per glass) and resets to 0
     after midnight via its saved date stamp. Logging coffee/soda only shows
     a message.

  8. "Export Saved Guides (JSON)" only shows a message; no file is created.

  9. The Gemini API key is stored in encrypted device storage via
     flutter_secure_storage (and any older plain-text key in SharedPreferences
     is automatically migrated and deleted).

 10. Location is only shown in text and recipe descriptions. The app does not
     look up real local stores, prices, or ingredient availability.

 11. The online/offline check uses a DNS lookup (mobile/desktop) or the
     browser's online flag (web). It does not refresh automatically when the
     network changes; use Retry, Test Key, or the status pill.

 12. Food content is tuned for Filipino dishes and ingredients
     (e.g. buko, bangus, sinigang, Virac, Catanduanes).

 13. Removing a condition in Settings only turns it off; the built-in
     condition names stay in the list used by First-Time Setup.

 14. Supports Simple English, Taglish (Warm & Simple), and Tagalog for both
     UI labels and generated food safety advice.

 15. Tests cover the main user flow and settings persistence; there are no
     tests for every screen or for real devices.


8. MEDICAL DISCLAIMER
--------------------------------------------------------------------------------
SafePlate gives general food guidance only. It is NOT a medical device and does
not diagnose or treat any illness. Diet changes cannot treat an active
infection or a serious blockage. Always follow your doctor's advice, and get
medical help right away if you have fever, severe pain, blood in your urine,
chest pain, or trouble swallowing.

================================================================================
