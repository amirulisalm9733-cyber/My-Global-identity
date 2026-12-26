# My Digital Identity
Static HTML/CSS/JavaScript site with Supabase Auth, profiles, service applications, manual payment status, and admin review. Bengali, English and Hindi UI labels; status values and server errors are in English.

## Setup
1. Create a new Supabase project. In SQL Editor run `setup.sql` once. Do not run against an existing project with conflicting tables.
2. In `js/config.js` replace the URL and public publishable (or legacy anon) key with your project's values. Never put a secret or service_role key in the website.
3. Enable Email provider in Authentication. Configure Site URL to your deployed URL including the repository path, e.g. `https://USERNAME.github.io/Digital-identity/`. Add that URL to allowed redirect URLs. Email confirmation is handled by Supabase; users can register and log in.
4. Publish the contents of this folder to the root of your GitHub repository (index.html must be at root). Settings > Pages > Deploy from a branch > main / root. Or upload the folder contents to Netlify as a static site; no build command required.
5. To make an existing account an admin, use Supabase Dashboard SQL Editor, replacing the email with the intended account's email:
```sql
update auth.users
set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
where email = 'YOUR_ADMIN_EMAIL';
```
Sign out and back in to refresh the session. Only the project owner should assign admin roles. To revoke, remove the role in app metadata; existing sessions may retain claims until refreshed.

## Workflow
Register and verify email, log in, save profile, submit a service application. Admin logs in, opens Admin, changes status and marks payment Paid after manually verifying receipt outside the site. No payment processing is included. The database uses row-level policies for access; test with two ordinary accounts and an admin before launch. Admin sees application details and user ID, not private profile records. No public profile directory is included.

## Files
- index.html: site entry and navigation
- css/style.css: responsive design
- js/config.js: public Supabase connection settings
- js/app.js: pages, language, auth, profile and application workflow
- setup.sql: database schema and policies

Requires internet for Supabase and CDN SDK. Without configuration the home page works, but account features do not. For production, configure your own email delivery and test confirmation links and account workflows. This is a new static implementation, not a migration of existing data.
