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

   Then run `supabase/004_wards.sql` the same way. It switches the app to official ward boundaries:
   - Ward 79 opens with its official outline, replacing the hand-drawn Lyttelton Manor area;
   - every report records its ward, worked out by the database from the report's position;
   - reports outside an open ward are refused.

   Then run `supabase/005_status_history.sql` the same way. It keeps a dated history of every issue:
   - logged, municipal reference added or removed, closed by the municipality, confirmed fixed, reopened;
   - reopening no longer loses the earlier closed and confirmed dates;
   - existing issues get a history built from the dates they already hold.

   Then run `supabase/006_open_ward_57.sql` the same way. It opens Ward 57 for reports as well
   (the western half of Lyttelton Manor lies in Ward 57 by the official boundary). Ward 79 stays the
   ward the app opens on.
2. **Set the sign-in links.** In Supabase, open **Authentication → URL Configuration**:
   - Set **Site URL** to the app's address, `https://hastur791.github.io/Hastur791/municipal-reporter/`.
   - Add the same address under **Redirect URLs**.

   This makes the confirmation and password-reset emails link back to the app.
3. **Make yourself an administrator.** Create your account in the app. Then run this in the SQL Editor, using your own email address:

   ```sql
   insert into public.admins (user_id) select id from auth.users where email = 'you@example.com';
   ```

   Sign out and back in, and the **Setup** tab appears. There you can:
   - add, rename or recolour issue types;
   - open more wards for reports, or close one.

## Ward boundaries

- **Where they come from:** `wards/tshwane.geojson` holds the official outlines of all 107 City of Tshwane wards (Municipal Demarcation Board / Electoral Commission data, as published by findmyward.co.za).
- **What residents see:** the Report tab's **Ward** list shows every ward, but only open wards can be chosen. For now that is Ward 79. Other wards appear on the map as faint outlines.
- **Refreshing them:** after the Demarcation Board changes ward boundaries, run `python3 tools/update_wards.py` and commit the new file. Run `python3 tools/update_wards.py --sql 79` to also print the SQL for one ward's outline. Then close and re-open the ward in Setup so the database copy matches.

## Notes

- **Who can do what:**
  - Anyone can view the map, the issues and the statistics.
  - Logging an issue needs an account.
  - Only the reporter, or an administrator, can update an issue.
  - Only the reporter can confirm that an issue is fixed.
- **Reference numbers** look like `SFL-2026-00012`. The database assigns them, so they can't be faked.
- **Email limits:** Supabase's built-in email service sends only a few emails an hour. That's fine for testing. Before inviting many people, either connect your own email provider (free options exist) under **Authentication → Emails**, or turn off **Confirm email**.
- **The publishable key in `index.html` is meant to be public.** Never put the secret / `service_role` key in this file.
