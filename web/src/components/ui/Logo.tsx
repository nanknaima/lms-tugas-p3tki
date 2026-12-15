/** Lambang PUSTARA (Pustaka Nusantara) — buku terbuka di atas gelombang laut, dengan matahari terbit. */
export function LogoMark({ className = "h-16 w-16" }: { className?: string }) {
  return (
    <svg viewBox="0 0 64 64" role="img" aria-label="Logo PUSTARA" className={`shrink-0 ${className}`}>
      <circle cx="32" cy="32" r="31" fill="#0f766e" stroke="#ffffff" strokeWidth="2" />
      <circle cx="32" cy="19" r="6" fill="#fbbf24" />
      <path d="M31 28c-5-3.5-11-4.5-17-4v17c6-.5 12 .5 17 4z" fill="#ffffff" />
      <path d="M33 28c5-3.5 11-4.5 17-4v17c-6-.5-12 .5-17 4z" fill="#ccfbf1" />
      <path
        d="M15 48c3.4-2.5 6.8-2.5 10.2 0s6.8 2.5 10.2 0 6.8-2.5 10.2 0c1.2.9 2.3 1.4 3.4 1.7"
        fill="none"
        stroke="#fbbf24"
        strokeWidth="2.5"
        strokeLinecap="round"
      />
    </svg>
  );
}

/** Logo lengkap: lambang dengan tulisan "PUSTARA / Pustaka Nusantara" di bawahnya (untuk latar gelap). */
export function LogoStacked({ markClassName = "h-20 w-20" }: { markClassName?: string }) {
  return (
    <div className="inline-flex flex-col items-center text-center text-white">
      <LogoMark className={markClassName} />
      <span className="mt-3 text-2xl font-extrabold leading-none tracking-widest">PUSTARA</span>
      <span className="mt-1.5 text-xs font-medium tracking-wide text-white/85">Pustaka Nusantara</span>
    </div>
  );
}
