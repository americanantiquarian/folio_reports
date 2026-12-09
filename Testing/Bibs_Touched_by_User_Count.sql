--metadb:function bibs_touched_by_user_count

drop function if exists bibs_touched_by_user_count;
create function bibs_touched_by_user_count(
	uname text,
	start_date text,
	end_date text
)
returns table(
	user_name text,
	bib_count integer
)
as $$
select distinct ut.username as user_name,
    count(rl.external_hrid) as bib_count
from folio_source_record.records_lb rl
	inner join folio_users.users__t ut 
		on rl.updated_by_user_id = ut.id 
where ut.username = uname
	and rl.record_type = 'MARC_BIB'
	and rl.__current = true
	and rl.state = 'ACTUAL'
	and rl.updated_date::date >= start_date::date
	and rl.updated_date::date <= end_date::date
group by user_name
	;
$$
language sql
stable
parallel safe;
