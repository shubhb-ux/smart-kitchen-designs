import { useState } from "react";
import { Plus, Minus } from "lucide-react";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";
import oven from "@/assets/appliance-oven.png";

const ApplianceDetail = () => {
  const [isOn, setIsOn] = useState(true);
  const [minutes, setMinutes] = useState(12);
  const [seconds] = useState(30);

  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <h1 className="kitchen-page-title">Appliances</h1>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-8 items-start">
          {/* Appliance Image */}
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            className="kitchen-item-card p-8 flex items-center justify-center aspect-square max-w-sm"
          >
            <img src={oven} alt="Oven" className="w-3/4 h-3/4 object-contain" />
          </motion.div>

          {/* Controls */}
          <div className="space-y-8">
            {/* On/Off Toggle */}
            <div className="flex gap-4">
              <button
                className={`flex-1 py-4 rounded-xl font-bold text-lg transition-all ${
                  isOn ? "bg-primary text-primary-foreground" : "bg-muted text-muted-foreground"
                }`}
                onClick={() => setIsOn(true)}
              >
                On
              </button>
              <button
                className={`flex-1 py-4 rounded-xl font-bold text-lg transition-all ${
                  !isOn ? "bg-primary text-primary-foreground" : "bg-muted text-muted-foreground"
                }`}
                onClick={() => setIsOn(false)}
              >
                Off
              </button>
            </div>

            {/* Timer */}
            <div className="flex items-center justify-center gap-6">
              <button
                className="w-12 h-12 rounded-full bg-primary text-primary-foreground flex items-center justify-center"
                onClick={() => setMinutes((m) => m + 1)}
              >
                <Plus className="w-6 h-6" />
              </button>
              <span className="text-3xl font-mono font-bold text-foreground tabular-nums tracking-tight">
                {String(0).padStart(2, "0")}:{String(minutes).padStart(2, "0")}:{String(seconds).padStart(2, "0")}
              </span>
              <button
                className="w-12 h-12 rounded-full bg-primary text-primary-foreground flex items-center justify-center"
                onClick={() => setMinutes((m) => Math.max(0, m - 1))}
              >
                <Minus className="w-6 h-6" />
              </button>
            </div>
          </div>
        </div>
      </div>
    </PageLayout>
  );
};

export default ApplianceDetail;
