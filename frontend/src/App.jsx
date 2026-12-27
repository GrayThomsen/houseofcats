import { BrowserRouter, Route, Routes } from "react-router";
import Layout from "./Layout.jsx";
import DashboardPage from "./components/pages/DashboardPage.jsx";
import RescueCentrePage from "./components/pages/RescueCentrePage.jsx";
import LocationPage from "./components/pages/LocationsPage.jsx";
import CustomerPage from "./components/pages/CustomersPage.jsx";
import NewCustomerPage from "./components/pages/NewCustomerPage.jsx";
import AdoptionPage from "./components/pages/AdoptionsPage.jsx";

function App() {
  return (
    <BrowserRouter>
      <Layout>
        <Routes>
          <Route path="/" element={<DashboardPage />} />
          <Route path="/dyreinternat" element={<RescueCentrePage />} />
          <Route path="/adoptioner" element={<AdoptionPage />} />
          <Route path="/kunder" element={<CustomerPage />} />
          <Route path="/kunder/ny" element={<NewCustomerPage />} />
          <Route path="/lokationer" element={<LocationPage />} />{" "}
        </Routes>
      </Layout>
    </BrowserRouter>
  );
}

export default App;
