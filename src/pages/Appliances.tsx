import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";

import microwave from "@/assets/appliance-microwave.png";
import kettle from "@/assets/appliance-kettle.png";
import stove from "@/assets/appliance-stove.png";
import hood from "@/assets/appliance-hood.png";
import oven from "@/assets/appliance-oven.png";
import dishwasher from "@/assets/appliance-dishwasher.png";
import blender from "@/assets/appliance-blender.png";
import moka from "@/assets/appliance-moka.png";

const appliances = [
  { name: "Microwave", image: microwave },
  { name: "Kettle", image: kettle },
  { name: "Stove", image: stove },
  { name: "Hood", image: hood },
  { name: "Oven", image: oven, link: "/appliance/oven" },
  { name: "Dishwasher", image: dishwasher },
  { name: "Blender", image: blender },
  { name: "Moka Pot", image: moka },
];

const Appliances = () => {
  const navigate = useNavigate();

  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <h1 className="kitchen-page-title">Appliances</h1>

        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          {appliances.map((item, i) => (
            <motion.div
              key={item.name}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: i * 0.05 }}
              className="kitchen-item-card p-4 flex items-center justify-center aspect-square cursor-pointer"
              onClick={() => item.link && navigate(item.link)}
            >
              <img
                src={item.image}
                alt={item.name}
                className="w-3/4 h-3/4 object-contain"
              />
            </motion.div>
          ))}
        </div>
      </div>
    </PageLayout>
  );
};

export default Appliances;
