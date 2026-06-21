# CLAUDE.md — restaurant-os-backend

Backend for the **Restaurant OS · POS** app.
Schema, RLS policies, seed data, and (future) Edge Functions for the Supabase project.

**Frontend repo:** `../POS-system` (React Native + Expo)
**Supabase project:** `https://xmmmyggmwyexrtdgbmax.supabase.co`
**Dashboard:** https://supabase.com/dashboard/project/xmmmyggmwyexrtdgbmax

## Structure

```
supabase/
  migrations/      # numbered SQL files — apply in order
  seed/            # seed data SQL (products, outlets per restaurant)
types/
  supabase.ts      # generated via: supabase gen types typescript --project-id xmmmyggmwyexrtdgbmax
```

## Applying migrations

Via Supabase MCP (Claude Code):
```
use mcp__claude_ai_Supabase__apply_migration
```

Via CLI (local):
```bash
supabase db push --project-ref xmmmyggmwyexrtdgbmax
```

## Regenerate TypeScript types (after schema changes)

```bash
supabase gen types typescript --project-id xmmmyggmwyexrtdgbmax > types/supabase.ts
```
Copy `types/supabase.ts` to `../POS-system/types/supabase.ts` so the frontend stays in sync.

## Coding standards

- All migrations are **numbered and idempotent** (`create table if not exists`, `create policy if not exists`).
- RLS is enabled on every table — no table is left without policies.
- Every new table needs a migration file; never edit the DB directly without a migration.
- No business logic in migration files — schema and policies only. Edge Functions for logic.

## Supabase project facts

| Key | Value |
|---|---|
| Project ID | `xmmmyggmwyexrtdgbmax` |
| Region | ap-south-1 (Mumbai) |
| Anon key | `sb_publishable_9TS5OpgN1LkI7zHq-Bo3Gw_e0h60uSK` |
| URL | `https://xmmmyggmwyexrtdgbmax.supabase.co` |
