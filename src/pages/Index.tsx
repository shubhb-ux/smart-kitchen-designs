import { useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";

import proteinSalad from "@/assets/protein-salad.jpg";
import pestoPasta from "@/assets/pesto-pasta.jpg";
import whitePasta from "@/assets/white-pasta.jpg";
import redSaucePasta from "@/assets/red-sauce-pasta.jpg";
import meatWrap from "@/assets/meat-wrap.jpg";
import routineBuilding from "@/assets/routine-building.jpg";

const recipes = [
  { name: "Protein Salad", kcal: 300, image: proteinSalad },
  { name: "Pesto Pasta", kcal: 300, image: pestoPasta },
  { name: "White Pasta", kcal: 300, image: whitePasta },
  { name: "Red sauce Pasta", kcal: 300, image: redSaucePasta, link: "/recipe" },
  { name: "Meat Wrap", kcal: 300, image: meatWrap },
];

const Index = () => {
  const navigate = useNavigate();

  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <h1 className="kitchen-page-title">Recent Recipes</h1>

        {/* Recipe Carousel */}
        <div className="flex gap-4 overflow-x-auto pb-2 -mx-2 px-2 snap-x">
          {recipes.map((recipe, i) => (
            <motion.div
              key={recipe.name}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: i * 0.08, duration: 0.3 }}
              className="kitchen-card min-w-[160px] w-[160px] flex-shrink-0 cursor-pointer snap-start overflow-hidden"
              onClick={() => recipe.link && navigate(recipe.link)}
            >
              <img
                src={recipe.image}
                alt={recipe.name}
                className="w-full h-[100px] object-cover"
              />
              <div className="p-3">
                <p className="font-semibold text-sm text-foreground">{recipe.name}</p>
                <p className="text-xs text-muted-foreground">{recipe.kcal} Kcl.</p>
              </div>
            </motion.div>
          ))}
        </div>

        {/* Navigation Grid */}
        <div className="grid grid-cols-2 gap-4">
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.3 }}
            className="kitchen-item-card p-5 cursor-pointer"
            onClick={() => navigate("/grocery")}
          >
            <span className="text-lg font-semibold text-secondary-foreground">Grocery</span>
          </motion.div>

          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.35 }}
            className="kitchen-item-card overflow-hidden cursor-pointer relative"
            onClick={() => navigate("/routines")}
          >
            <img
              src={routineBuilding}
              alt="Routine Building"
              className="absolute inset-0 w-full h-full object-cover opacity-40"
            />
            <div className="relative p-5">
              <span className="text-lg font-semibold text-secondary-foreground">Routine Building</span>
            </div>
          </motion.div>

          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.4 }}
            className="kitchen-item-card p-5 cursor-pointer"
            onClick={() => navigate("/appliances")}
          >
            <span className="text-lg font-semibold text-secondary-foreground">Appliance</span>
          </motion.div>

          <div />
        </div>
      </div>
    </PageLayout>
  );
};

export default Index;
