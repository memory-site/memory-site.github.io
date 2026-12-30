# MEMORY website

This static site now uses the approved `ui/` screens from the supplied MEMORY ZIP. It keeps the original English design and connects account, friends, sharing, albums, chat, notes and storage to the existing Supabase project.

The public site uses only the publishable Supabase key. Never add a service-role key to website files.

## Live project prerequisites

Migrations 001–013 belong to the existing project and were previously applied. Do not rerun them. Migration 014 adapts the live schema; 015–016 add chat core, organization, and attachment controls; 017 adds call signaling; 018 allows participants to see poll and RSVP totals. These migrations were applied in the existing Supabase project.

The Google provider is enabled in Supabase Auth, and the production GitHub Pages URL is in the allowed redirect URLs.

The site is published from GitHub `main`. The `send-push` and `delete-account` Edge Functions are deployed. Push delivery still needs owner-generated VAPID keys, Supabase secrets, a webhook, and the public VAPID key added to `config.js`. Keep all private function keys in Supabase secrets.

## Files

- `index.html`, `app.js`, `styles.css`, `fonts.css`, `fonts/`, and `qrcode.js`: static app and original UI.
- `supabase/migrations/014_ui_adapter.sql` through `018_chat_poll_results.sql`: database adapter and chat feature schema.
- `supabase/functions/`: push and account-deletion function source.
- `tools/generate-vapid.html`: creates push keys in the browser on your computer.

## Verification

JavaScript syntax checks pass. The local UI preview opened and showed the MEMORY welcome screen without browser console errors. The live home and chat composer load. The backup ZIP helper round-trip passed. Full authenticated end-to-end tests have not run. Voice/video calls need microphone/camera permission and a second account to verify; they use STUN without a TURN relay, so some networks may not connect. Scheduled messages send only while MEMORY is open and online.
