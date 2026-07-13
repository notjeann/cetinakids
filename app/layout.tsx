import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Cetina Kids · Currículo",
  description: "Biblioteca curricular Cetina Kids"
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="es"><body>{children}</body></html>;
}
