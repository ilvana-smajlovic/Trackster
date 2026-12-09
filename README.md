# Trackster

This repository contains the code for Trackster, an app for tracking movies and TV shows, developed as part of the Software Development II course at the Faculty of Information Technologies.

## Overview

- **Backend**: .NET 8 API (`Trackster/Trackster.API`) with SQL Server, and a separate mailer service (`Trackster/Trackster.Mailer`) that sends emails through RabbitMQ.
- **Frontend**: Flutter, with a desktop app for admins (`UI/trackster_desktop`) and a mobile app for users (`UI/trackster_mobile`).

## Getting Started

1. Clone the repository:

    ```bash
    git clone https://github.com/ilvana-smajlovic/Trackster
    ```

2. Configure the settings:

    - In the `Trackster` folder, extract `.env-secrets.zip` (password `fit`) to get `.env`.
    - Alternatively, copy the example settings, which work as they are:

        ```bash
        cd Trackster
        copy .env.example .env
        ```

3. Run the backend and services using Docker. In the `Trackster` folder:

    ```bash
    docker compose up -d --build
    ```

    The first start takes a few minutes: the API creates the `200078` database and fills it with test data. It's ready when http://localhost:7023/swagger opens.

4. Run the frontend:

   - **For Desktop** (`UI/trackster_desktop`):

       ```bash
       flutter pub get
       flutter run -d windows
       ```

   - **For Mobile** (`UI/trackster_mobile`):

       ```bash
       flutter pub get
       ```

       - **For an emulator:**

           ```bash
           flutter run
           ```

       - **For a physical device** on the same Wi-Fi (replacing 192.168.x.x with your PC's IP address):

           ```bash
           flutter run --dart-define=API_BASE_URL=http://192.168.x.x:7023
           ```

   - **Ready-made builds:** the GitHub Release has `fit-build-<date>.zip` with `app-release.apk` (for the emulator) and the Windows app (`Release/trackster_desktop.exe`). Start the backend first.

## Login Credentials

- **Desktop version:**
  - Username: desktop
  - Password: test

- **Mobile version:**
  - Username: mobile
  - Password: test

- **User roles** (an account named after each role):
  - **Admin:** username `admin`, password `test` (both apps)
  - **Regular:** username `regular`, password `test` (mobile app only)

## Emails

- The accounts' email addresses (e.g. `mobile@trackster.test`) aren't real inboxes. Every email the app sends is caught by **Mailpit**, which runs in Docker: open **http://localhost:8025** to read them.
- **How they're sent:** the API puts each email on RabbitMQ, and the separate `Trackster.Mailer` service picks it up and sends it, retrying if it fails.
- **To try it:** on the mobile login screen, tap **Forgot password** and enter `mobile`. The 6-digit reset code arrives in Mailpit. Admins can also send a user a reset code from the desktop app (Users → user details).
- **Other emails:** notifications the user chose to get by email (Settings → Notifications), and a notice whenever a password changes.

## Additional Notes

- **Recommender System:** "For you" on the mobile home screen uses collaborative filtering, based on what similar users rated, favorited and watched, plus the user's favourite genres. "More like this" on a title's screen is content-based, using shared genres and tags. Each pick shows why it was chosen. Details are in [recommender-dokumentacija.md](recommender-dokumentacija.md).
- **Seed Data:** 21 real movies and TV shows, 64 people, and activity for every account (watchlists, favorites, reviews, follows, notifications). One title is left as a draft to try publishing it in the admin app. Images load from the internet (TMDB and Wikimedia Commons). `docker compose down -v` starts again with a fresh database.
- **Open endpoints:** only logging in, signing up and the two "Forgot password" steps work without a login, since the user can't be logged in yet.
- **Optional features:** Google sign-in, push notifications, news translation and TMDB's "Watch on" need their own keys in `.env` (see `.env.example`). Without them, those features say they aren't set up and everything else works.

Posters and backdrops are from [The Movie Database (TMDB)](https://www.themoviedb.org/), which doesn't endorse or certify this app. The seeded profile picture is a [user profile icon from Vecteezy](https://www.vecteezy.com/free-vector/user-profile-icon).
