import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Route, Routes } from "react-router-dom";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { Toaster } from "@/components/ui/toaster";
import { TooltipProvider } from "@/components/ui/tooltip";
import Index from "./pages/Index";
import RecipeDetail from "./pages/RecipeDetail";
import CallAssistance from "./pages/CallAssistance";
import VideoCall from "./pages/VideoCall";
import Contacts from "./pages/Contacts";
import GroceryInventory from "./pages/GroceryInventory";
import Appliances from "./pages/Appliances";
import ApplianceDetail from "./pages/ApplianceDetail";
import RoutineBuilding from "./pages/RoutineBuilding";
import TaskDetail from "./pages/TaskDetail";
import RoutineComplete from "./pages/RoutineComplete";
import NotFound from "./pages/NotFound";

const queryClient = new QueryClient();

const App = () => (
  <QueryClientProvider client={queryClient}>
    <TooltipProvider>
      <Toaster />
      <Sonner />
      <BrowserRouter>
        <Routes>
          <Route path="/" element={<Index />} />
          <Route path="/recipe" element={<RecipeDetail />} />
          <Route path="/call-assistance" element={<CallAssistance />} />
          <Route path="/video-call" element={<VideoCall />} />
          <Route path="/contacts" element={<Contacts />} />
          <Route path="/grocery" element={<GroceryInventory />} />
          <Route path="/appliances" element={<Appliances />} />
          <Route path="/appliance/oven" element={<ApplianceDetail />} />
          <Route path="/routines" element={<RoutineBuilding />} />
          <Route path="/task-detail" element={<TaskDetail />} />
          <Route path="/routine-complete" element={<RoutineComplete />} />
          <Route path="*" element={<NotFound />} />
        </Routes>
      </BrowserRouter>
    </TooltipProvider>
  </QueryClientProvider>
);

export default App;
