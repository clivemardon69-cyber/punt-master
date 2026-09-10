-- Punt Master — moves the 10 newly-added fixtures that accidentally landed
-- in Gameweek 3 across into Gameweek 4, leaving everything else already in
-- Gameweek 3 (and its results) untouched.
--
-- Run once in Supabase: Dashboard > SQL Editor > New query > paste > Run.

do $$
declare
  v_league_id uuid;
  v_gw3_id uuid;
  v_gw4_id uuid;
  v_moved int;
begin
  select id into v_league_id from leagues where code = 'M2XEP';
  if v_league_id is null then
    raise exception 'League M2XEP not found';
  end if;

  select id into v_gw3_id from gameweeks where league_id = v_league_id and number = 3;
  if v_gw3_id is null then
    raise exception 'Gameweek 3 not found';
  end if;

  select id into v_gw4_id from gameweeks where league_id = v_league_id and number = 4;
  if v_gw4_id is null then
    raise exception 'Gameweek 4 not found';
  end if;

  -- Only the specific new fixtures, matched by team names, and only if they
  -- haven't had a result entered (a safety check — none of these should).
  update fixtures
  set gameweek_id = v_gw4_id
  where gameweek_id = v_gw3_id
    and result is null
    and (home, away) in (
      ('Aston Villa', 'Nott''m Forest'),
      ('Liverpool', 'Fulham'),
      ('Bournemouth', 'Brentford'),
      ('Chelsea', 'Hull City'),
      ('Crystal Palace', 'Ipswich'),
      ('Tottenham', 'Everton'),
      ('Sunderland', 'Arsenal'),
      ('Coventry', 'Brighton'),
      ('Man United', 'Man City'),
      ('Leeds', 'Newcastle')
    );

  get diagnostics v_moved = row_count;
  raise notice 'Moved % fixtures from Gameweek 3 to Gameweek 4', v_moved;

  if v_moved <> 10 then
    raise exception 'Expected to move 10 fixtures but moved %. Check team name spelling matches exactly what you entered, then re-run.', v_moved;
  end if;
end $$;
