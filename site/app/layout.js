import './globals.css';

export const metadata = {
  title: 'Skimmer Buddy: do you like the idea?',
  description: 'A free, local quote notebook for macOS and Windows. Tell us what you think.',
  icons: { icon: '/skimmer_mark.svg' },
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
