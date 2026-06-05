# قوة | Qowwah — Website

Arabic-first (RTL) site with a self-service admin panel.
Frontend: static HTML/CSS/JS (no build step). Content: **Supabase**. Hosting: **Vercel**.

```
index.html        Home (hero, pillars, episodes, about, community/newsletter, footer)
articles.html     Articles listing  (from Supabase)
article.html      Single article    (?id=...)
admin.html        Admin panel — login + add/edit/delete episodes & articles
assets/           logo, banner, generated thumbnails, config.js
supabase/schema.sql   Run once to create tables, security rules, and storage bucket
```

---

## What you can edit yourself
After setup, go to **qowwah.com/admin.html**, log in, and add / edit / delete:
- **Episodes** — title, number, description, duration, date, link, thumbnail, show/hide.
- **Articles** — title, excerpt, body, cover image, date, show/hide.

Changes appear on the live site immediately (no redeploy needed).

---

## One-time setup (≈15 min)

### 1) Database (Supabase — same project as becuriouskw.com is fine)
1. Open your Supabase project → **SQL Editor** → **New query**.
2. Paste the contents of `supabase/schema.sql` and click **Run**.
   - This creates `qowwah_episodes`, `qowwah_articles`, the security rules, and a `qowwah-media` image bucket — all prefixed so they don't touch your other site.
3. Confirm the admin email: in `schema.sql` the allowlist is `saleh@emergegcc.com`. To add more admins, edit the list inside the `is_qowwah_admin()` function and re-run that part.

### 2) Create your admin login
Supabase → **Authentication** → **Users** → **Add user** → enter your email (must match the allowlist) and a password. (Auth is shared with becuriouskw.com, but the rules only let the allowlisted email change Qowwah content.)

### 3) Connect the site to Supabase
Supabase → **Project Settings** → **API**, copy:
- **Project URL**
- **anon public** key

Open `assets/config.js` and paste them in:
```js
window.QOWWAH_CONFIG = {
  SUPABASE_URL: "https://YOURPROJECT.supabase.co",
  SUPABASE_ANON_KEY: "eyJhbGciOi...",
  ADMIN_EMAILS: ["saleh@emergegcc.com"]
};
```
(The anon key is public by design — the database rules protect your data.)

### 4) Deploy to Vercel
Option A — drag & drop: zip this folder and upload at **vercel.com → New Project**, or
Option B — Git: push this folder to a GitHub repo and **Import** it in Vercel.
No build settings needed — it's a static site. Click **Deploy**.

### 5) Connect your domain
Vercel → your project → **Settings → Domains** → add `qowwah.com` (and `www`).
Vercel shows the DNS records; add them at your domain registrar. SSL is automatic.

---

## Notes
- The home page shows the **3 latest episodes**; the full archive idea can be added later.
- If Supabase isn't configured yet, the site still works and shows the sample episodes.
- Newsletter form: currently emails `salam@qowwah.com`. To collect signups in a table instead, tell me and I'll add a `qowwah_subscribers` table + wire it.
- Episode thumbnails & the "about" image (`assets/ep1-3.jpg`, `about.jpg`) are atmospheric crops of your banner — replace anytime, or upload real thumbnails per-episode from the admin panel.

## Assets
- `assets/banner.png`, `assets/logo.png` — your originals.
- `assets/logo-stone.png` / `logo-dark.png` — transparent logo (stone for dark backgrounds / near-black for light), generated from your logo.
