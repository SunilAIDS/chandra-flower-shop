// Supabase client (best-effort sync). Configure with:
//   SUPABASE_URL                 https://<project-ref>.supabase.co
//   SUPABASE_SECRET_KEY          sb_secret_... (server-side key)
//   SUPABASE_PUBLISHABLE_KEY     sb_publishable_... (anon-equivalent, not used server-side)
// OTP records are mirrored to a `phone_otps` table in Supabase when present;
// failures are logged and never break the OTP flow (Postgres stays source of truth).
const { createClient } = require('@supabase/supabase-js');

let client = null;
function getSupabase() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SECRET_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) return null;
  if (!client) client = createClient(url, key, { auth: { persistSession: false } });
  return client;
}

async function mirrorOtp(phone, event, meta = {}) {
  const sb = getSupabase();
  if (!sb) return;
  try {
    await sb.from('phone_otps').insert({ phone, event, meta });
  } catch (e) {
    console.warn('[supabase] mirror failed:', e.message);
  }
}

module.exports = { getSupabase, mirrorOtp };
