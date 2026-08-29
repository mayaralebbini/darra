"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import type { FormEvent } from "react";

import { ArrowRight, Eye, EyeOff, LoaderCircle } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import type { AdminLoginResult } from "@/lib/auth/admin-auth.types";

export function AdminLoginForm() {
  const router = useRouter();

  const [identifier, setIdentifier] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);

  const isValid =
    identifier.trim().length > 0 && password.length > 0 && !isSubmitting;

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    if (!isValid) {
      return;
    }

    setIsSubmitting(true);
    setErrorMessage(null);

    try {
      const response = await fetch("/api/admin/session/login", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json",
        },
        body: JSON.stringify({
          identifier: identifier.trim(),
          password,
        }),
      });

      const body = (await response.json()) as AdminLoginResult;

      if (!response.ok || !body.success) {
        setErrorMessage(
          body.success
            ? "We could not sign you in. Please try again."
            : body.message,
        );

        return;
      }

      router.replace(body.redirectTo);
      router.refresh();
    } catch {
      setErrorMessage(
        "We could not load this information. Check your connection and try again.",
      );
    } finally {
      setIsSubmitting(false);
    }
  }

  return (
    <form className="space-y-5" onSubmit={handleSubmit} noValidate>
      {errorMessage ? (
        <div
          className="rounded-xl border border-destructive/20 bg-destructive/[0.035] px-4 py-3.5"
          role="alert"
        >
          <p className="text-sm font-medium text-destructive">
            Unable to sign in
          </p>

          <p className="mt-1 text-sm leading-5 text-destructive/85">
            {errorMessage}
          </p>
        </div>
      ) : null}

      <div className="space-y-2.5">
        <Label
          htmlFor="admin-identifier"
          className="text-[13px] font-medium text-[#34424d]"
        >
          Email or username
        </Label>

        <Input
          id="admin-identifier"
          name="identifier"
          type="text"
          autoComplete="username"
          autoCapitalize="none"
          spellCheck={false}
          value={identifier}
          onChange={(event) => setIdentifier(event.target.value)}
          placeholder="Enter email or username"
          disabled={isSubmitting}
          maxLength={254}
          required
          className="h-[58px] rounded-xl border-[#d5dbd9] bg-white px-4 text-[15px] text-[#15212b] shadow-[0_1px_2px_rgba(16,24,32,0.025)] placeholder:text-[#929da1] hover:border-[#aab5b2] focus-visible:border-[#6f8987] focus-visible:ring-[#6f8987]/20 disabled:bg-[#eef0ef]"
        />
      </div>

      <div className="space-y-2.5">
        <Label
          htmlFor="admin-password"
          className="text-[13px] font-medium text-[#34424d]"
        >
          Password
        </Label>

        <div className="relative">
          <Input
            id="admin-password"
            name="password"
            type={showPassword ? "text" : "password"}
            autoComplete="current-password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            placeholder="Enter your password"
            disabled={isSubmitting}
            maxLength={256}
            required
            className="h-[58px] rounded-xl border-[#d5dbd9] bg-white px-4 pr-14 text-[15px] text-[#15212b] shadow-[0_1px_2px_rgba(16,24,32,0.025)] placeholder:text-[#929da1] hover:border-[#aab5b2] focus-visible:border-[#6f8987] focus-visible:ring-[#6f8987]/20 disabled:bg-[#eef0ef]"
          />

          <button
            type="button"
            onClick={() => setShowPassword((current) => !current)}
            disabled={isSubmitting}
            aria-label={showPassword ? "Hide password" : "Show password"}
            aria-pressed={showPassword}
            className="absolute right-1.5 top-1/2 flex size-11 -translate-y-1/2 items-center justify-center rounded-lg text-[#718087] transition hover:bg-[#eff2f1] hover:text-[#15212b] focus-visible:outline-2 focus-visible:outline-[#6f8987] disabled:cursor-not-allowed disabled:opacity-50"
          >
            {showPassword ? (
              <EyeOff aria-hidden="true" className="size-[18px]" />
            ) : (
              <Eye aria-hidden="true" className="size-[18px]" />
            )}
          </button>
        </div>
      </div>

      <Button
        type="submit"
        disabled={!isValid}
        className="group h-[58px] w-full justify-between rounded-xl bg-[#101820] px-3 pl-5 text-sm font-medium text-white shadow-[0_10px_24px_rgba(16,24,32,0.14)] hover:-translate-y-px hover:bg-[#1a2832] hover:shadow-[0_14px_28px_rgba(16,24,32,0.18)] focus-visible:ring-[#6f8987]/35 disabled:translate-y-0 disabled:bg-[#25323b] disabled:text-white/55 disabled:opacity-100 disabled:shadow-none"
      >
        <span>{isSubmitting ? "Signing in…" : "Sign in"}</span>

        <span className="flex size-8 items-center justify-center rounded-lg bg-white/10">
          {isSubmitting ? (
            <LoaderCircle aria-hidden="true" className="size-4 animate-spin" />
          ) : (
            <ArrowRight
              aria-hidden="true"
              className="size-4 transition-transform group-hover:translate-x-0.5"
            />
          )}
        </span>
      </Button>
    </form>
  );
}
