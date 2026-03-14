import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";
import redSaucePastaVideo from "@/assets/red-sauce-pasta-video.jpg";

const RoutineComplete = () => {
  const navigate = useNavigate();

  return (
    <PageLayout>
      <div className="relative min-h-[80vh] flex items-center justify-center p-6">
        {/* Background image */}
        <div className="absolute inset-0 overflow-hidden">
          <img
            src={redSaucePastaVideo}
            alt="Background"
            className="w-full h-full object-cover blur-md opacity-60"
          />
        </div>

        {/* Celebration circle */}
        <motion.div
          initial={{ scale: 0, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          transition={{ type: "spring", stiffness: 200, damping: 15 }}
          className="relative w-72 h-72 rounded-full bg-accent flex flex-col items-center justify-center text-center cursor-pointer"
          onClick={() => navigate("/")}
        >
          <span className="text-4xl font-extrabold text-kitchen-saffron leading-tight">
            Yeah!
          </span>
          <span className="text-5xl font-black text-kitchen-saffron leading-tight">
            YOU
          </span>
          <span className="text-4xl font-extrabold text-kitchen-saffron leading-tight">
            DID IT
          </span>
        </motion.div>
      </div>
    </PageLayout>
  );
};

export default RoutineComplete;
