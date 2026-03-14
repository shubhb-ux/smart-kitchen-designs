import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { CheckCircle2 } from "lucide-react";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";

const initialTasks = [
  { id: 1, name: "Laundry", done: true },
  { id: 2, name: "Watering plants", done: true },
  { id: 3, name: "Vacuuming house", done: false },
  { id: 4, name: "Home Workout", done: false },
  { id: 5, name: "Reading a book", done: false },
];

const RoutineBuilding = () => {
  const navigate = useNavigate();
  const [tasks, setTasks] = useState(initialTasks);

  const toggleTask = (id: number) => {
    setTasks(tasks.map(t => t.id === id ? { ...t, done: !t.done } : t));
  };

  const allDone = tasks.every(t => t.done);

  if (allDone) {
    navigate("/routine-complete");
  }

  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <h1 className="kitchen-page-title">Routine Building</h1>

        <div className="space-y-3">
          {tasks.map((task, i) => (
            <motion.button
              key={task.id}
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ delay: i * 0.05 }}
              layout
              className={`w-full kitchen-item-card p-5 rounded-xl flex items-center justify-between text-left transition-all ${
                task.done ? "ring-1 ring-kitchen-green/30" : ""
              }`}
              onClick={() => {
                if (!task.done) {
                  navigate("/task-detail", { state: { task } });
                } else {
                  toggleTask(task.id);
                }
              }}
            >
              <span className="text-lg font-semibold text-secondary-foreground">{task.name}</span>
              {task.done && (
                <CheckCircle2 className="w-7 h-7 text-kitchen-green flex-shrink-0" />
              )}
            </motion.button>
          ))}
        </div>
      </div>
    </PageLayout>
  );
};

export default RoutineBuilding;
