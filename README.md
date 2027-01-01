# May's Day

A personal daily dashboard and organiser. It installs on a phone like an app, works offline and syncs between devices.

## What it does

A morning brief with today's weather, brain dump with images, upcoming events (with Apple Calendar import), study plan, books, self-care bookings, hair diary, little one's events, birthday gifts, budget, wishlist, check-ins, reminders, gym log, shopping and meals, a faith journal, and small wins month by month.

## How it works

- Plain HTML, CSS and JavaScript in `public/index.html`, with no build step
- Entries are saved on the device in IndexedDB, so the app works offline
- Supabase (Postgres and Auth) syncs signed-in devices. The newest edit to an item wins
- Row level security means each account can only read and change its own rows
- Weather comes from [Open-Meteo](https://open-meteo.com/) (CC BY 4.0, free for non-commercial use, no key). The chosen town is saved as an entry, never in this code
- A service worker (`public/sw.js`) lets the app open offline

## Run it locally

```
python3 -m http.server 8000 -d public
```

Then open http://localhost:8000.

## Set up sync on a new Supabase project

1. Run `supabase-setup.sql` in the SQL Editor.
2. Create a user under Authentication, then turn off new sign-ups.
3. Put the project URL and publishable key in `public/config.js`. The publishable key is meant to be public. Never add a secret key.

## Deploy

Netlify serves the `public` folder, as set in `netlify.toml`. Once the repo is connected, each push to `main` goes live.

If you add a file the app needs offline, list it in `public/sw.js` and raise the version in `CACHE`.

## Privacy

No personal entries belong in this repo. Backup files are listed in `.gitignore`.
