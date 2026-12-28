import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "TraceGuard AI | Device Security",
  description: "Track your devices. Protect what matters."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}