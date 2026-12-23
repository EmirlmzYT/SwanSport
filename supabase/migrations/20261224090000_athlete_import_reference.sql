-- Stable club-owned CSV reference; names are never used as import identity.
alter table public.athletes
  add column if not exists import_reference text;

alter table public.athletes
  add constraint athletes_import_reference_format
  check (import_reference is null or
         (length(trim(import_reference)) between 1 and 100 and
          import_reference = trim(import_reference)));

create unique index if not exists athletes_club_import_reference_unique
  on public.athletes (club_id, import_reference);
