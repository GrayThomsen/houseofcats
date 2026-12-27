import { BrowserRouter, Route, Routes } from "react-router";
import Layout from "./Layout.jsx";
import DashboardPage from "./components/pages/DashboardPage.jsx";
import RescueCentrePage from "./components/pages/RescueCentrePage.jsx";
import LocationPage from "./components/pages/LocationsPage.jsx";
import CustomerPage from "./components/pages/CustomersPage.jsx";
import NewCustomerPage from "./components/pages/NewCustomerPage.jsx";
import NotFoundPage from "./components/pages/NotFoundPage.jsx";

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Layout />}>
          <Route index element={<DashboardPage />} />
          <Route path="dyreinternat" element={<RescueCentrePage />} />
          <Route path="kunder" element={<CustomerPage />} />
          <Route path="kunder/ny" element={<NewCustomerPage />} />
          <Route path="lokationer" element={<LocationPage />} />
          <Route path="*" element={<NotFoundPage />} />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}

export default App;
