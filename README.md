# TraceGuard AI

A secure, consent-based device-management web starter built with Next.js and Supabase.

## What is included
- Responsive landing page
- Email/password signup and login
- Supabase session handling
- User dashboard
- Device registration records
- Supabase schema with Row Level Security
- Primary admin email configured in the signup trigger:
  `abdullahiibrahim6542@gmail.com`

## Important limitations
This starter does **not** yet provide live GPS tracking, background tracking, Android APKs, or Windows/Linux agents. Registering a device creates a record only. Real location requires a separate device application/agent, explicit permission, secure pairing, and platform-specific implementation. Email by itself cannot locate a device.

## Setup
1. Install Node.js 20 or newer.
2. Create a Supabase project.
3. In Supabase SQL Editor, run `supabase/schema.sql`.
4. In Supabase Authentication settings, enable email/password and configure the site URL and redirect URLs.
5. Copy `.env.example` to `.env.local`.
6. Add your Supabase project URL and publishable/anon key.
7. Run:
   ```bash
   npm install
   npm run dev
   ```
8. Open `http://localhost:3000`.

## Deploy to Vercel
1. Push this folder to a private GitHub repository.
2. Import the repository in Vercel.
3. Add `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` as environment variables.
4. Deploy.
5. Add your Vercel domain to Supabase Auth Site URL and Redirect URLs.

## Admin note
For security, signup never grants admin privileges automatically. After the account for `abdullahiibrahim6542@gmail.com` has signed up and completed email verification, the project owner must run this in Supabase SQL Editor:

```sql
update public.profiles p
set role = 'admin'
from auth.users u
where p.id = u.id
  and lower(p.email) = 'abdullahiibrahim6542@gmail.com'
  and u.email_confirmed_at is not null;
```

Only run this as the project owner in Supabase. Keep database credentials private.
