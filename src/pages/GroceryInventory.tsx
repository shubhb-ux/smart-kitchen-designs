import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";

import flour from "@/assets/flour.jpg";
import cornFlour from "@/assets/corn-flour.jpg";
import pennyPasta from "@/assets/penny-pasta.jpg";
import spaghetti from "@/assets/spaghetti.jpg";
import macaroni from "@/assets/macaroni.jpg";
import blackOlives from "@/assets/black-olives.jpg";

const groceries = [
  { name: "Flour", image: flour, stock: 0.8 },
  { name: "Corn Flour", image: cornFlour, stock: 0.6 },
  { name: "Penny Pasta", image: pennyPasta, stock: 0.9 },
  { name: "Spaghetti", image: spaghetti, stock: 0.5 },
  { name: "Macaroni", image: macaroni, stock: 0.7 },
  { name: "Black Olives", image: blackOlives, stock: 0.4 },
];

const GroceryInventory = () => {
  return (
    <PageLayout>
      <div className="p-6 space-y-6">
        <h1 className="kitchen-page-title">Grocery Inventory</h1>

        <div className="grid grid-cols-2 md:grid-cols-3 gap-4">
          {groceries.map((item, i) => (
            <motion.div
              key={item.name}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: i * 0.06 }}
              className="kitchen-card overflow-hidden cursor-pointer"
            >
              <img
                src={item.image}
                alt={item.name}
                className="w-full h-[120px] object-cover"
              />
              <div className="p-3 space-y-2">
                <p className="font-semibold text-sm text-foreground">{item.name}</p>
                <div className="h-1.5 bg-muted rounded-full overflow-hidden">
                  <div
                    className="h-full rounded-full transition-all"
                    style={{
                      width: `${item.stock * 100}%`,
                      backgroundColor: item.stock > 0.5
                        ? "hsl(var(--kitchen-brown))"
                        : "hsl(var(--kitchen-saffron))",
                    }}
                  />
                </div>
              </div>
            </motion.div>
          ))}
        </div>
      </div>
    </PageLayout>
  );
};

export default GroceryInventory;
