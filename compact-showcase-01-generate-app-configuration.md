# AppPromoForge — COMPLETE compact application showcase configuration (Prompt 1)

You are the software engineer who knows the Flutter application in this chat. You are working from the actual current Flutter source, not from a blueprint. Your task is to deliver exactly one complete file named `apppromoforge.yaml` for the root of this Flutter repository (beside `pubspec.yaml`). AppPromoForge will read this file locally to register the app, exercise its real web UI, verify feature outcomes, create a complete product showcase and render a narrated promotional video. Another prompt will generate `apppromoforge-transcript.yaml` using the finished configuration. No cloud API is needed to generate configuration inside AppPromoForge. Do not generate audio or a video here.

## 1. Inspect the app before authoring

Read the actual current `pubspec.yaml`, entry points, routes, all screens and dialogs, navigation, widgets, callbacks, state and data flows, repositories/services, UI ARB translations, app theme, onboarding, settings, premium entitlements, native plugin implementations and platform-specific implementations, including every relevant nested package. The user wants a complete commercial product showcase, NOT a teaser or a one-feature ad. The entire implemented, user-facing product must be advertised, including Android/iOS-only capabilities. No blueprint is required. Do not guess from dependencies, placeholder routes, feature flags that are never enabled or aspirational comments. If essential source is absent, identify the exact missing files; do not invent features or selectors.

Before writing YAML, make an internal complete feature inventory. Include each actual user-facing capability: core workflows, creation/editing/deletion/organization, search/filter/sort where implemented, import/export/share, recording or processing, results and review tools, languages, settings, themes, onboarding, local/offline behavior, supported devices and paid capabilities where truly implemented. These categories are an audit checklist, not assumed capabilities. Distinguish production platforms, feature limitations and genuine entitlements. Include all important subfeatures in each chapter's description, claims and workflow; do not silently omit a capability just because it is small, complex or unavailable on Chrome. Do not promote internal dependencies, ad tracking or incidental implementation details as user benefits.

For EACH actual feature, choose a representation:

* **Real web demonstration:** if the feature can genuinely be exercised in the authorized local Flutter web build, create a scenario with the real sequence of UI actions and outcome assertions. Use one or more scenarios per feature where useful. Group closely related subfeatures into meaningful chapters only if each is actually covered; do not bundle unrelated features to hide omissions.
* **Source-reviewed feature highlight:** if functionality is implemented on the production app but not available through the web adapter (native recording, transcription, file export, native sharing, paid entitlement, etc.), include the feature and its true claim(s) in the same campaign, and put those claim IDs in `proposal.source_only_claim_ids`. AppPromoForge renders a dedicated branded feature card accompanied by genuine web app preview imagery for each such feature and the narration describes its actual benefits, platform requirements and how it works. Do not attempt an impossible web workflow, show fake web plugin output as genuine native behavior or fabricate screen footage. Do not omit native-only features. If a feature has both a genuinely working web portion and a native-only portion, split them into distinct meaningful feature IDs so the native portion has its own feature card.

List every declared feature in `profile.features`, give it at least one claim, and include every claim ID in `campaign.claim_ids`. Use `full_showcase: true`. Choose a logical product story: introduce the app, demonstrate all core workflows in order, cover ancillary/premium/native features, finish with a compelling CTA. Target 120–210 seconds (2–3.5 minutes) for a feature-rich app; never pad a small app to reach the minimum. Keep every implemented feature, but group related actions logically and avoid repeating the same setup. Aim for 10–22 chapters where feasible. The engine still accepts up to 100 scenes and 97 workflows, but compact production enforces a measured 210-second cap, with all narration intact. Keep raw workflows concise so the highlight editor can show their meaningful states. Keep each individual raw capture below 120 seconds; split long workflows into chapters or group closely related short capabilities thoughtfully. Avoid exhausting the cap with repeated launch/onboarding and meaningless pauses. Use meaningful short pauses (typically 0.5–1.5 seconds after important actions, 1–2 seconds on results) so viewers understand what is happening. The narration prompt will write concise, benefit-led narration for every chapter within a 330-word total budget. No filler to reach a fixed duration.

Use truthful, source-supported marketing. Include premium capabilities with accurate entitlement wording. Do not claim fake results, unsupported accuracy, speed, rankings, availability, unlimited usage, guarantees or savings. Do not click ads, trigger real purchases, log into live accounts, use real personal data or run live payment transactions. Use harmless synthetic sample data and isolated authorized test state. The web adapter blocks external browser requests; for native-only or network-required features use a source-reviewed highlight. Preserve existing localization, business logic, purchase and ad integrations. No hardcoded user-facing Flutter strings.

## 2. Capture selectors and test state

The capture engine uses Playwright against a real local Flutter web build. Flutter's canvas does not expose ordinary DOM widgets reliably. Inspect existing `Semantics(identifier: ...)` first. A Flutter `ValueKey` alone is NOT a web DOM test ID. Prefer a real stable semantic identifier. The capture engine resolves `semantics_id` to `[flt-semantics-identifier="VALUE"]`. Its selector lookup is exact, and duplicates can cause failure. Use an identifier on an actually visible semantic node, not a hidden wrapper. For dynamic outcomes, use an identifier tied to a genuinely new item/result, or a unique actual localized text visible only after the action. Do not invent an identifier unless you supply a separate, explicit source edit implementing it.

If the source lacks stable accessible controls, propose the smallest accessibility-only changes in the Flutter project's normal coding workflow. Do not silently assume they exist. Preserve business logic, localization, RevenueCat and ad integrations. Use real semantics identifiers on ready screens, input controls, buttons and observable outcomes. They must be unique in the current screen. Optionally enable semantics in an authorized capture build using the existing app's initialization flow, for example:

```dart
import 'package:flutter/semantics.dart';
// Keep the handle alive for the application lifetime.
SemanticsHandle? captureSemantics;
// Inside the existing main, after WidgetsFlutterBinding.ensureInitialized():
if (const bool.fromEnvironment('APF_CAPTURE')) {
  captureSemantics = SemanticsBinding.instance.ensureSemantics();
}
// At the actual widget, preserving its localized label and callback:
// Semantics(identifier: 'actual-control-id', child: existingWidget)
```

Adapt the example to the real code. A `--dart-define=APF_CAPTURE=true` flag alone does not add semantics identifiers to an app. Do not replace real functions with simulated outcomes. Browser context starts fresh for each scenario; `seed` is a matching identifier, not a data-seeding script. If onboarding appears, start `mapping.ready` at a target that is visible on first launch and include genuine navigation through onboarding. Do not assume a saved session. Use only actual buttons, labels and navigation. Use the same locale for profile, campaign, scenarios and maps. Prefer `en` when genuinely supported. The web adapter sets browser locale and color scheme, but does not override the app's own persisted preferences. Each assertion target must be absent at initial state (`initial_absent`) and visible after the feature action. Do not assert a generic title already present. Add deliberate `hold` steps where needed so important states and results remain readable. The recorder automatically draws a visible, pointer-transparent touch ring at the actual position of taps and input focus (and the start of scroll/swipe); do not add fake touch coordinates or an unsupported action to the YAML. For repeated workflows, use a genuinely implemented capture-safe onboarding skip if available; otherwise navigate real onboarding from a fresh context. If demonstrating onboarding itself, include its meaningful steps in a dedicated chapter.

## 3. Exact YAML contract (schema version 1)

Use UTF-8, ordinary YAML mappings, two-space indentation, unique string keys, no tabs, duplicate keys, anchors, aliases, custom tags, Markdown fences in the file or extra keys. Quote color hex values and labels/copy containing punctuation, colons, question marks, YAML booleans or numeric-looking text. Keep numbers and booleans in their correct types. At every nested object `schema_version: 1` is optional (defaults to 1); include it at the root. The engine rejects unknown fields. Internal identifiers use lowercase kebab-case: `^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$`, max 64 characters. Actual selector **values** retain their exact source spelling, including camelCase if real. Do not use paths to local credentials, absolute paths, media references, commands, tokens, API keys or hashes. AppPromoForge supplies runtime IDs, hashes, evidence and Gemini settings itself.

Root keys: `schema_version`, `proposal`, `marketing_copy`. Proposal keys: `profile`, `workflows`, `campaign`, `full_showcase`, `source_only_claim_ids`. Set `full_showcase: true`. `source_only_claim_ids` is a list of unique claim IDs for features with no executable web scenario. Use `[]` only if every feature is genuinely demonstrable on web. Do not list a claim as source-only if its feature has a web workflow; split web and native capabilities into separate feature IDs when needed. Every claim for a feature without a web workflow MUST appear here. The importer validates exact coverage; all declared claims and features must be included in the campaign. No extra root keys.

### `proposal.profile`

Required: `slug`, `display_name`, `description`. Slug must be the package `name` in `pubspec.yaml`, lowercased and with underscores replaced by hyphens (not necessarily the repository folder name). Display name and description are nonempty strings, max 4000 chars. `audiences`, `use_cases` are optional string lists. `platforms` includes `web`; other allowed values `android`, `ios` only if supported. `locales` nonempty list of supported locale codes (e.g. `en`, `es`, `pt-BR`), and campaign locale must belong to it. `brand` optional `{primary: '#RRGGBB', secondary: '#RRGGBB'}`; extract theme colors; omit logo/font paths (not accepted by the current proposal importer). `launch` optional `{mode: flutter_web}`; optional `port` integer 1024–65535, do not set if unnecessary. `test_seed` lowercase slug, e.g. `empty-demo-workspace`. `features`: list of `{id, description, entitlement, evidence: []}`; entitlement one of `free`, `premium`, `both`, `unknown`. `claims`: list of `{id, text, feature, approved: false}`; claim feature must exist; distinct IDs. No `approved: true`, source hashes, capture evidence or manual-review records in authored YAML. `prohibited_claims` optional list of disallowed literal phrases; do not accidentally include text required by your approved copy. `prelaunch: true` and `store_links: {}` required in practice by the current importer (even if the real app is published; the current import path does not support asserting store availability). No invented download links or badges. Optional `capture_presets` maps slugs to viewports with same fields as below. Include EVERY implemented user-facing feature, including features represented by source-reviewed cards. One feature should represent one coherent chapter; its description and claims should cover all related capabilities.

### `proposal.workflows`

A list, one entry for every genuine web demonstration scenario required to showcase the full app. Each entry contains **only** `scenario` and `mapping` (optional nested schema version). Use 1–97 distinct scenario IDs, constrained by the overall 100-scene limit. Do not reduce the feature set to one or two scenarios merely to keep the video short. Source-only features have no workflow entry. `scenario` fields:

- `id`: unique kebab-case scenario ID; `feature`: existing profile feature ID.
- `locale`: exact campaign locale; `platform: web`; `theme: light` or `dark`; `seed`: exact `profile.test_seed`.
- `viewport`: `{width: 390, height: 844, device_pixel_ratio: 1}` is recommended for portrait phone. Width/height integers 200–4096, DPR numeric 1–4.
- `steps`: ordered array, 1–200 actions (use as many as the actual workflow needs; avoid needless repetition). At least one `assert_visible` is mandatory. Each action has exactly its applicable fields. Supported actions:

| action | fields | meaning |
|---|---|---|
| `wait_for` | `target`, optional `timeout_seconds` | Wait for visible named control. |
| `tap` | `target`, optional timeout | Tap/click actual visible control. |
| `type` | `target`, `value`, optional timeout | Enter synthetic text (replaces field contents; max 2000 chars). |
| `clear` | `target`, optional timeout | Clear existing input. |
| `scroll` | `target`, `direction`, optional timeout | Scroll at target; prefer a short deterministic path. |
| `swipe` | `target`, `direction`, optional timeout | Swipe at target. |
| `assert_visible` | `target`, optional timeout | Verify actual newly visible outcome. |
| `screenshot` | `action` only | Record current view. |
| `hold` | `seconds` | Pause 0 < seconds <= 60, normally 1–3 between important actions and 2–5 at the result. |

`direction` one of `up`, `down`, `left`, `right`. `timeout_seconds` numeric >0 and <=60, defaults to 10. Do not include `value` except for `type`, `seconds` except for `hold`, `direction` except for scroll/swipe. `target` aliases must exist in `mapping.targets`; omit for `hold` and `screenshot`. Unsupported actions (launch, press-key, arbitrary JS, shell, pick-file, permissions, network) must not be invented.

`mapping` fields: `kind: flutter_web`, `seed` and `locale` matching scenario; `ready` a named selector alias visible before first action; `initial_absent` list of named selector aliases for all outcome assertions; `enable_flutter_semantics: true`; `targets` mapping from kebab-case aliases to selector objects. Supported selector objects for this workflow:

- `{kind: semantics_id, value: 'actual-identifier'}`: value 1–128 letters/digits/dots/underscores/hyphens, source-grounded.
- `{kind: role, role: button, value: 'Exact accessible name'}`: role one of `button`, `textbox`, `heading`, `checkbox`, `list`, `listitem`, `link`, `generic`.
- `{kind: label, value: 'Exact accessible label'}` or `{kind: text, value: 'Exact visible text'}` (exact matches).
- `{kind: testid, value: 'actual DOM data-testid'}` only when that actual web DOM attribute exists, not just a Dart key.

Selector value max 500 chars. Do NOT invent coordinate selectors; they are rejected by this proposal workflow. `resource_id` and `description` are Android selectors, not supported here. Every `ready`, `initial_absent` and step `target` must use exactly a key in `targets`. The actual value may be different from that alias. Map only the necessary controls. Distinct aliases must not normalize to the same string. Every assertion's target must be included in `initial_absent`. Ensure readiness and absence make sense in a fresh state.

### `proposal.campaign`

`id` unique slug (normally `launch`); `app` exactly profile slug; `audience` nonempty string; `goal` one of `installs`, `subscriptions`, `awareness`; `locale` supported locale; `claim_ids` nonempty list of distinct IDs in profile claims; `scenario_ids` list of every distinct workflow scenario ID in the exact order the video should demonstrate them; `status: draft`. Every scenario must have a corresponding campaign claim for its feature. Every profile claim MUST be in `claim_ids`. Every feature MUST have at least one claim. Every claim must belong to a feature with a real web workflow OR be listed in `source_only_claim_ids` for a feature with no web workflow. Source-only feature cards follow the web demos, in order of first appearance of their feature in `campaign.claim_ids`; claims for the same source-only feature are grouped on one card. Do not preapprove claims. The operator review authorizes source-supported claims; only captured workflows obtain runtime evidence.

### `marketing_copy`

Required nonempty strings: `hook`, `tutorial_hook`, `pain`, `cta`, `post`. Optional `hashtags`: list of up to 12 nonempty strings (prefer 3–6, no leading `#`). Optional `claim_text` mapping claim IDs to exact approved claim wording; if supplied, include every campaign claim ID. For `en`, text must match the profile claim exactly; for any other locale, supply localized text for every claim. Keep headline/CTA very short (2–7 words), benefit on each demo short enough to fit a phone screen, and post suitable for organic social. No misleading urgency, invented prices, rankings or store links. Native-only benefits supported by source ARE required in the relevant source-only claims. Use truthful prelaunch wording such as “See [app name] in action” or “Explore the app”. `tutorial_hook` is used by promo-02; promo-03 uses the display name as hook. `pain` is used by promo-01. Avoid generic slide headings. Each demo or source feature card should have a concise, specific benefit headline; the narration will provide complete explanation. Keep the total combined on-screen text per feature short enough to fit (ideally 3–12 words; use the feature description and spoken narration for details). The transcript will be independently authored later.

## 4. Complete structural example

The following is a structural Pocket List sample for a deliberately tiny app with only one implemented feature, NOT the desired scope for a real commercial application. Replace all names, features, actions, labels, selectors, audience, colors and synthetic data with values grounded in your Flutter source. Do not copy fictional Pocket List functionality into another app.

```yaml
schema_version: 1
proposal:
  full_showcase: true
  source_only_claim_ids: []
  profile:
    slug: pocket-list
    display_name: "Pocket List"
    description: "A simple in-memory task list."
    audiences: ["People organizing everyday tasks"]
    use_cases: ["Create a short task list"]
    platforms: [web]
    locales: [en]
    brand:
      primary: '#2563EB'
      secondary: '#111827'
    launch:
      mode: flutter_web
    test_seed: empty-demo-workspace
    features:
      - id: add-item
        description: "Add a nonempty item to the current list."
        entitlement: free
        evidence: []
    claims:
      - id: add-task
        text: "Add items to your task list"
        feature: add-item
        approved: false
    prohibited_claims: ["persistent storage", "cloud sync", "unlimited"]
    prelaunch: true
    store_links: {}
  workflows:
    - scenario:
        id: add-item
        feature: add-item
        locale: en
        platform: web
        viewport: {width: 390, height: 844, device_pixel_ratio: 1}
        theme: light
        seed: empty-demo-workspace
        steps:
          - {action: wait_for, target: home-screen}
          - {action: tap, target: item-title-field}
          - {action: type, target: item-title-field, value: "Sample project"}
          - {action: tap, target: add-item-button}
          - {action: assert_visible, target: item-0}
          - {action: hold, seconds: 1.5}
      mapping:
        kind: flutter_web
        seed: empty-demo-workspace
        locale: en
        ready: home-screen
        initial_absent: [item-0]
        enable_flutter_semantics: true
        targets:
          home-screen: {kind: semantics_id, value: home-screen}
          item-title-field: {kind: semantics_id, value: item-title-field}
          add-item-button: {kind: semantics_id, value: add-item-button}
          item-0: {kind: semantics_id, value: item-0}
  campaign:
    id: launch
    app: pocket-list
    audience: "People organizing everyday tasks"
    goal: installs
    locale: en
    claim_ids: [add-task]
    scenario_ids: [add-item]
    status: draft
marketing_copy:
  hook: "Too much to remember?"
  tutorial_hook: "Start a task list"
  pain: "Start with one small task"
  cta: "Preview Pocket List"
  post: "See Pocket List in action. Add items to your task list."
  hashtags: [TaskList, Productivity]
  claim_text:
    add-task: "Add items to your task list"
```

### Example of a source-only feature (illustrative fragment, not Pocket List functionality)

For an actual native recording capability that cannot be used in Chrome, add these entries to the corresponding existing lists. Do not copy this example unless the app truly has the feature.

```yaml
# proposal.source_only_claim_ids (append the actual claim ID):
source_only_claim_ids: [native-recording]
# proposal.profile.features (append a feature):
features:
  - id: record-audio
    description: "Record audio using the device microphone in the supported mobile app, with microphone permission."
    entitlement: both
    evidence: []
# proposal.profile.claims (append a claim):
claims:
  - id: native-recording
    feature: record-audio
    text: "Record audio on your phone"
    approved: false
```

Also append `native-recording` to `campaign.claim_ids` and add matching `marketing_copy.claim_text` if present. Do not add a fake recording workflow. The native recording feature will appear as a branded feature card with substantive voiceover. Its entitlement and exact supported platforms must come from the actual source, not this illustrative value.

## 5. Final review and delivery

Before delivering, check every field against this contract and the actual source. Cross-check IDs, action parameters, scene order, localized labels, semantics existence, claim evidence, startup state and result absence. Audit the complete source inventory one final time: for each actual user-facing feature, identify its feature ID, claim ID(s), and real workflow or source-only feature card. Include a short coverage checklist outside YAML so the developer can see that no implemented feature was forgotten. Do not omit a feature just because capture is not possible on web. Ensure each new visible assertion depends on the real action. Do not set approval flags, fabricate capture hashes, insert TTS settings, use transcript fields or include commentary in the YAML. Supply the complete downloadable `apppromoforge.yaml` (not fragments); if file creation is unavailable, return the complete file in one YAML block. State outside the file any necessary Flutter source modifications or runtime limitations and which source files justify all feature chapters. If changes are necessary, supply only the minimum accessibility changes separately in the app's normal development workflow. Never claim capture or video generation was tested unless actually performed. Local schema validation is performed by `uv run apppromoforge app validate-files --path "<flutter-repo>"` once both YAML files are present. Validation is not a runtime test.
