import { Mic } from "lucide-react";

const SpeakToNavigate = () => {
  return (
    <div className="kitchen-nav-bar">
      <div className="w-12 h-12 rounded-full border-2 border-primary-foreground flex items-center justify-center flex-shrink-0">
        <Mic className="w-5 h-5" />
      </div>
      <span className="text-lg font-medium">Speak to navigate</span>
    </div>
  );
};

export default SpeakToNavigate;
