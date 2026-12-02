# Crave — Product Requirements Document

## 1. Purpose and evidence

This PRD describes the product evidenced by the 57-screen Crave iOS design reference at `~/Projects/design_all/crave/crave_design/Crave iOS design, 57 screens.html`. It is a product/design specification, not a promise that every depicted flow is technically validated. The HTML is the authority for visual intent; the copy and interactions shown there are the strongest available product evidence.

Evidence labels used below:

- **Confirmed in reference** means explicitly represented by screen content, controls, or explanatory copy.
- **Assumption** means necessary to describe a likely behaviour but not fully specified in the HTML.
- **Open question** means product or technical direction must be decided before relying on it.

The current repository implements Launch and Welcome, a four-destination shell, Cookbook with local recipe storage, an Add recipe sheet, link import from Schema.org recipe data and parseable YouTube descriptions, camera/gallery OCR on iOS and Android, clipboard entry, and the staged manual recipe flow. Unsupported links can be stored locally. Collections currently start empty and use in-memory state; Shopping and Profile remain placeholders. See [ARCHITECTURE.md](ARCHITECTURE.md) and [PROJECT_GUIDELINES.md](PROJECT_GUIDELINES.md) for implementation boundaries.

## 2. Product overview and vision

Crave is a personal recipe cookbook for collecting recipes, organizing them, cooking from them, and preparing shopping lists. The reference presents a warm, tactile cookbook visual language with privacy-forward local storage messaging. It supports several ways to bring recipes into the cookbook: writing one, pasting text, saving a link, scanning a page, and choosing a screenshot.

**Vision evidenced by the reference:** make recipes easy to keep and use at home, including recipes from websites, video descriptions, handwritten or printed pages, and messages, while keeping recipes on the user's device.

## 3. Problem statement

Recipes arrive in different formats and are difficult to keep together and use while cooking. Crave's design proposes one place to save them, find and group them, scale ingredient amounts, follow cooking steps with timers, and build a shopping list.

## 4. Objectives

1. Let a user add and retain recipes from the input methods shown in the design.
2. Make saved recipes findable through search and collections.
3. Present ingredient amounts and method steps in a readable recipe view.
4. Support scaling, cooking mode, timers, personal notes, and a shopping list.
5. Give users visible control over preferences, permissions, backup, export, recovery, and deletion.
6. Preserve the reference's light and dark visual language and iOS-oriented interaction patterns.

These are design-derived objectives; success metrics, adoption targets, and release criteria have not been supplied.

## 5. Intended users

The design depicts an individual home cook who collects recipes from varied sources, cooks from a phone, adjusts servings, and may keep personal notes. It also depicts importing family or personal recipes and sharing/printing/exporting recipes.

**Not established:** age range, accessibility needs beyond standard product obligations, household collaboration, professional kitchen use, account requirements, or market/geographic scope.

## 6. Core journeys

### 6.1 First use and recipe capture

The welcome screen explains the cookbook's value and local-storage claims. A user can start adding a recipe and choose a link, scan, photo, pasted text, or manual entry path. Manual entry is a five-step flow: recipe details, method, yield, review, and optional cover photo. A user can save despite a missing amount, with a prompt to fix it later.

**Implemented in the current app:** Launch displays the Crave mark, then automatically replaces itself with Welcome after one second. Welcome presents its benefit rows and Get started action. Cookbook shows the selected empty state and offers Add a recipe and Paste a link entry actions. The Add recipe sheet routes its supported link option to a URL field; valid URLs can be saved locally. Link conversion, fetching, full recipe storage, and scan/photo/text/manual entry remain unimplemented. The Welcome statement that recipe data stays on-device and links are fetched online remains broader than the current implementation: only saved URLs are currently stored locally, and no link fetching occurs.

### 6.2 Find and organize recipes

From Cookbook, a user can search by recipe or ingredient, view a daily pick and recently added recipes, open collections, enter a collection, create/rename/delete a collection, and add recipes to a collection. The design includes empty and no-results states.

### 6.3 Cook and shop

From recipe details, a user can adjust portions and units, add ingredients to Shopping, or start Cooking mode. Cooking mode shows a step, timer controls, an always-on display claim, and previous/next actions. Completion offers a note action. Shopping groups items by category and supports checking items and adding an item manually.

### 6.4 Manage personal cookbook data

Profile exposes preferences, backup and restore, saved links, and recently deleted recipes. The design shows local backups to Files or iCloud Drive, recovery within a stated 30-day period, duplicate detection, offline messaging, recipe export, and explicit camera/photos/notification permission explanations.

These journey sequences are inferred from the screen content and controls. Exact route transitions and interruption behaviour are open until specified in implementation.

## 7. Feature inventory and functional requirements

| ID | Feature | Requirements evidenced by reference |
|---|---|---|
| F-01 | Welcome | Explain recipe keeping, scaling, and cooking support; offer a start action and local-data messaging. |
| F-02 | Cookbook home | Show greeting, search, featured recipe, recently added recipes, and primary tab navigation. Include empty-cookbook state. |
| F-03 | Search | Search by recipe or ingredient; show recent searches and matching results; allow cancel/clear; show a no-results state. Search matching/ranking is unspecified. |
| F-04 | Recipe list actions | Support swipe-to-favourite and swipe-to-delete with a temporary Undo affordance; long press exposes favourite, edit, share, add to collection, and delete. |
| F-05 | Collections | List collections and recipe counts; open a collection; add recipes; create, rename, and delete collections. Confirm deletion semantics before implementation. |
| F-06 | Recipe capture | Offer link, scan, photo/screenshot, pasted text, and manual writing paths. |
| F-07 | Link import | Accept a URL, show a detected recipe preview/source, convert recipe or save link only, display progress and failure/no-recipe outcomes, and permit cancellation. Design copy says link page text is fetched online. |
| F-08 | Scan and photo import | Explain camera/photo access, scan a page, present crop corners and detected text for review, use/retake scan, and offer settings/paste alternatives when access is off. |
| F-09 | Text import | Accept pasted recipe text, offer clipboard paste, convert to a recipe, and display an on-device reading state. Exact parsing rules are not specified. |
| F-10 | Manual recipe creation | Five stages: recipe metadata, ingredients, method, yield, review, and cover-photo choice. Add/remove ingredient and method rows; attach optional timers to steps; permit save with incomplete amounts. |
| F-11 | Recipe details | Show category/time, title, portion-scaled ingredient list, method, and actions to start cooking or add ingredients to shopping. |
| F-12 | Serving and unit adjustment | Change portions/batches/items; display recalculated quantities; offer Metric and US cups; preserve the original yield. The precise conversion and scaling rules are open. |
| F-13 | Cooking mode and timers | Show step progress, instructions, timer, pause, +1 minute, cancel, previous/next, ingredient access, and a screen-stays-on state. A completed timer may notify on the lock screen when permitted. |
| F-14 | Cooking completion and notes | Show completion and cooked-for yield; allow a note; edit/save personal notes with privacy/printing copy. |
| F-15 | Shopping list | Add recipe ingredients and manual items; display source recipe/yield and grouped categories; check items off; show an empty state. Item persistence, aggregation, and clear behaviour are unspecified. |
| F-16 | Export/share/print | Preview recipe and yield; toggle inclusion of photograph and personal notes; offer PDF export, share, and print. Output formatting and supported destinations are unspecified. |
| F-17 | Profile/preferences | Set a name for the greeting; choose System/Light/Dark appearance, Metric/US cups, default portions, keep-screen-on, and timer notifications. |
| F-18 | Backup and restore | Show last-backup metadata; back up to Files or iCloud Drive; restore from a file; skip recipes already present as described in reference copy. Format, conflict policy, and encryption are unspecified. |
| F-19 | Saved links/offline | Keep links for later conversion; communicate that conversion waits until online; show offline recipes remain usable. Offline editing/sync behaviour is not otherwise defined. |
| F-20 | Recently deleted | Show remaining days, recover a recipe, and permanently delete all. The screen says items are permanently removed after 30 days. |
| F-21 | Duplicate detection | Detect a likely existing recipe and offer open-saved or save-second-copy actions. Matching criteria are unspecified. |
| F-22 | Permissions | Explain why camera, photos, and notifications are requested; show denied/off states with settings and alternate actions. Exact permission timing and platform-specific behavior are open. |

## 8. Screen inventory — all 57 reference screens

The reference canvas is 393 × 852 CSS pixels. Screens 54–57 are dark-mode variants of earlier screens. Labels below preserve the source numbering and names; flow descriptions summarize visible controls and copy.

| # | Reference screen | Visible purpose and interaction evidence |
|---:|---|---|
| 01 | Launch screen | Brand mark on a plain background; no app interaction shown. |
| 02 | Welcome | Product explanation, local-data note, and Get started. |
| 03 | Cookbook home | Greeting, search, featured recipe, recently added, bottom tabs. |
| 04 | Search | Query entry, Cancel, recent searches, matching recipe results. |
| 05 | Swipe actions | Recipe list; swipe to favourite or delete; temporary Undo. |
| 06 | Long-press menu | Context menu: Favourite, Edit, Share, Add to collection, Delete. |
| 07 | Collections | Collection list with recipe counts. |
| 08 | Inside a collection | Collection title/count and recipes in it. |
| 09 | Add a recipe | Choose link, scan, screenshot, pasted text, or write manually. |
| 10 | Paste a link | URL field, detected link/recipe preview, Convert to recipe, Save link only. |
| 11 | Finding the recipe | Cancellable progress for fetching video info, reading description, finding/structuring recipe. |
| 12 | No recipe found | Explain extraction absence; save as link or paste description. |
| 13 | Scan a page | Camera scan view with detected recipe page and hold-still instruction. |
| 14 | Write it yourself | Recipe stage 1: title/category/time and ingredient editing. |
| 15 | Reading your recipe | On-device text-reading progress and Cancel. |
| 16 | Method | Recipe stage 2: edit/reorder steps, add step, attach timers. |
| 17 | Yield | Recipe stage 3: portions/batches/items; save per-portion values. |
| 18 | Review | Recipe stage 4: review missing amount, edit amount, or save now. |
| 19 | Cover photo | Recipe stage 5: camera/library/remove/skip and Save recipe. |
| 20 | Recipe details | Ingredients, method, serving selector, Start cooking, Add to shopping list. |
| 21 | Adjust servings | Serving quantity and unit toggles; show scaled amounts and scaling caveat. |
| 22 | Notification permission | Explain timer-finish alerts; Allow timers or Not now. |
| 23 | Cooking mode | Step, timer controls, screen-on state, ingredient access, previous/next. |
| 24 | Timer on the lock screen | Lock-screen-style timer presentation with step label, app identity, and time. |
| 25 | Finished cooking | Completion, portions cooked, Add a note, Done. |
| 26 | Personal notes | Edit/save private recipe notes; copy says notes can be printed with recipe. |
| 27 | Shopping list | Recipe source/yield, grouped ingredient rows with checkboxes and quantities. |
| 28 | Export recipe | Yield and content preview, photograph/notes toggles, PDF, share, print. |
| 29 | Profile | Your kitchen entry points: name, preferences, backup/restore, saved links, recently deleted. |
| 30 | Preferences | System/Light/Dark, units, default portions, keep screen on, timer notifications. |
| 31 | Backup and restore | Last backup, Files/iCloud Drive copy, back up and restore actions. |
| 32 | Empty cookbook | First-recipe prompt and link/other capture actions. |
| 33 | Deleted, with Undo | Cookbook with deletion confirmation toast and Undo. |
| 34 | Recently deleted | Remaining days, recover per item, delete all permanently. |
| 35 | Offline | Offline message; recipes remain usable; links convert when online. |
| 36 | Duplicate found | Duplicate notice with open existing or save another copy. |
| 37 | Camera permission | Explain scanning use; Continue or Not now. |
| 38 | Photos permission | Explain selected-photo-only access; choose or Not now. |
| 39 | Paste text | Editable pasted recipe text; Convert to recipe or paste from clipboard. |
| 40 | Link import failed | Explain load/no-recipe failure; Try again or Save link only. |
| 41 | Camera access off | Open Settings or paste text instead. |
| 42 | Saved links | List saved URLs, convert controls, and online requirement/privacy copy. |
| 43 | New collection | Name entry; Create or Cancel. |
| 44 | Add shopping item | Item name and amount entry; Add to list or Cancel. |
| 45 | Shopping, empty | Empty message and Add an item action. |
| 46 | Collection, empty | Empty collection explanation and Add recipes action. |
| 47 | Search, no results | Query-specific empty state and spelling/ingredient hint. |
| 48 | Add to collection | Select collections, create new collection, Done. |
| 49 | Collection options | Rename or delete collection; copy says recipes remain in cookbook. |
| 50 | Scan, check and crop | Crop corners, detected text preview, use scan or retake. |
| 51 | Photos access off | Open Settings or paste text instead. |
| 52 | Notifications off | Open Settings or Not now; on-screen timers remain available. |
| 53 | Your name | Name input, Save, Cancel; used in Cookbook greeting. |
| 54 | Cookbook home (dark) | Dark counterpart of screen 03. |
| 55 | Recipe details (dark) | Dark counterpart of screen 20. |
| 56 | Cooking mode (dark) | Dark counterpart of screen 23. |
| 57 | Shopping list (dark) | Dark counterpart of screen 27. |

## 9. Interaction and navigation expectations

- Cookbook, Collections, Shopping, and Profile appear as the primary tab destinations.
- Cookbook is the home destination in the reference. The four bottom tabs recur on the main browsing screens.
- Recipe details are entered from recipe lists/cards and provide paths into cooking and shopping.
- Recipe capture and edit flows are staged; progress labels and next/back/cancel affordances should preserve that staged mental model.
- Profile is the entry point for preferences, backup/restore, saved links, and recently deleted.
- Sheets and context menus are shown for add actions and collection options; destructive actions need the depicted undo or confirmation context.
- Search, import, permission, empty, offline, duplicate, and deleted states must be reachable from their parent flows rather than implemented as disconnected mockups.

The specific route graph, tab-stack behavior, deep links, back-stack restoration, and process-death recovery are **open questions**. See [ARCHITECTURE.md](ARCHITECTURE.md) for the routing boundary.

## 10. State requirements

The reference explicitly includes these states:

- **Empty:** no recipes, no shopping items, empty collection, and no search matches.
- **Loading/progress:** finding recipe from a link and reading pasted/scanned recipe text.
- **Error/blocked:** link fetch failure, no recipe extracted, offline state, permission denied/off, duplicate found, incomplete ingredient amount.
- **Success:** recipe saved, timer finished, cooking finished, backup metadata, deletion with Undo, and successful recipe/collection actions implied by controls.

Every asynchronous operation added during implementation must also have a clear failure and retry/cancel outcome where meaningful. Do not invent backend connectivity or synchronization to explain loading UI.

## 11. Non-functional requirements

### Confirmed or strongly implied

- Recipe data is intended to remain on the device; the design says links are fetched online and recipes stay local.
- Recipe reading is described as happening on the phone and without internet for pasted text.
- Recipes remain usable offline; link conversion waits for connectivity.
- The UI should keep cooking steps readable and support a screen that stays on while cooking.
- The design includes light, dark, and system appearance choices.
- The reference uses a 393 × 852 iPhone-like canvas and iOS interaction cues.

### Requirements to uphold during implementation

- Support text scaling and screen readers; use semantic labels for icon-only actions, meaningful focus order, and sufficient contrast.
- Keep touch targets usable (the reference commonly uses 44 px controls; platform logical-pixel mapping must be verified in Flutter).
- Avoid blocking the UI during import, scanning, backups, or exports. Provide progress, cancellation where shown, and recoverable errors.
- Preserve user-entered recipe content during validation and recoverable failures.
- Respect platform permission decisions and provide a settings route/alternative when access is denied.

These are implementation quality requirements, not proof that current code meets them. Performance budgets, supported OS versions, data-loss guarantees, and security details remain unresolved.

## 12. Platform expectations

The visual source is explicitly an iOS design reference and shows iOS status/lock-screen conventions and iCloud Drive. The repository has Flutter runners for Android, iOS, macOS, Linux, Windows, and web, but their existence does not confirm product support. **iOS is the only evidenced target.** Confirm whether other Flutter targets must be supported and define platform adaptations before implementing platform-specific import, file, notification, and export behaviour.

## 13. Scope and limitations

### In scope from the design

Recipe capture, cookbook browsing/search, collections, recipe details/editing, yield scaling, cooking timers, notes, shopping list, preferences, local backup/restore, saved links, offline messaging, recently deleted, permissions, and recipe export/share/print.

### Not established; do not assume

Accounts, cloud sync, multi-user sharing/collaboration, subscriptions, payments, social feeds, nutrition analysis, meal planning, grocery ordering, AI recommendations, a server API, analytics, or a particular OCR/recipe extraction vendor. The design's Share action and iCloud backup are not evidence of a Crave account or cloud database.

## 14. Assumptions and open questions

### Assumptions for planning only

1. Cookbook records are primarily local because the reference says recipes stay on the device.
2. A saved link can exist without a successfully parsed recipe because the design offers “Save link only.”
3. Recipe metadata, ingredients, methods, yield, notes, and an optional image are needed to represent the visible screens; no canonical data schema is approved yet.
4. The four tabs are persistent top-level destinations.
5. Dark-mode screens are examples of a complete appearance mode, even though only four dark screens are supplied.

### Open product and technical decisions

- What are the persistence format, migration strategy, encryption/privacy guarantees, and backup file format?
- Is link extraction performed by a remote service, direct page fetch, platform share extension, or another mechanism? How are blocked sites and video transcripts handled?
- Which image/OCR and text parsing approach is intended, and what data leaves the device? The privacy copy must remain true.
- What constitutes a duplicate, and how are conflicting records resolved during restore?
- How do ingredient units convert, which units are supported, and which ingredients scale linearly or do not scale?
- What is the shopping list lifecycle: one list or many, duplicate merging, checked-item retention, and clear/reset behavior?
- What exact duration does “Undo shows for a few seconds” mean? Is the 30-day deletion period configurable?
- What behavior is expected for timer completion while app is foregrounded, backgrounded, terminated, or notifications are denied? Is the lock-screen layout a native system surface or an in-app illustration?
- Which iOS versions and non-iOS targets are supported? Which accessibility and localization targets are required?
- Are export/share/print intended to include a full recipe, attribution/source URL, and selected private notes as shown?
- What are acceptance criteria and success metrics for the first release?

