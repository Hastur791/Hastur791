# Street Fault Log

A map-based app for logging municipal street faults (potholes, streetlights, and more) in Lyttelton Manor, Centurion.

Free tools only:

- **Map:** Leaflet with OpenStreetMap tiles
- **Address lookup:** OpenStreetMap Nominatim
- **Database and sign-in:** Supabase free tier
- **Hosting:** GitHub Pages

## One-off setup

1. **Create the database.** In Supabase, open **SQL Editor → New query**, paste all of `supabase/schema.sql`, and click **Run**. Then do the same with `supabase/002_portal_fields.sql`, which adds:
   - the municipal portal's fields;
   - private contact details;
   - photo storage.

   Then run `supabase/003_pole_number.sql` the same way, for streetlight pole numbers.
2. **Set the sign-in links.** In Supabase, open **Authentication → URL Configuration**:
   - Set **Site URL** to the app's address, `https://hastur791.github.io/Hastur791/municipal-reporter/`.
   - Add the same address under **Redirect URLs**.

   This makes the confirmation and password-reset emails link back to the app.
3. **Make yourself an administrator.** Create your account in the app. Then run this in the SQL Editor, using your own email address:

   ```sql
   insert into public.admins (user_id) select id from auth.users where email = 'you@example.com';
   ```

   Sign out and back in, and the **Setup** tab appears. There you can:
   - redraw the service area on the real streets;
   - add, rename or recolour issue types;
   - add more areas.

## Notes

- **Who can do what:**
  - Anyone can view the map, the issues and the statistics.
  - Logging an issue needs an account.
  - Only the reporter, or an administrator, can update an issue.
  - Only the reporter can confirm that an issue is fixed.
- **Reference numbers** look like `SFL-2026-00012`. The database assigns them, so they can't be faked.
- **Email limits:** Supabase's built-in email service sends only a few emails an hour. That's fine for testing. Before inviting many people, either connect your own email provider (free options exist) under **Authentication → Emails**, or turn off **Confirm email**.
- **The publishable key in `index.html` is meant to be public.** Never put the secret / `service_role` key in this file.
