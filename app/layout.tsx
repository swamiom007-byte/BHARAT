import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "BHARAT AI — Create Without Limits",
  description: "A creative studio for video, music and stories. Made in India, created for the world.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
