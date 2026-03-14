import { ReactNode } from "react";
import SpeakToNavigate from "./SpeakToNavigate";

interface PageLayoutProps {
  children: ReactNode;
}

const PageLayout = ({ children }: PageLayoutProps) => {
  return (
    <div className="min-h-screen bg-background pb-20">
      {children}
      <SpeakToNavigate />
    </div>
  );
};

export default PageLayout;
