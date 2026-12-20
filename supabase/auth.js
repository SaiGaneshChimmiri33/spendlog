(function () {
  const client = window.spendlogSupabase;
  const form = document.querySelector("form");
  const message = document.getElementById("message");
  const show = (text, error) => {
    if (!message) return;
    message.textContent = text;
    message.classList.add("show");
    message.style.background = error ? "#fff0f0" : "#edf7ef";
    message.style.color = error ? "#9b3038" : "#216a48";
  };
  if (!form || !message) return;

  if (!window.spendlogAuthReady) {
    show("Authentication is not configured yet. Create a Supabase project, copy supabase-config.example.js to supabase-config.js, and add your project URL and publishable key.", true);
    return;
  }

  const isSignup = location.pathname.endsWith("signup.html");
  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    const submit = form.querySelector('button[type="submit"]');
    const original = submit.textContent;
    submit.disabled = true;
    submit.textContent = isSignup ? "Creating account…" : "Signing in…";
    try {
      const email = form.email.value.trim();
      const password = form.password.value;
      let result;
      if (isSignup) {
        if (password !== form.confirm.value) throw new Error("Passwords do not match.");
        result = await client.auth.signUp({
          email, password,
          options: { data: { full_name: form.name.value.trim() }, emailRedirectTo: location.origin + location.pathname.replace("signup.html", "login.html") }
        });
        if (result.error) throw result.error;
        if (result.data.session) {
          show("Account created. You are signed in. Open your SpendLog dashboard to continue.");
          setTimeout(() => location.href = "index.html", 1200);
        } else {
          show("Account created. Check your email for the confirmation link, then return here to sign in.");
        }
      } else {
        result = await client.auth.signInWithPassword({ email, password });
        if (result.error) throw result.error;
        show("Signed in successfully. Opening SpendLog…");
        setTimeout(() => location.href = "index.html", 700);
      }
    } catch (error) {
      show(error.message || "Authentication failed. Please try again.", true);
    } finally {
      submit.disabled = false;
      submit.textContent = original;
    }
  });
})();
