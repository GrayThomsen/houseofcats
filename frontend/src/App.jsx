import { BrowserRouter, Route, Routes } from "react-router";
import Layout from "./Layout.jsx";
import DashboardPage from "./components/pages/DashboardPage.jsx";
import RescueCentrePage from "./components/pages/RescueCentrePage.jsx";
import RescueDetailPage from "./components/pages/RescueDetailPage.jsx";

import LocationPage from "./pages/LocationsPage.jsx";
import CustomerPage from "./pages/CustomersPage.jsx";
import CreateAdoptionPage from "./pages/CreateAdoptionPage.jsx";
import AdoptionPage from "./pages/AdoptionsPage.jsx";

import LocationsPage from "./pages/LocationsPage.jsx";
import CustomersPage from "./pages/CustomersPage.jsx";
import StaffsPage from "./pages/StaffsPage.jsx";
import NotFoundPage from "./pages/NotFoundPage.jsx";

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<Layout />}>
          <Route index element={<DashboardPage />} />
          <Route path="/dyreinternat" element={<RescueCentrePage />} />
          <Route path="/dyreinternat/:id" element={<RescueDetailPage />} />
          <Route path="/adoptioner" element={<AdoptionPage />} />
          <Route path="/adoptioner/registrer" element={<CreateAdoptionPage />} />
          <Route path="/kunder" element={<CustomerPage />} />
          <Route path="/lokationer" element={<LocationPage />} />
          <Route path="/kunder" element={<CustomersPage />} />
          <Route path="/lokationer" element={<LocationsPage />} />
          <Route path="/medarbejdere" element={<StaffsPage />} />
          <Route path="*" element={<NotFoundPage />} />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}

export default App;
