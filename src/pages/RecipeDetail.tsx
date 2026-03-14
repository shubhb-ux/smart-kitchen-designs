import { useNavigate } from "react-router-dom";
import { Play, Accessibility } from "lucide-react";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";
import redSaucePastaVideo from "@/assets/red-sauce-pasta-video.jpg";

const RecipeDetail = () => {
  const navigate = useNavigate();

  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <div className="flex items-center justify-between">
          <h1 className="kitchen-page-title">Red sauce pasta Recipe</h1>
          <button
            className="flex items-center gap-2 text-foreground font-semibold"
            onClick={() => navigate("/call-assistance")}
          >
            <Accessibility className="w-5 h-5" />
            Call for Assistance
          </button>
        </div>

        {/* Video Player */}
        <motion.div
          initial={{ opacity: 0, scale: 0.98 }}
          animate={{ opacity: 1, scale: 1 }}
          className="relative rounded-xl overflow-hidden aspect-video bg-foreground/10"
        >
          <img
            src={redSaucePastaVideo}
            alt="Red sauce pasta cooking"
            className="w-full h-full object-cover"
          />
          <div className="absolute inset-0 flex items-center justify-center">
            <div className="w-16 h-16 rounded-full bg-card/60 flex items-center justify-center backdrop-blur-sm">
              <Play className="w-8 h-8 text-foreground fill-foreground" />
            </div>
          </div>
          {/* Progress bar */}
          <div className="absolute bottom-0 left-0 right-0 p-3 flex items-center gap-2">
            <span className="text-xs text-card font-mono">00:00</span>
            <div className="flex-1 h-1 bg-card/30 rounded-full overflow-hidden">
              <div className="h-full w-1/4 bg-destructive rounded-full" />
            </div>
            <span className="text-xs text-card font-mono">35:00</span>
          </div>
        </motion.div>

        {/* Involve Others */}
        <button
          className="flex items-center gap-3 text-foreground font-semibold text-lg"
          onClick={() => navigate("/contacts")}
        >
          <Accessibility className="w-6 h-6" />
          Involve Others
        </button>
      </div>
    </PageLayout>
  );
};

export default RecipeDetail;
