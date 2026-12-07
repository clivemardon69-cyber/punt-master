-- Add Tony's Gameweek 14 picks (all draws), as he reported on 7 Dec 2026.
-- Only fills games where Tony has no pick; never overwrites anything.
insert into predictions (fixture_id, member_name, pick)
select f.id, 'Tony', 'D'
from fixtures f
join gameweeks g on g.id = f.gameweek_id
join leagues l on l.id = g.league_id
where l.code = 'M2XEP'
  and g.number = 14
on conflict (fixture_id, member_name) do nothing
returning fixture_id, member_name, pick;
