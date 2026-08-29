import type { CSSProperties } from "react";

import { redirect } from "next/navigation";

import { AdminLoginForm } from "@/components/admin/admin-login-form";
import { getAdminSession } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type AdminLoginPageProps = {
  searchParams: Promise<{
    signedOut?: string;
  }>;
};

const darraMarkStyle: CSSProperties = {
  WebkitMaskImage: "url('/brand/darra-icon.png')",
  maskImage: "url('/brand/darra-icon.png')",
  WebkitMaskPosition: "center",
  maskPosition: "center",
  WebkitMaskRepeat: "no-repeat",
  maskRepeat: "no-repeat",
  WebkitMaskSize: "contain",
  maskSize: "contain",
};

export default async function AdminLoginPage({
  searchParams,
}: AdminLoginPageProps) {
  const session = await getAdminSession();

  if (session !== null) {
    redirect(ADMIN_ROUTES.dashboard);
  }

  const params = await searchParams;
  const signedOut = params.signedOut === "1";

  return (
    <main
      className="min-h-dvh bg-[#e9edec] p-3 text-[#16222c] sm:p-5 lg:p-6"
      style={{ fontFamily: "var(--font-geist-sans), Arial, sans-serif" }}
    >
      <div className="mx-auto grid min-h-[calc(100dvh-1.5rem)] max-w-[1880px] overflow-hidden rounded-[24px] border border-black/[0.06] bg-white shadow-[0_24px_70px_rgba(18,32,40,0.10)] sm:min-h-[calc(100dvh-2.5rem)] lg:min-h-[calc(100dvh-3rem)] lg:grid-cols-[minmax(0,1.12fr)_minmax(420px,0.88fr)]">
        <section className="flex min-w-0 flex-col px-5 py-6 sm:px-10 sm:py-8 lg:px-14 lg:py-10 xl:px-20">
          <header className="flex items-center justify-between gap-5">
            <div className="flex min-w-0 items-center gap-3.5">
              <span
                className="block size-11 shrink-0 bg-[#101820]"
                style={darraMarkStyle}
                aria-hidden="true"
              />

              <div className="flex min-w-0 items-center gap-3.5">
                <span className="text-[15px] font-medium tracking-[0.28em] text-[#101820]">
                  DARRA
                </span>

                <span
                  className="hidden h-5 w-px bg-[#d7dddc] sm:block"
                  aria-hidden="true"
                />

                <span className="hidden truncate text-xs text-[#738087] sm:block">
                  Administration Portal
                </span>
              </div>
            </div>

            <div className="hidden items-center gap-2 text-[10px] font-medium uppercase tracking-[0.12em] text-[#66747a] sm:flex">
              <span
                className="size-1.5 rounded-full bg-[#6f8987] shadow-[0_0_0_4px_rgba(111,137,135,0.10)]"
                aria-hidden="true"
              />
              Authorized access
            </div>
          </header>

          <div className="my-auto w-full py-14 sm:py-20 lg:mx-auto lg:max-w-[480px]">
            <header className="mb-10">
              <div className="flex items-center gap-3 text-[11px] font-medium uppercase tracking-[0.14em] text-[#6f8987]">
                <span className="h-px w-7 bg-[#a7bbb8]" aria-hidden="true" />
                Administrator sign in
              </div>

              <h1 className="mt-6 text-[44px] font-medium leading-[1.02] tracking-[-0.05em] text-[#101820] sm:text-[54px]">
                Welcome back
              </h1>

              <p className="mt-4 max-w-md text-[15px] leading-7 text-[#68757b]">
                Sign in with your administrator account to continue.
              </p>
            </header>

            {signedOut ? (
              <div
                className="mb-6 rounded-xl border border-[#d8dfdd] bg-[#f6f8f7] px-4 py-3 text-sm leading-6 text-[#3c4a50]"
                role="status"
              >
                You have been signed out of the Administration Portal.
              </div>
            ) : null}

            <AdminLoginForm />

            <p className="mt-6 flex items-start gap-3 text-[11px] leading-5 text-[#748087]">
              <span
                className="mt-2.5 h-px w-4 shrink-0 bg-[#809794]"
                aria-hidden="true"
              />
              Authorized administrator access only.
            </p>
          </div>

          <footer className="flex flex-wrap items-center gap-x-2 gap-y-1 border-t border-[#e6e9e8] pt-5 text-[10px] leading-5 text-[#7a858a]">
            <span className="font-medium text-[#46545a]">
              Simulated environment
            </span>

            <span aria-hidden="true" className="text-[#b3bbbe]">
              ·
            </span>

            <span>No real financial activity is processed.</span>
          </footer>
        </section>

        <aside className="relative m-5 ml-0 hidden min-w-0 overflow-hidden rounded-[22px] bg-[#101820] text-white lg:flex lg:flex-col">
          <div className="absolute inset-x-0 top-0 h-px bg-[#a7c0bc]/60" />

          <span
            className="pointer-events-none absolute right-[-26%] top-1/2 block aspect-square w-[118%] -translate-y-1/2 bg-white/[0.065]"
            style={darraMarkStyle}
            aria-hidden="true"
          />

          <header className="relative z-10 px-9 py-8 text-[10px] font-medium uppercase tracking-[0.15em] text-white/55 xl:px-11">
            Administration Portal
          </header>

          <div className="relative z-10 mt-auto max-w-xl px-9 pb-10 xl:px-11 xl:pb-12">
            <div className="mb-7 flex items-center gap-3 text-[10px] font-medium uppercase tracking-[0.16em] text-[#a7c0bc]">
              <span className="h-px w-8 bg-[#a7c0bc]" aria-hidden="true" />
              DARRA Administration
            </div>

            <h2 className="max-w-lg text-[clamp(2.35rem,3.7vw,3.8rem)] font-medium leading-[1] tracking-[-0.055em]">
              Administration
              <br />
              with clarity.
            </h2>

            <p className="mt-6 max-w-sm text-sm leading-7 text-white/60">
              A focused operational workspace for DARRA&apos;s authorized
              administration team.
            </p>
          </div>
        </aside>
      </div>
    </main>
  );
}
