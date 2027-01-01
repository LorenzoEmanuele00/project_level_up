-- `deletions` is append-only: rewriting a tombstone would let a deleted reward
-- come back. A phone sends one again with ON CONFLICT DO NOTHING.
revoke update on public.deletions from authenticated;
drop policy change_own on public.deletions;
