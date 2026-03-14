import { Phone } from "lucide-react";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";

const CallAssistance = () => {
  return (
    <PageLayout>
      <div className="flex items-center justify-center min-h-[80vh] p-6">
        <motion.div
          initial={{ opacity: 0, scale: 0.9 }}
          animate={{ opacity: 1, scale: 1 }}
          className="kitchen-card p-12 text-center max-w-md w-full"
        >
          <div className="w-20 h-20 mx-auto mb-6 flex items-center justify-center">
            <Phone className="w-16 h-16 text-foreground" />
          </div>
          <h1 className="text-2xl font-bold text-foreground">Calling for Assistance</h1>
        </motion.div>
      </div>
    </PageLayout>
  );
};

export default CallAssistance;
