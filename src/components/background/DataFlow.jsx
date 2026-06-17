import { useMemo } from "react";
import { motion } from "framer-motion";

export default function DataFlow() {
  // Generate random heights, delays, and durations on mount
  const topVal = useMemo(() => `${10 + Math.random() * 80}%`, []);
  const delayVal = useMemo(() => Math.random() * 6, []);
  const durationVal = useMemo(() => 8 + Math.random() * 8, []);

  return (
    <motion.div
      className="absolute h-[1.5px] w-32 bg-cyan-400/80 blur-[1px] pointer-events-none"
      style={{ top: topVal }}
      animate={{
        x: ["-15vw", "105vw"]
      }}
      transition={{
        duration: durationVal,
        repeat: Infinity,
        ease: "linear",
        delay: delayVal
      }}
    />
  );
}
