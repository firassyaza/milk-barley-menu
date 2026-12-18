# Milk & Barley Menu — Supabase setup

This repository contains two separate static pages:

- Customer menu: `/menu/`
- Admin dashboard: `/admin/`

Both pages use the same Supabase project and the shared config in `menu/supabase-config.js`.

## 1. Create the database tables and policies

1. Open your Supabase project: https://supabase.com/dashboard/project/oxrmzkiwwatzuqlxdfqs
2. Open **SQL Editor**.
3. In this repository, open `supabase/schema.sql`.
4. Copy the full SQL and run it in the SQL Editor.

The script creates `menu_items`, `admin_users`, the `menu-images` Storage bucket, and the Row Level Security policies. Public visitors can read available products. Only users listed in `admin_users` can add, edit, hide, or delete products.

## 2. Create the first admin login

1. In Supabase, open **Authentication → Users**.
2. Click **Add user** and create the staff admin email/password.
3. Copy the exact email address used for that user.
4. Open **SQL Editor** and run this statement after replacing the placeholder:

```sql
insert into public.admin_users (user_id)
select id
from auth.users
where email = 'YOUR_ADMIN_EMAIL'
on conflict (user_id) do nothing;
```

Do not add public self-sign-up to the admin page. Create and authorise admin accounts from the Supabase dashboard.

## 3. Confirm Data API access

The SQL grants the minimum required table permissions to `anon` and `authenticated`, with RLS enabled. Keep **Enable Data API** turned on. Do not automatically grant API access to every future table.

## 4. Publish with GitHub Pages

In GitHub, open **Settings → Pages** and configure deployment from the `main` branch and `/(root)` (or the repository's existing Pages workflow). Once GitHub Pages is active, the expected paths are:

- Customer: https://firassyaza.github.io/milk-barley-menu/menu/
- Admin: https://firassyaza.github.io/milk-barley-menu/admin/

## 5. Enable homepage banner slider

1. Open the Supabase SQL Editor.
2. Open `supabase/homepage_slides.sql` in this repository and copy all SQL.
3. Run it once. It creates `homepage_slides` and copies your current single homepage banner into the first slide, if one exists.
4. In Admin → Website Settings, choose several images under **Upload banner images** and click **Upload selected slides**.
5. The customer homepage shows a full-image slider with arrows, dots and automatic rotation.

Each slide accepts JPG, PNG or WebP up to 5 MB. Only admins can upload or remove slides; customers can read active slides.

## 6. Enable Bestseller products

1. Open Supabase SQL Editor.
2. Copy all SQL from `supabase/bestsellers.sql` in this repository.
3. Run it once. It adds the Bestseller flag to menu products.
4. Open Admin → Menu Management and edit a product.
5. Tick **Mark as Bestseller** and save. The available product will appear in the customer homepage Bestsellers section as well as its normal category.

Only products marked Bestseller and available to customers are featured.

## 7. Enable Must-try Products slider

1. Open Supabase SQL Editor.
2. Copy all SQL from `supabase/must_try_products.sql` in this repository.
3. Run it once. It adds a separate Must-try flag to menu products.
4. Open Admin → Menu Management and edit a product.
5. Tick **Add to Must-try Products slider** and save. The available product will appear in the homepage Must-try Products slider.
6. Select several products to make the slider scroll horizontally. Customers can use the arrows or swipe on touch screens.

Must-try selection is separate from the Bestseller flag. A product can be marked as either or both.

## 8. Edit customer-facing category names (seasonal titles)

1. Open Supabase SQL Editor.
2. Copy and run all SQL from `supabase/category_titles.sql` in this repository.
3. Open Admin → Website Settings → **Category display names**.
4. Change a display name such as **Christmas Menu** to **Chinese New Year Menu**.
5. Click **Save & publish**. The customer category button, category heading and product category label will update, while products stay assigned to their original saved category.

You can change the names back after the festive campaign. The six original category keys remain unchanged.

## 9. Test

1. Open the admin URL and sign in with the authorised email/password.
2. Add one test product with a small JPG/PNG/WebP image.
3. Open the customer URL and refresh. The available product should appear.
4. Test Hide and Show from the admin dashboard.

## Security notes

- The browser config contains only the Supabase **publishable** key. This key is designed for client-side use when RLS is enabled.
- Never place a Supabase secret key or service_role key in a static HTML page, JavaScript file, or public GitHub repository.
- The `menu-images` bucket is public for customer-facing product photos. Upload, update, and delete operations are restricted to authorised admins by Storage RLS policies.
- A disabled product is hidden from the public customer page, but admins can still view it.

## 10. Add a designed customer website footer

1. Open Supabase SQL Editor and run the SQL in `supabase/footer_design.sql` once.
2. Open Admin → Website Settings → **Footer Design**.
3. Upload a wide JPG, PNG or WebP image (recommended 1600 × 500 px, maximum 5 MB).
4. Click **Save & Publish**. The image appears above the footer brand, store locator and social links.

The footer links to the official Milk & Barley store locator and official social-links page. The site currently lists outlet-specific email addresses rather than one confirmed general customer email, so the footer uses the official contact/social-links page instead of displaying an unverified email address.

## 11. Homepage banner interactive button

1. Open Supabase SQL Editor and run the SQL in `supabase/homepage_banner_button.sql` once.
2. Open Admin → Website Settings → **Homepage Banner Button**.
3. Enter the button text (default: **View Our Menu**) and destination (default: `#menuSection`).
4. Click **Save & Publish**. The button appears over every active homepage banner slide.

Use `#menuSection` to take visitors to the menu, or enter a full `https://` URL to link to a campaign or promotional page. Leave the button text empty to hide the button.


## 12. Use a custom image for the homepage banner button

1. Open Supabase SQL Editor and run `supabase/homepage_banner_button_image.sql` once.
2. Open Admin → Website Settings → **Homepage Banner Button**.
3. Upload a custom CTA image. A transparent PNG around 500 × 160 px is recommended (maximum 5 MB).
4. Keep the existing Button link or change it to a new destination.
5. Click **Save & Publish**. The uploaded image itself will be clickable on every homepage banner slide.
6. To return to a text button, select **Remove uploaded image and use text button instead**, then save.



## 13. Upload a custom Download App visual

1. Open Supabase Dashboard → SQL Editor.
2. Open `supabase/app_download_visual.sql` in this repository, copy the SQL and run it once. This adds the `app_download_image_url` setting used by the uploader.
3. Open Admin → Website Editor → **Download App visual**.
4. Upload a wide JPG, PNG or WebP artwork (maximum 5 MB), then click **Save & publish**.
5. Refresh the customer Menu page. The uploaded image replaces the default phone mockup above the App Store and Google Play buttons.
6. To restore the default phone mockup, select **Remove uploaded image and use the default phone visual**, then save.

The image is stored in the existing public `menu-images` bucket. Only authorised admins can upload it; the public URL is used by the customer website.


## 14. Upload custom App Store and Google Play buttons

1. Open Supabase Dashboard → SQL Editor.
2. Open `supabase/app_download_button_images.sql` in this repository, copy the SQL and run it once. It adds two image URL columns to `website_settings`.
3. Open Admin → Website Editor → **App download buttons**.
4. Upload one image for **App Store** and another for **Google Play** (JPG, PNG or WebP, maximum 5 MB each).
5. Click **Save & publish**. The uploaded artwork becomes a clickable button and keeps the existing official App Store / Google Play destination links.
6. To restore either default black button, tick that button's **Use the default** option and save.

The images use the existing public `menu-images` Storage bucket. No change to the app store destination URLs is made by uploading artwork.


## 15. Upload a custom logo for the moving brand marquee

1. Open Supabase Dashboard → SQL Editor.
2. Open `supabase/marquee_logo.sql` in this repository, copy the SQL and run it once. This adds the `marquee_logo_url` setting.
3. Open Admin → Website Editor → **Moving brand marquee**.
4. Upload a transparent PNG or WebP logo (JPG, PNG or WebP up to 5 MB are accepted). A white/bright logo works best on the black ticker background.
5. Check the preview, then click **Save & publish**.
6. Refresh the customer Menu page. The uploaded logo repeats across the moving black strip between the Menu and Download App sections.
7. To restore the text “Milk & Barley” wordmark, tick **Use the text wordmark instead of an uploaded logo** and save.

The logo is stored in the existing public `menu-images` Storage bucket. The original moving animation and responsive layout are retained.


## 16. Add the Our Customer Say section

1. Open Supabase Dashboard → SQL Editor.
2. Open `supabase/customer_testimonials.sql` in this repository, copy the SQL and run it once. This adds the `customer_testimonials` JSONB field to `website_settings`.
3. Open Admin → Website Editor → **Our Customer Say**.
4. Enter up to twelve approved customer reviews, the customer's display name and the rating (1–5 stars).
5. Click **Save & publish**. The reviews appear directly below the Menu section and above the moving Milk & Barley marquee.
6. Leave a review or its customer name blank to keep that review hidden from customers.

Only genuine reviews with permission to publish should be entered. The website displays the wording, name and star rating exactly as saved in the editor.

## 17. Enable Bestseller, Tart Showcase, New Arrival and seasonal product controls

1. Open Supabase Dashboard → SQL Editor.
2. Open `supabase/product_display_features.sql` in this repository, copy the full SQL and run it once. This combined migration adds the Bestseller, Tart Showcase and New Arrival flags, product status, and optional seasonal start/end dates. It is safe to run even if you previously ran the individual feature migrations.
3. Open Admin → **Products**, then add or edit a product.
4. Under **Homepage Highlights**, choose any combination of:
   - **Bestseller** — show the product in the Bestseller section and category.
   - **Tart Showcase** — show the tart in the moving slider before Our Customer Say.
   - **New Arrival** — show a NEW badge on the product and include it in the New Arrival category filter.
5. Choose a product status:
   - **Available** — show the product normally.
   - **Sold Out** — keep it visible with a Sold Out label.
   - **Hidden** — remove it from the customer menu while keeping it in Admin.
6. For festive or limited-time products, set **Display from** and/or **Display until**. Both dates are optional; the end date must be the same as or later than the start date.
7. Click **Save menu item**. Seasonal products appear and disappear automatically using the Malaysia date (Asia/Kuala_Lumpur).

The original `available` field remains in sync for compatibility with the existing public-menu access policy. Sold Out products stay publicly visible; Hidden products do not. Seasonal start/end dates are inclusive. The Bestseller badge also appears when customers view the Bestseller category.
