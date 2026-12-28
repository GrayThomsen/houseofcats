import { BrowserRouter, Route, Routes } from "react-router";
import Layout from "./Layout.jsx";
import DashboardPage from "./components/pages/DashboardPage.jsx";
import RescueCentrePage from "./components/pages/RescueCentrePage.jsx";

import LocationPage from "./components/pages/LocationsPage.jsx";
import CustomerPage from "./components/pages/CustomersPage.jsx";
import NewCustomerPage from "./components/pages/NewCustomerPage.jsx";
import AdoptionPage from "./components/pages/AdoptionsPage.jsx";
import EditCustomerPage from "./components/pages/EditCustomerPage.jsx";

import LocationsPage from "./components/pages/LocationsPage.jsx";
import CustomersPage from "./components/pages/CustomersPage.jsx";
import StaffsPage from "./components/pages/StaffsPage.jsx";
import NotFoundPage from "./components/pages/NotFoundPage.jsx";
import RescueDetailPage from "./components/pages/RescueDetailPage.jsx";

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<Layout />}>
          <Route index element={<DashboardPage />} />
          <Route path="/dyreinternat" element={<RescueCentrePage />} />
          <Route path="/adoptioner" element={<AdoptionPage />} />
          <Route path="/kunder" element={<CustomerPage />} />
          <Route path="/kunder/:id/rediger" element={<EditCustomerPage />} />
          <Route path="/kunder/ny" element={<NewCustomerPage />} />
          <Route path="/lokationer" element={<LocationPage />} />

          <Route path="/dyreinternat/:id" element={<RescueDetailPage />} />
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
