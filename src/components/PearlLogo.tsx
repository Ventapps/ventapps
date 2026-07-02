import pearl from "@/assets/pearl-logo.png";

interface PearlLogoProps {
  size?: number;
  className?: string;
}

/**
 * Pearl brand mark — interactive, glossy, iridescent.
 * Hover: subtle scale + brighter halo. Idle: soft breathing glow.
 */
export function PearlLogo({ size = 36, className = "" }: PearlLogoProps) {
  return (
    <span
      className={`relative inline-block shrink-0 ${className}`}
      style={{ width: size, height: size }}
    >
      {/* outer halo */}
      <span
        className="absolute inset-[-25%] rounded-full opacity-60 blur-md transition-opacity duration-500 group-hover:opacity-100"
        style={{
          background:
            "radial-gradient(circle, oklch(0.9 0.08 220 / 0.55), transparent 65%)",
          animation: "pearl-breathe 3.5s ease-in-out infinite",
        }}
        aria-hidden
      />
      <img
        src={pearl}
        alt="Ventapps"
        width={size * 2}
        height={size * 2}
        loading="lazy"
        className="relative h-full w-full rounded-full object-cover drop-shadow-[0_2px_6px_rgba(15,50,90,0.35)] transition-transform duration-500 hover:scale-110"
      />
      {/* specular sparkle */}
      <span
        className="pointer-events-none absolute left-[18%] top-[15%] h-[22%] w-[22%] rounded-full bg-white/85 blur-[1px]"
        aria-hidden
      />
      <span
        className="pointer-events-none absolute right-[22%] bottom-[22%] h-[8%] w-[8%] rounded-full bg-white/70"
        aria-hidden
      />
    </span>
  );
}
