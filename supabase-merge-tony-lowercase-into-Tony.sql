-- Punt Master — merges the accidentally-created "tony" (lowercase) account
-- into "Tony" in league M2XEP. Only Gameweek 10 is affected.
--
-- In GW10 "Tony" picked 5 matches and "tony" picked all 10. On the 5 shared
-- matches both picked the same thing (Draw), so Tony's originals are kept and
-- tony's copies dropped. tony's other 5 picks move to Tony.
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

  -- Drop tony's picks where Tony already has a pick for that match.
  delete from predictions
  where member_name = 'tony'
    and fixture_id in (
      select p2.fixture_id from predictions p2 where p2.member_name = 'Tony'
    );

  -- Move the rest of tony's picks onto Tony.
  update predictions set member_name = 'Tony'
  where member_name = 'tony'
    and fixture_id in (
      select f.id from fixtures f
      join gameweeks g on g.id = f.gameweek_id
      where g.league_id = v_league_id
    );

  -- Remove the now-empty duplicate account.
  delete from members where league_id = v_league_id and name = 'tony';
end $$;
