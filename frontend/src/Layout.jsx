import Header from "./components/global/Header.jsx";
import Footer from "./components/global/Footer.jsx";
import ErrorBoundary from "./components/global/ErrorBoundary.jsx";
import {Outlet} from "react-router";

export default function MainLayout() {
  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="mx-auto w-full flex-1 px-4 py-6 sm:px-6 lg:px-8">
        <ErrorBoundary>
          <Outlet />
        </ErrorBoundary>
      </main>
      <Footer />
    </div>
  );
}
