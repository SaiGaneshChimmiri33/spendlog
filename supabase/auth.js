(function () {
  const client = window.spendlogSupabase;
  const form = document.querySelector("form");
  const message = document.getElementById("message");
  const notice = document.querySelector(".notice");

  const show = (text, error = false) => {
    if (!message) return;
    message.textContent = text;
    message.classList.add("show");
    message.style.background = error ? "#fff0f0" : "#edf7ef";
    message.style.color = error ? "#9b3038" : "#216a48";
  };

  if (!form || !message) return;

  if (!window.spendlogAuthReady || !client) {
    show("Authentication is not configured. Check that the Supabase project URL and publishable key are set in supabase-config.js and that the Supabase SDK loaded.", true);
    return;
  }

  if (notice) notice.hidden = true;

  const isSignup = location.pathname.endsWith("signup.html");

  async function ensurePersonalWorkspace() {
    const { data: existing, error: readError } = await client
      .from("workspaces")
      .select("id")
      .eq("workspace_type", "personal")
      .limit(1);

    if (readError) throw readError;
    if (existing && existing.length) return;

    const { error } = await client.rpc("create_workspace", {
      p_name: "Personal",
      p_workspace_type: "personal"
    });
    if (error) throw error;
  }

  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    const submit = form.querySelector('button[type="submit"]');
    const original = submit.textContent;
    submit.disabled = true;
    submit.textContent = isSignup ? "Creating account…" : "Signing in…";

    try {
      const email = form.email.value.trim();
      const password = form.password.value;

      if (isSignup) {
        if (password !== form.confirm.value) {
          throw new Error("Passwords do not match.");
        }

        const { data, error } = await client.auth.signUp({
          email,
          password,
          options: {
            data: { full_name: form.name.value.trim() },
            emailRedirectTo: location.origin + location.pathname.replace("signup.html", "login.html")
          }
        });
        if (error) throw error;

        if (data.session) {
          await ensurePersonalWorkspace();
          show("Account created and personal workspace ready. Opening SpendLog…");
          setTimeout(() => { location.href = "index.html"; }, 900);
        } else {
          show("Account created. Check your email and confirm your address. Then sign in to finish setting up your personal workspace.");
        }
      } else {
        const { error } = await client.auth.signInWithPassword({ email, password });
        if (error) throw error;

        await ensurePersonalWorkspace();
        show("Signed in successfully. Opening SpendLog…");
        setTimeout(() => { location.href = "index.html"; }, 700);
      }
    } catch (error) {
      show(error.message || "Authentication failed. Please try again.", true);
    } finally {
      submit.disabled = false;
      submit.textContent = original;
    }
  });
})();
