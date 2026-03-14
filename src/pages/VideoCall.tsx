import { PhoneOff, Video, Mic } from "lucide-react";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";

const VideoCall = () => {
  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <div className="grid grid-cols-2 gap-4 h-[60vh]">
          {/* Main video (with play controls) */}
          <div className="bg-muted rounded-xl relative overflow-hidden flex items-center justify-center">
            <div className="w-16 h-16 rounded-full bg-card/60 flex items-center justify-center">
              <Video className="w-8 h-8 text-muted-foreground" />
            </div>
          </div>

          {/* Remote video */}
          <div className="bg-muted rounded-xl relative overflow-hidden flex items-end justify-center pb-8">
            <div className="flex gap-4">
              <motion.button
                whileTap={{ scale: 0.9 }}
                className="w-14 h-14 rounded-full bg-destructive flex items-center justify-center"
              >
                <PhoneOff className="w-6 h-6 text-destructive-foreground" />
              </motion.button>
              <motion.button
                whileTap={{ scale: 0.9 }}
                className="w-14 h-14 rounded-full bg-muted border border-border flex items-center justify-center"
              >
                <Video className="w-6 h-6 text-muted-foreground" />
              </motion.button>
              <motion.button
                whileTap={{ scale: 0.9 }}
                className="w-14 h-14 rounded-full bg-muted border border-border flex items-center justify-center"
              >
                <Mic className="w-6 h-6 text-muted-foreground" />
              </motion.button>
            </div>
          </div>
        </div>
      </div>
    </PageLayout>
  );
};

export default VideoCall;
