import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { Phone, Video, MessageSquare, User } from "lucide-react";
import { motion } from "framer-motion";
import PageLayout from "@/components/PageLayout";

const contacts = [
  { name: "Dave", phone: "0798654354", email: "dave2000@email.com" },
  { name: "Jason", phone: "0798654355", email: "jason@email.com" },
  { name: "Phredy", phone: "0798654356", email: "phredy@email.com" },
  { name: "Sibill", phone: "0798654357", email: "sibill@email.com" },
];

const Contacts = () => {
  const navigate = useNavigate();
  const [selected, setSelected] = useState(contacts[0]);

  return (
    <PageLayout>
      <div className="p-6">
        <h1 className="kitchen-page-title mb-6">Contacts</h1>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {/* Contact List */}
          <div className="space-y-3">
            {contacts.map((contact, i) => (
              <motion.button
                key={contact.name}
                initial={{ opacity: 0, x: -20 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ delay: i * 0.05 }}
                className={`w-full text-left kitchen-item-card p-5 rounded-xl font-semibold text-lg transition-all ${
                  selected.name === contact.name
                    ? "ring-2 ring-primary"
                    : ""
                }`}
                onClick={() => setSelected(contact)}
              >
                {contact.name}
              </motion.button>
            ))}
          </div>

          {/* Contact Details */}
          <motion.div
            key={selected.name}
            initial={{ opacity: 0, x: 20 }}
            animate={{ opacity: 1, x: 0 }}
            className="text-center space-y-4"
          >
            <h2 className="text-lg font-bold text-foreground">Details</h2>
            <div className="w-24 h-24 mx-auto rounded-full bg-accent flex items-center justify-center">
              <User className="w-12 h-12 text-muted-foreground" />
            </div>
            <h3 className="text-xl font-bold text-foreground">{selected.name}</h3>
            <div className="flex justify-center gap-6">
              <button
                className="w-12 h-12 rounded-full bg-accent flex items-center justify-center"
                onClick={() => navigate("/video-call")}
              >
                <Phone className="w-5 h-5 text-foreground" />
              </button>
              <button
                className="w-12 h-12 rounded-full bg-accent flex items-center justify-center"
                onClick={() => navigate("/video-call")}
              >
                <Video className="w-5 h-5 text-foreground" />
              </button>
              <button className="w-12 h-12 rounded-full bg-accent flex items-center justify-center">
                <MessageSquare className="w-5 h-5 text-foreground" />
              </button>
            </div>
            <p className="text-lg font-semibold text-foreground">{selected.phone}</p>
            <p className="text-base text-foreground">{selected.email}</p>
          </motion.div>
        </div>
      </div>
    </PageLayout>
  );
};

export default Contacts;
