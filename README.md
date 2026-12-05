# MyAnime

MyAnime is a Flutter-based anime browsing application powered by the Kitsu API. It allows users to browse anime, search the catalogue, create accounts, and manage personal favourites.

## Screenshots

### Login Screen



### Home Screen



###

### Favourites Screen



## Features

- User registration and login.
- Browse anime from the Kitsu API.
- Search the anime catalogue.
- Paginated anime listing.
- Add and remove anime from favourites.
- Separate favourites for different accounts.
- Loading, empty, and error states with a Retry option.
- Fallback handling for missing poster images and ratings.

## Part C — Traceability Matrix

This section connects the application's implemented features to the intended user needs. The personas below are design personas based on the application's functionality and have not been validated through external user research.

| Pain Point                                                                         | Intended Persona     | Problem Statement                                                                                     | Design Idea                                                              | Implemented Feature                                                                             |
| ---------------------------------------------------------------------------------- | -------------------- | ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------- |
| Browsing a large anime catalogue can make it difficult to find a particular title. | Anime Explorer       | An anime viewer needs a faster way to locate a title in the catalogue.                                | Provide a search function within the catalogue.                          | Search field on the Home screen.                                                                |
| Users may want to keep track of anime they are interested in.                      | Regular Anime Viewer | An anime viewer needs a simple way to save and revisit selected titles.                               | Provide a personal favourites list.                                      | Add/remove favourites and the Favourites screen.                                                |
| Different accounts may have different preferences and saved titles.                | Multi-account User   | Each account needs to see its own saved anime rather than another account's favourites.               | Keep favourites separate by account.                                     | Separate favourites for different accounts.                                                     |
| Anime information or images may sometimes be unavailable.                          | Catalogue Browser    | A user needs the app to remain understandable when some catalogue data is missing or a request fails. | Show appropriate loading and error states and provide fallback handling. | Loading, empty, and error states with Retry; fallback handling for missing posters and ratings. |

### Usability Test Tasks

The following tasks are proposed for future usability testing. They have not yet been performed.

| Feature                     | Proposed Test Task                                                                | Status         |
| --------------------------- | --------------------------------------------------------------------------------- | -------------- |
| Search                      | Use the Home screen search to find a specified anime title.                       | Not tested yet |
| Favourites                  | Add an anime to favourites, open the Favourites screen, and remove it.            | Not tested yet |
| Account-specific favourites | Use two test accounts and check whether each account has its own favourites list. | Not tested yet |
| Error and Retry Handling    | Simulate a network failure, observe the error state, and try again using Retry.   | Not tested yet |

### Test Findings and Iteration

No external participants have completed usability testing of the application yet. Therefore, actual task completion rates, task times, error counts, participant feedback, severity ratings, and System Usability Scale (SUS) scores are not available.

The following information should be recorded when usability testing is conducted:

- Number of participants.
- Task completion success or failure.
- Time taken to complete each task.
- Number of errors.
- Identified usability issues and their severity ratings.
- Average SUS score.
- Improvements implemented based on user feedback.

**Current Status:** The traceability matrix connects intended user needs to the application's implemented features. Usability test tasks are proposed, while actual test findings and evidence-based design improvements remain pending.

## Technology Stack

- **Flutter:** User interface framework.
- **Dart:** Programming language.
- **Dio:** HTTP requests and API communication.
- **Kitsu API:** Anime catalogue data.
- **GoRouter:** Application navigation.
- **SharedPreferences:** Local data persistence.

## Requirements

Before running the project, make sure you have:

- Flutter SDK.
- Dart SDK (included with Flutter).
- Android Studio or another supported IDE.
- Android emulator or a connected Android device.

## Getting Started

1. Open a terminal in the project root directory.
2. Install the required dependencies:

```bash
flutter pub get
```

3. Run the application:

```bash
flutter run
```

## Build Android APK

To generate a release APK, run:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Demo Video

A demonstration video can be added to the project under:

`screenshots/demo.mp4`

The demonstration should include:

1. User login and account creation.
2. Browsing and searching the anime catalogue.
3. Adding and removing anime from favourites.
4. Separate favourites for different accounts.
5. Offline/error state and the Retry flow.
6. Fallback handling for missing poster images and ratings.

## Project Status

This README documents the MyAnime application's features, technology stack, setup instructions, and screenshots.

The personas and pain points in Part C are design-level descriptions inferred from the implemented application functionality. They are not presented as completed user research. Usability testing and actual test findings remain pending.
