--metadb:function auth_deletes_by_dates

drop function if exists auth_deletes_by_dates;
create function auth_deletes_by_dates(
	start_date text,
	end_date text
)
returns table(
	heading_type text,
	heading text,
	voc_id text,
	subj_use text,
	username text,
	del_date text
)
as $$
	select distinct aa.heading_type,
		aa.heading,
		aa.natural_id as voc_id,
		case when aa.subject_heading_code = 'n' then 'no'
			else 'yes'
		end as subj_use,
		u.username,
		to_char(aa.updated_date::date, 'YYYY-MM-DD') as del_date
	from folio_entities_links.authority_archive__ aa
		inner join folio_users.users__t u 
			on aa.updated_by_user_id = u.id 
	where aa.updated_date::date >= start_date::date
		and aa.updated_date::date <= end_date::date
		and aa.deleted = true
		and u.username <> 'BSLW2020'
	order by heading;
$$
language sql
stable
parallel safe;
