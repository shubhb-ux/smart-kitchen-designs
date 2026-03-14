import { useNavigate, useLocation } from "react-router-dom";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";
import laundry from "@/assets/laundry.jpg";

const TaskDetail = () => {
  const navigate = useNavigate();
  const location = useLocation();
  const task = location.state?.task || { name: "Laundry" };

  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <h2 className="text-xl font-bold text-foreground">Tasks Detail</h2>

        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="rounded-xl overflow-hidden"
        >
          <img
            src={laundry}
            alt={task.name}
            className="w-full h-[250px] object-cover rounded-xl"
          />
        </motion.div>

        <p className="text-lg font-semibold text-foreground">
          Load the machine and start it
        </p>

        <motion.button
          whileTap={{ scale: 0.97 }}
          className="w-full kitchen-btn-dark text-lg py-4"
          onClick={() => navigate(-1)}
        >
          Mark as done
        </motion.button>
      </div>
    </PageLayout>
  );
};

export default TaskDetail;
