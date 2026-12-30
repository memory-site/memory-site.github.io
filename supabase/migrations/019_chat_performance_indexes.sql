-- Performance indexes for MEMORY's chat and feed lookups.
-- These indexes were created concurrently on the existing project.
create index if not exists messages_chat_sender_edit_time_idx
  on public.messages (connection_id, sender_id, edited_at desc nulls last, created_at desc)
  where kind = 'text';
create index if not exists messages_created_time_idx
  on public.messages (created_at desc);
create index if not exists memories_created_time_idx
  on public.memories (created_at desc);
