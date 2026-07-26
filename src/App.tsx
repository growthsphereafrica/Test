import { Toaster } from "@/components/ui/toaster";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Routes, Route } from "react-router-dom";
import { SoundProvider } from "@/sika/sound";
import { RouteSoundPrompter } from "@/components/sika/RouteSoundPrompter";
import { PageActionsProvider } from "@/sika/usePageActions";
import { AuthProvider } from "@/sika/useAuth";
import { DwomuProvider } from "@/sika/dwomu";

import Index from "./pages/Index";
import Record from "./pages/Record";
import History from "./pages/History";
import Dashboard from "./pages/Dashboard";
import Live from "./pages/Live";
import Receipt from "./pages/Receipt";
import Referral from "./pages/Referral";
import Help from "./pages/Help";
import NotFound from "./pages/NotFound";
import Login from "./pages/Login";
import Inventory from "./pages/Inventory";
import TypeRequest from "./pages/TypeRequest";
import Settings from "./pages/Settings";
import GhanaNlpTest from "./pages/GhanaNlpTest";
import VoiceTest from "./pages/VoiceTest";
import AdminExport from "./pages/AdminExport";

const queryClient = new QueryClient();

const App = () => (
  <QueryClientProvider client={queryClient}>
    <TooltipProvider>
      <AuthProvider>
        <SoundProvider>
          <PageActionsProvider>
            <DwomuProvider>
              <Toaster />
              <Sonner />
              <BrowserRouter>
                <RouteSoundPrompter />
                <Routes>
                  <Route path="/login" element={<Login />} />
                  <Route path="/" element={<Index />} />
                  <Route path="/record" element={<Record />} />
                  <Route path="/record/:type" element={<Record />} />
                  <Route path="/dashboard" element={<Dashboard />} />
                  <Route path="/history" element={<History />} />
                  <Route path="/receipt" element={<Receipt />} />
                  <Route path="/referral" element={<Referral />} />
                  <Route path="/live" element={<Live />} />
                  <Route path="/help" element={<Help />} />
                  <Route path="/inventory" element={<Inventory />} />
                  <Route path="/type" element={<TypeRequest />} />
                  <Route path="/settings" element={<Settings />} />
                  <Route path="/ghananlp-test" element={<GhanaNlpTest />} />
                  <Route path="/voice-test" element={<VoiceTest />} />
                  <Route path="/admin/export" element={<AdminExport />} />
                  {/* ADD ALL CUSTOM ROUTES ABOVE THE CATCH-ALL "*" ROUTE */}
                  <Route path="*" element={<NotFound />} />
                </Routes>
              </BrowserRouter>
            </DwomuProvider>
          </PageActionsProvider>
        </SoundProvider>
      </AuthProvider>
    </TooltipProvider>
  </QueryClientProvider>
);

export default App;
