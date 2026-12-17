"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { ArrowRight, GraduationCap, Clock, Languages, Handshake, MessageCircle, Quote, Star } from "lucide-react";
import { SEKOLAH, KONTAK_ADMIN } from "@/lib/school";
import { WhatsAppIcon } from "@/components/ui/BrandIcons";
import { LogoMark, LogoStacked } from "@/components/ui/Logo";

const SPLASH_MS = 1400;

const KEUNGGULAN_ICON = {
  ijazah: GraduationCap,
  fleksibel: Clock,
  bahasa: Languages,
  pendampingan: Handshake,
} as const;

/**
 * Halaman awal (landing/promosi) — tampil sebelum form login, berisi info tentang
 * PKBM PUSTARA + tombol "Masuk" yang membawa ke /login (form login sendiri
 * dibuat sesederhana mungkin: cuma logo & teks singkat di sisi kiri, lihat
 * (auth)/login/page.tsx).
 */
export default function LandingPage() {
  const [splashDone, setSplashDone] = useState(false);
  const [splashHiding, setSplashHiding] = useState(false);

  useEffect(() => {
    const hideTimer = setTimeout(() => setSplashHiding(true), SPLASH_MS);
    const doneTimer = setTimeout(() => setSplashDone(true), SPLASH_MS + 500);
    return () => {
      clearTimeout(hideTimer);
      clearTimeout(doneTimer);
    };
  }, []);

  return (
    <div className="min-h-screen bg-white">
      {/* ── Splash screen (cuma tampil sekali, saat pertama buka web) ──── */}
      {!splashDone && (
        <div
          className={`fixed inset-0 z-50 flex flex-col items-center justify-center gap-4 bg-[#731b24] transition-opacity duration-500 ${
            splashHiding ? "pointer-events-none opacity-0" : "opacity-100"
          }`}
        >
          <div className="animate-splash-logo">
            <LogoStacked markClassName="h-28 w-28" />
          </div>
        </div>
      )}

      {/* ── Header ───────────────────────────────────────────────────── */}
      <header className="mx-auto flex w-full max-w-6xl items-center justify-between px-5 py-5 sm:px-8">
        <div className="flex items-center gap-2.5">
          <LogoMark className="h-10 w-10" />
          <span className="text-sm font-bold text-slate-900 sm:text-base">{SEKOLAH.nama}</span>
        </div>
        <Link
          href="/login"
          className="rounded-full bg-[#731b24] px-5 py-2 text-sm font-semibold text-white shadow-sm transition hover:bg-[#5f151d]"
        >
          Masuk
        </Link>
      </header>

      {/* ── Hero ─────────────────────────────────────────────────────── */}
      <section className="relative overflow-hidden">
        <div className="pointer-events-none absolute -right-24 -top-24 h-72 w-72 rounded-full bg-[#f4e7e9]" />
        <div className="pointer-events-none absolute -left-24 top-40 h-56 w-56 rounded-full bg-[#fff7e6]" />
        <div className="relative mx-auto max-w-6xl px-5 pb-14 pt-4 sm:px-8 sm:pb-20 sm:pt-8 lg:pt-14">
          <div className="mx-auto max-w-2xl text-center">
            <span className="inline-block rounded-full bg-[#f8ecee] px-3.5 py-1 text-[11px] font-bold uppercase tracking-wide text-[#731b24]">
              Sekolah Kesetaraan Paket A · B · C
            </span>
            <h1 className="mt-4 text-3xl font-extrabold leading-tight text-slate-900 sm:text-4xl lg:text-5xl">
              {SEKOLAH.tagline}
            </h1>
            <p className="mx-auto mt-4 max-w-xl text-sm leading-relaxed text-slate-600 sm:text-base">
              {SEKOLAH.deskripsi}
            </p>
            <div className="mt-8 flex flex-col items-center justify-center gap-3 sm:flex-row">
              <Link
                href="/login"
                className="w-full rounded-xl bg-[#731b24] px-7 py-3 text-center text-sm font-semibold text-white shadow-md shadow-[#731b24]/15 transition hover:bg-[#5f151d] sm:w-auto"
              >
                <span className="inline-flex items-center justify-center gap-1.5">
                  Masuk ke LMS
                  <ArrowRight className="h-4 w-4" strokeWidth={2} />
                </span>
              </Link>
              <Link
                href="/daftar"
                className="w-full rounded-xl border-2 border-[#731b24] px-7 py-3 text-center text-sm font-semibold text-[#731b24] transition hover:bg-[#f8ecee] sm:w-auto"
              >
                Daftar Murid Baru
              </Link>
              <a
                href={KONTAK_ADMIN.waLink}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex w-full items-center justify-center gap-1.5 rounded-xl border border-[#dcc7c9] px-7 py-3 text-center text-sm font-semibold text-slate-700 transition hover:bg-[#faf3f4] sm:w-auto"
              >
                <WhatsAppIcon className="h-4 w-4 shrink-0" />
                Tanya Admin
              </a>
            </div>
            <p className="mt-3 text-xs text-slate-400">
              Pendaftaran murid baru akan ditinjau admin sebelum akun login dibuatkan.
            </p>
          </div>
        </div>
      </section>

      {/* ── Keunggulan ───────────────────────────────────────────────── */}
      <section className="mx-auto max-w-6xl px-5 pb-16 sm:px-8">
        <h2 className="text-center text-lg font-bold text-slate-900 sm:text-xl">
          Kenapa Belajar di {SEKOLAH.nama}?
        </h2>
        <div className="mt-6 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {SEKOLAH.keunggulan.map((k) => {
            const Icon = KEUNGGULAN_ICON[k.icon as keyof typeof KEUNGGULAN_ICON];
            return (
              <div
                key={k.title}
                className="rounded-2xl border border-[#ead8da] bg-[#faf7f7] p-5"
              >
                <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#f1dfe1] text-[#731b24]">
                  <Icon className="h-5 w-5" strokeWidth={2} />
                </div>
                <p className="mt-3 text-sm font-semibold text-slate-900">{k.title}</p>
                <p className="mt-1 text-xs leading-relaxed text-slate-500">{k.text}</p>
              </div>
            );
          })}
        </div>
      </section>

      {/* ── Konsultasi ───────────────────────────────────────────────── */}
      <section className="mx-auto max-w-6xl px-5 pb-16 sm:px-8">
        <div className="relative overflow-hidden rounded-3xl bg-[#731b24] px-6 py-8 text-white sm:px-10 sm:py-10">
          <div className="absolute -right-16 -top-20 h-48 w-48 rounded-full border-[28px] border-white/10" />
          <div className="relative flex flex-col items-start justify-between gap-6 md:flex-row md:items-center">
            <div className="max-w-xl">
              <div className="mb-3 flex h-12 w-12 items-center justify-center rounded-2xl bg-white text-[#731b24]">
                <MessageCircle className="h-6 w-6" strokeWidth={2} />
              </div>
              <h2 className="text-xl font-bold sm:text-2xl">Masih punya pertanyaan?</h2>
              <p className="mt-2 text-sm leading-relaxed text-white/80">
                Konsultasikan pilihan paket, pendaftaran, atau kendala LMS langsung bersama tim admin PKBM PUSTARA.
              </p>
            </div>
            <a
              href={KONTAK_ADMIN.waLink}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex shrink-0 items-center gap-2 rounded-xl bg-white px-5 py-3 text-sm font-bold text-[#731b24] shadow-lg transition hover:bg-[#fff5f6]"
            >
              <WhatsAppIcon className="h-5 w-5" />
              Mulai Konsultasi
            </a>
          </div>
        </div>
      </section>

      {/* ── Testimoni ────────────────────────────────────────────────── */}
      <section className="bg-[#faf7f7] px-5 py-16 sm:px-8">
        <div className="mx-auto max-w-6xl">
          <div className="text-center">
            <span className="inline-flex items-center gap-2 rounded-full bg-white px-3.5 py-1 text-[11px] font-bold uppercase tracking-wide text-[#731b24] shadow-sm">
              <Star className="h-3.5 w-3.5 fill-[#731b24]" />
              Cerita Belajar
            </span>
            <h2 className="mt-4 text-xl font-bold text-slate-900 sm:text-2xl">Testimoni Murid PUSTARA</h2>
          </div>
          <div className="mt-8 grid gap-4 md:grid-cols-3">
            {[
              {
                quote: "Materinya mudah dipahami dan bisa dibuka setelah pulang kerja. Saya makin percaya diri melanjutkan pendidikan.",
                name: "Murid Paket C",
                detail: "Pekerja Migran Indonesia",
              },
              {
                quote: "Admin dan wali kelas cepat membantu saat saya kesulitan mengakses kelas online. Pendampingannya sangat dirasakan.",
                name: "Murid Paket B",
                detail: "Peserta Sekolah Kesetaraan",
              },
              {
                quote: "Jadwal belajar fleksibel membuat saya tetap bisa bekerja sekaligus menuntaskan pelajaran dengan tenang.",
                name: "Murid Paket A",
                detail: "Peserta Sekolah Kesetaraan",
              },
            ].map((testimonial) => (
              <article key={testimonial.name} className="rounded-2xl border border-[#ead8da] bg-white p-6 shadow-sm">
                <Quote className="h-7 w-7 text-[#731b24]" fill="#731b24" strokeWidth={1.5} />
                <p className="mt-4 text-sm leading-relaxed text-slate-600">"{testimonial.quote}"</p>
                <div className="mt-5 border-t border-[#f0e3e4] pt-4">
                  <p className="text-sm font-bold text-[#731b24]">{testimonial.name}</p>
                  <p className="mt-0.5 text-xs text-slate-400">{testimonial.detail}</p>
                </div>
              </article>
            ))}
          </div>
        </div>
      </section>

      {/* ── Footer ───────────────────────────────────────────────────── */}
      <footer className="border-t border-[#ead8da] py-8 text-center">
        <p className="text-xs text-slate-400">
          {SEKOLAH.nama} ·{" "}
          <a href={`mailto:${KONTAK_ADMIN.email}`} className="font-medium text-[#731b24] hover:underline">
            {KONTAK_ADMIN.email}
          </a>
        </p>
      </footer>
    </div>
  );
}
