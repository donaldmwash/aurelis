"use client";

import { useEffect, useState } from "react";
import type { FormEvent } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { ArrowLeft, Eye, EyeOff, LockKeyhole, ShieldCheck } from "lucide-react";
import { createClient } from "@/lib/supabase";

export default function LoginPage() {
  const router = useRouter();
  const [confirmed, setConfirmed] = useState(false);
  useEffect(() => { setConfirmed(new URLSearchParams(window.location.search).get("confirmed") === "1"); }, []);
  const [mode, setMode] = useState<"signin" | "signup">("signin");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setMessage("");
    setError("");

    try {
      const supabase = createClient();
      if (mode === "signin") {
        const { error: authError } = await supabase.auth.signInWithPassword({ email, password });
        if (authError) throw authError;
        router.replace("/");
        router.refresh();
      } else {
        const { data, error: authError } = await supabase.auth.signUp({
          email,
          password,
          options: { emailRedirectTo: window.location.origin + "/login?confirmed=1" },
        });
        if (authError) throw authError;
        if (data.session) {
          router.replace("/");
          router.refresh();
        } else {
          setMessage("Check your inbox for the confirmation link. Your workspace will be available after your email is verified.");
        }
      }
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "Authentication could not be completed. Please try again.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="auth-shell">
      <section className="auth-brand-panel">
        <Link href="/" className="auth-back"><ArrowLeft size={15} /> Back to overview</Link>
        <div className="auth-brand-lockup"><div className="brand-mark">A</div><div><div className="brand-name">AURELIS</div><div className="brand-sub">PRIVATE OFFICE INTELLIGENCE</div></div></div>
        <div className="auth-brand-copy">
          <div className="eyebrow"><ShieldCheck size={13} /> PRIVATE BY DESIGN</div>
          <h1>Clarity for everything you oversee.</h1>
          <p>A considered command centre for private wealth, entities, obligations and decisions — with access governed by your office.</p>
        </div>
        <div className="auth-assurance"><LockKeyhole size={15} /><span>Secure access · Permission-led workspace</span></div>
      </section>
      <section className="auth-form-panel">
        <div className="auth-form-wrap">
          <div className="auth-form-kicker">PRIVATE OFFICE ACCESS</div>
          <h2>{mode === "signin" ? "Welcome back" : "Create your access"}</h2>
          <p className="auth-intro">{mode === "signin" ? "Sign in to continue to your private office." : "Create an account to begin setting up your private office."}</p>
          {confirmed && <div className="auth-message">Email confirmed. You can now sign in.</div>}
          {message && <div className="auth-message">{message}</div>}
          {error && <div className="auth-error" role="alert">{error}</div>}
          <form onSubmit={handleSubmit} className="auth-form">
            <label htmlFor="email">Email address</label>
            <input id="email" type="email" autoComplete="email" required value={email} onChange={(event) => setEmail(event.target.value)} placeholder="you@yourdomain.com" />
            <label htmlFor="password">Password</label>
            <div className="password-field">
              <input id="password" type={showPassword ? "text" : "password"} autoComplete={mode === "signin" ? "current-password" : "new-password"} minLength={8} required value={password} onChange={(event) => setPassword(event.target.value)} placeholder="At least 8 characters" />
              <button type="button" onClick={() => setShowPassword(!showPassword)} aria-label={showPassword ? "Hide password" : "Show password"}>{showPassword ? <EyeOff size={16} /> : <Eye size={16} />}</button>
            </div>
            <button className="auth-submit" type="submit" disabled={busy}>{busy ? "Please wait…" : mode === "signin" ? "Sign in securely" : "Create account"}</button>
          </form>
          <div className="auth-switch">{mode === "signin" ? "New to AURELIS?" : "Already have access?"} <button type="button" onClick={() => { setMode(mode === "signin" ? "signup" : "signin"); setError(""); setMessage(""); }}>{mode === "signin" ? "Create an account" : "Sign in"}</button></div>
          <p className="auth-legal">Access is intended for authorised users. Creating an account does not automatically grant access to an existing private office.</p>
        </div>
        <div className="auth-footer"><span>© 2026 AURELIS</span><span>PRIVATE OFFICE INTELLIGENCE</span></div>
      </section>
    </main>
  );
}
