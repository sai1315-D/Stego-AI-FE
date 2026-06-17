import { motion } from "framer-motion";

export default function BinaryRain() {
  const rows = Array.from({ length: 20 });

  return (
    <>
      {rows.map((_, i) => (
        <motion.div
          key={i}
          className="
          absolute
          text-cyan-400/10
          text-xs
          whitespace-nowrap
          "
          initial={{
            x: i * 80,
            y: -200
          }}
          animate={{
            y: window.innerHeight + 300
          }}
          transition={{
            duration: 30,
            repeat: Infinity,
            ease: "linear",
            delay: i
          }}
        >
          {"010101100101011001010101"}
        </motion.div>
      ))}
    </>
  );
}
