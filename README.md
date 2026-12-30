# Work across Europe

## Run locally

1. Create a Supabase project and choose its data region to suit your users and obligations.
2. Run [`20261210211300_private_user_data.sql`](./supabase/migrations/20261210211300_private_user_data.sql), then [`20261210214800_user_application_status.sql`](./supabase/migrations/20261210214800_user_application_status.sql) in the Supabase SQL editor. If the private-user-data migration was already applied, run only the new application-status migration.
3. Copy `.env.example` to `.env` and set `VITE_SUPABASE_URL` to the project's root API URL (for hosted projects, usually `https://<project-ref>.supabase.co`, with no `/rest/v1` or `/auth/v1` suffix) and `VITE_SUPABASE_ANON_KEY` to the public anon/publishable key from API settings. Do not use a dashboard URL or personal access token.
4. Run `npm install`, then `npm run dev`.
5. In Supabase Auth, configure email/password sign-in, email confirmation, and the site/redirect URLs for `http://127.0.0.1:5173` and your deployed app.

The browser uses only the project's public anon/publishable key. Never put a Supabase personal access token or `service_role` key in a `VITE_` variable or browser code. `.env` is ignored by git.

## GitHub Pages

The `Deploy GitHub Pages` workflow publishes the Vite build from `main` at `https://goldenbrics1-boop.github.io/maptravel/`. Add the root Supabase project URL as the repository Actions variable `VITE_SUPABASE_URL` and its public anon/publishable key as `VITE_SUPABASE_ANON_KEY` under **Settings → Secrets and variables → Actions → Variables**. The publishable key is intended for browser use; never add a personal access token or `service_role` key. Without these variables, the public site still builds, but sign-in and cloud sync remain unavailable. Add the deployed URL to Supabase Auth's allowed site and redirect URLs.

The GitHub repository and Pages site are public. The deploy workflow does not read `.env`; until its public Supabase project URL and publishable key are added as repository Actions variables, account sign-in and cloud sync are intentionally unavailable on the Pages site.

## User data

Checklist marks and application stages are saved to the signed-in user's rows. The dashboard ranks offers by completion of explicitly supplied checklist items; this is a readiness view, not a profile match or eligibility decision. Application stages are manually tracked as Not started, Preparing, Ready to submit, Submitted, Interview, Offer, or Rejected / withdrawn.

The sign-up and password-reset forms can generate a 20-character password with the browser's Web Crypto API. Users can reveal or explicitly copy it; the form clears the password when closed.

Uploaded files are stored in the private `qualification-documents` bucket under that user's ID; row-level security protects checklist, application, and document records. Files are limited to 10 MB and PDF, JPEG, PNG, DOC, or DOCX formats. Users can delete their own uploaded files from the offer checklist.

Uploads contain potentially sensitive identity documents. They are sent to the configured Supabase project only after a signed-in user selects files and clicks **Upload selected files**. The app uses short-lived signed URLs for downloads, never creates public URLs, and never includes documents in checklist sharing. Review the project's region, access configuration, and retention needs before inviting users.
