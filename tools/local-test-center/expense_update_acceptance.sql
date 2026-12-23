-- Synthetic local-only regression. Run only after the launcher verified Docker
-- project ownership. All writes are rolled back, including audit entries.
begin;
set local lock_timeout = '15s';
do $test$
declare
  manager uuid := md5('swansport-live-role-tests-v2/kulup-yoneticisi')::uuid;
  club uuid := '53570000-0000-4000-8000-000000000001';
  expense uuid := gen_random_uuid();
begin
  if to_regclass('public._local_test_center_install') is null then
    raise exception 'LOCAL TEST ONLY: launcher marker missing';
  end if;
  if not exists(select 1 from public._local_test_center_install) then
    raise exception 'LOCAL TEST ONLY: wrong project';
  end if;
  perform set_config('request.jwt.claim.sub', manager::text, true);
  insert into public.expenses(id, club_id, amount, spent_on, status)
    values(expense, club, 100, current_date, 'complete');
  update public.expenses set amount = 150
    where id = expense and club_id = club;
  if not exists(select 1 from public.expense_audit_logs
    where expense_id = expense and action = 'update') then
    raise exception 'Expense update audit missing';
  end if;
  insert into public.finance_periods(club_id, period_from, period_to, status)
    values(club, current_date, current_date, 'closed');
  begin
    update public.expenses set amount = 200
      where id = expense and club_id = club;
    raise exception 'Closed period update was accepted';
  exception when check_violation then null;
  end;
  if (select amount from public.expenses where id = expense) <> 150 then
    raise exception 'Closed period changed the expense';
  end if;
end $test$;
rollback;
