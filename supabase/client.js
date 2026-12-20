// Shared Supabase client for the static SpendLog frontend.
(function () {
  const config = window.SPENDLOG_SUPABASE_CONFIG;
  const valid = config &&
    /^https:\/\/[a-z0-9-]+\.supabase\.co$/i.test(config.url || "") &&
    config.publishableKey &&
    !String(config.publishableKey).includes("YOUR_");

  if (!valid) {
    window.spendlogAuthReady = false;
    return;
  }
  if (!window.supabase || typeof window.supabase.createClient !== "function") {
    console.error("SpendLog: Supabase SDK did not load.");
    window.spendlogAuthReady = false;
    return;
  }
  window.spendlogSupabase = window.supabase.createClient(
    config.url,
    config.publishableKey,
    { auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true } }
  );
  window.spendlogAuthReady = true;
})();
