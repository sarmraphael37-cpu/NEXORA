-- 012: Storage buckets and policies for user-uploaded media.

-- Products
insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', false)
on conflict (id) do nothing;

-- Store logos
insert into storage.buckets (id, name, public)
values ('store-logos', 'store-logos', false)
on conflict (id) do nothing;

-- User avatars
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', false)
on conflict (id) do nothing;

-- Review photos
insert into storage.buckets (id, name, public)
values ('review-images', 'review-images', false)
on conflict (id) do nothing;

-- Product images: anyone signed in as a seller in the owning store may
-- upload; the stored object path is `{storeId}/{fileName}`.
create policy "product_images_insert_authenticated"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'product-images'
    and (storage.foldername(name))[1] in (
      select sm.store_id::text
      from public.store_members sm
      where sm.user_id = auth.uid()
    )
  );

create policy "product_images_select_authenticated"
  on storage.objects
  for select
  to authenticated
  using (bucket_id = 'product-images');

create policy "product_images_update_owner"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'product-images'
    and owner = auth.uid()
  )
  with check (bucket_id = 'product-images' and owner = auth.uid());

create policy "product_images_delete_owner"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'product-images'
    and owner = auth.uid()
  );

-- Store logos: owners/managers may upload for their own store.
create policy "store_logos_insert_authenticated"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'store-logos'
    and (storage.foldername(name))[1] in (
      select sm.store_id::text
      from public.store_members sm
      where sm.user_id = auth.uid()
    )
  );

create policy "store_logos_select_authenticated"
  on storage.objects
  for select
  to authenticated
  using (bucket_id = 'store-logos');

create policy "store_logos_update_owner"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'store-logos'
    and owner = auth.uid()
  )
  with check (bucket_id = 'store-logos' and owner = auth.uid());

create policy "store_logos_delete_owner"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'store-logos'
    and owner = auth.uid()
  );

-- Avatars: users manage their own avatar, path is `{userId}/{fileName}`.
create policy "avatars_insert_authenticated"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "avatars_select_authenticated"
  on storage.objects
  for select
  to authenticated
  using (bucket_id = 'avatars');

create policy "avatars_update_owner"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'avatars'
    and owner = auth.uid()
  )
  with check (bucket_id = 'avatars' and owner = auth.uid());

create policy "avatars_delete_owner"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'avatars'
    and owner = auth.uid()
  );

-- Review images: uploaders may attach files to reviews they authored.
create policy "review_images_insert_authenticated"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'review-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "review_images_select_authenticated"
  on storage.objects
  for select
  to authenticated
  using (bucket_id = 'review-images');

create policy "review_images_update_owner"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'review-images'
    and owner = auth.uid()
  )
  with check (bucket_id = 'review-images' and owner = auth.uid());

create policy "review_images_delete_owner"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'review-images'
    and owner = auth.uid()
  );
