import Header from "./components/Header.jsx";
import Footer from "./components/Footer.jsx";

export default function MainLayout({ children }) {
  return (
    <div className="flex min-h-screen flex-col">
      {/* Sørger for header, main og footer placeret korrekt */}
      <Header />
      <main className="mx-auto w-full flex-1 px-4 py-6 sm:px-6 lg:px-8">{children}</main> {/* Main content */}
      <Footer />
    </div>
  );
}
