begin;
drop policy if exists poll_votes_members_read on public.poll_votes;
create policy poll_votes_members_read on public.poll_votes for select to authenticated
  using(exists(select 1 from public.messages m where m.id=poll_votes.message_id and m.connection_id in(select public.my_connections())));
drop policy if exists chat_event_rsvps_members_read on public.chat_event_rsvps;
create policy chat_event_rsvps_members_read on public.chat_event_rsvps for select to authenticated
  using(exists(select 1 from public.messages m where m.id=chat_event_rsvps.message_id and m.connection_id in(select public.my_connections())));
notify pgrst,'reload schema';
commit;
