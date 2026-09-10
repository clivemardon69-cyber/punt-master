-- Punt Master — merges the accidentally-recreated "Abert" account back
-- into "Albert" in league M2XEP, keeping every pick under Albert.
--
-- Run once in Supabase: Dashboard > SQL Editor > New query > paste > Run.

do $$
declare
  v_league_id uuid;
begin
  select id into v_league_id from leagues where code = 'M2XEP';
  if v_league_id is null then
    raise exception 'League M2XEP not found';
  end if;

  -- If both somehow picked the same fixture, keep Albert's own pick and
  -- drop Abert's duplicate rather than erroring out on the merge below.
  delete from predictions
  where member_name = 'Abert'
    and fixture_id in (
      select p2.fixture_id from predictions p2 where p2.member_name = 'Albert'
    );

  -- Move everything else from Abert onto Albert.
  update predictions set member_name = 'Albert'
  where member_name = 'Abert'
    and fixture_id in (
      select f.id from fixtures f
      join gameweeks g on g.id = f.gameweek_id
      where g.league_id = v_league_id
    );

  -- Remove the now-empty duplicate account.
  delete from members where league_id = v_league_id and name = 'Abert';

end $$;
