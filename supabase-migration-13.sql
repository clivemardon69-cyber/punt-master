-- Migration 13: lets the league admin edit a fixture (teams, kick-off, odds)
-- from the Admin tab, instead of deleting and re-adding it.
-- Everyone's picks for the fixture are kept.

create or replace function admin_update_fixture(
  p_league_id uuid, p_pin text, p_fixture_id uuid,
  p_home text, p_away text, p_kickoff timestamptz,
  p_odds_home numeric, p_odds_draw numeric, p_odds_away numeric
)
returns fixtures
language plpgsql
security definer
as $$
declare
  updated fixtures;
begin
  if not check_admin_pin(p_league_id, p_pin) then
    raise exception 'Incorrect admin PIN';
  end if;
  if p_home is null or p_away is null or p_home = p_away then
    raise exception 'Please pick two different teams';
  end if;
  if p_odds_home < 1.01 or p_odds_home > 50
     or p_odds_draw < 1.01 or p_odds_draw > 50
     or p_odds_away < 1.01 or p_odds_away > 50 then
    raise exception 'Odds should each be between 1.01 and 50';
  end if;
  update fixtures
  set home = p_home, away = p_away, kickoff = p_kickoff,
      odds_home = p_odds_home, odds_draw = p_odds_draw, odds_away = p_odds_away
  where id = p_fixture_id
    and gameweek_id in (select id from gameweeks where league_id = p_league_id)
  returning * into updated;
  if updated.id is null then
    raise exception 'Fixture not found in this league';
  end if;
  return updated;
end;
$$;

grant execute on function admin_update_fixture(uuid, text, uuid, text, text, timestamptz, numeric, numeric, numeric) to anon, authenticated;
