--metadb:function search_subj_or_genre_by_vocab

drop function if exists search_subj_or_genre_by_vocab;
create function search_subj_or_genre_by_vocab(
	search_me text,
	voc_code text
)
returns table(
	bid_id text,
	heading text,
  	vocab text
)
as $$
  select jsonb_extract_path_text(i."jsonb", 'hrid') as bib_id,
	  sub_pool->>'value' as heading,
	  sst.name as vocab
  from folio_inventory."instance" i 
	  cross join lateral jsonb_path_query(i."jsonb", '$.subjects[*]') sub_pool
	  inner join folio_inventory.subject_source__t sst 
	-- in live database, sst.id is text but in test sst.id is uuid
		  on sub_pool->>'sourceId' = sst.id::text
  where sub_pool->>'value' like search_me
	  and sst.code = voc_code
	;
$$
language sql
stable
parallel safe;
