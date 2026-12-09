--metadb:function bibs_touched_by_user_in_dates

drop function if exists bibs_touched_by_user_in_dates;
create function bibs_touched_by_user_in_dates(
	uname text,
	start_date text,
	end_date text
)
returns table(
	bib_id text,
	title text,
	sort_title text,
	biblink text
)
as $$
	with bib_url as (
		select u."jsonb"#>>'{personal, firstName}' as ustem
		from folio_users.users u 
			inner join folio_users.users__t ut 
				on u.id = ut.id 
		where ut.username = 'inventory_url'
			and u.__current = true
	)
	select distinct rl.external_hrid as bib_id,
		it.title,
		it.index_title as sort_title,
		bib_url.ustem||rl.external_hrid as bib_link
from folio_source_record.records_lb rl
	inner join folio_users.users__t ut 
		on rl.updated_by_user_id = ut.id 
	inner join folio_inventory.instance__t it 
		on rl.external_id = it.id 
	left outer join bib_url on 1 = 1
where ut.username = uname
	and rl.record_type = 'MARC_BIB'
	and rl.__current = true
	and rl.state = 'ACTUAL'
	and rl.updated_date::date >= start_date::date
	and rl.updated_date::date <= end_date::date
	;
$$
language sql
stable
parallel safe;