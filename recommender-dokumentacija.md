# Trackster recommendation system

Trackster recommends movies and TV shows in two places in the mobile app:

| Where | What it shows | Method | API |
|---|---|---|---|
| Home screen, **For you** | Titles picked for the logged-in user, each with a reason | Collaborative filtering (user-based), with genre and popularity fallbacks | `GET /Media/ForYou?count=10` |
| Title screen, **More like this** | Titles similar to the one being viewed | Content-based (shared genres and tags) | `GET /Media/Recommendations/{id}?count=10` |

Both only return titles that are visible in the app (not `Hidden` or `Draft`). The code is in `Trackster/Trackster.Services/RecommendationService.cs` (For you) and `MediaService.GetRecommendations` in `Trackster/Trackster.Services/MediaService.cs` (More like this).

## 1. For you (collaborative filtering)

### Data it learns from

The recommender doesn't need the user to rate anything. It reads everything users already do in the app and turns each user–title pair into one score from 0 to 1:

| What the user did | Score |
|---|---|
| Reviewed it with a rating (1–10) | rating / 10 |
| Added it to favourites | 1.0 |
| Finished watching it (watchlist or watch statistics) | 0.75 + up to 0.15 for time spent watching |
| Is watching it | 0.65 |
| Only planning to watch it | 0.55 |

The strongest signal wins: a rating counts over a favourite, a favourite over watching. Time spent watching adds a small bonus on a log scale (about +0.05 for a 2-hour film, +0.10 for 10 hours, at most +0.15). A title with a score of 0.6 or more counts as **enjoyed**.

The user's **favourite genres** (Profile → Favourite genres) are also used, to boost and fill the list.

### Steps

1. **Load feedback.** Build the score table above for every user from reviews, favourites, both watchlists and watch statistics. Each entry also remembers when the user last did something with that title.
2. **Find similar users.** Compare the logged-in user with every other user using **cosine similarity** on centred scores (score − 0.5). Centring means that both liking or both disliking a title counts as agreeing, while one liking and the other disliking it counts against. The logged-in user's scores are weighted by **recency**: activity from today counts fully, and older activity fades towards half weight (`0.5 + 0.5·e^(−days/180)`). Recent activity therefore says more about the user's current taste. Only users with a positive similarity are kept, at most the 30 most similar.
3. **Collect candidates.** Every title that these similar users enjoyed and that the logged-in user hasn't interacted with yet becomes a candidate.
4. **Rank.** Each candidate gets `Σ similarity × their score` over the similar users who enjoyed it. Titles in one of the user's favourite genres get a 25% boost. Ties go to the higher-rated title. The predicted score shown with it is the similarity-weighted average of those users' scores.
5. **Explain.** For each pick, the recommender looks for the user's own enjoyed title that the same similar users liked most (favouring recent ones). That title becomes the reason: "Because you rated *Inception* 9/10", "Because you watched…", "Because you added … to your favorites" or "Because … is on your watchlist". If there is no such title, the reason is "N users with taste like yours enjoyed this".
6. **Fill the list.** If there aren't enough picks from similar users (for example a new user, or a user with unusual taste):
   - **Top genre:** the genre of the titles the user liked most (weighted by score and recency), plus the favourite genres. The most popular titles in that genre are added with "Because you mostly watch *Drama*" or "Because you like *Drama*".
   - **Popular:** the rest are the titles the most users enjoyed, favourite genres first. They show "Because you like *genre*" or "Popular with Trackster users".

Titles the user has already rated, favourited, watched or put on a watchlist are never recommended. A brand-new user with no activity still gets a list, from their favourite genres and from what is popular.

### Example

User A rated *Inception* 9/10 and *Interstellar* 10/10. User B rated both highly too and also favourited *Oppenheimer*. User C liked *Barbie* but nothing A liked. A and B have a high similarity, and A and C have none. A's "For you" list therefore starts with *Oppenheimer*, with the reason "Because you rated Interstellar 10/10".

## 2. More like this (content-based)

On a title's page, similar titles are ranked by what they share with it:

- **similarity** = shared genres + 2 × shared tags. Tags ("heist", "time travel") are more specific than genres, so they count double.
- Ties are broken by **popularity** (favourites + watchlist entries + approved reviews), then by rating.

Titles that share nothing are left out. Each card shows the shared genres and tags as the reason.

## 3. How it appears in the app

- **For you** is a horizontal list on the mobile home screen. Each card shows the poster, the title and the reason. Reasons are sent as codes (`because_rated`, `similar_users`, `top_genre`, …) together with the title, rating or genre they refer to. The app writes the sentence in the selected language (English or Bosnian).
- **More like this** is at the bottom of a title's screen, with the shared genres and tags under each poster.

Rating, favouriting, watching or adding a title to a watchlist changes the next "For you" list. There is no training step, because the list is computed from the current data on every request.
