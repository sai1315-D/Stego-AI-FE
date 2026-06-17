import React from 'react';
import { motion } from 'framer-motion';
import { FiLock, FiShield, FiAlertTriangle, FiActivity, FiCpu, FiKey, FiDatabase } from 'react-icons/fi';

export function HUDLabel({ icon: Icon, title, subtitle, color = 'cyan', delay = 0 }) {
  const colorMap = {
    cyan: 'border-cyan-500/30 text-cyan-400 bg-cyan-950/20 shadow-cyan-500/5',
    red: 'border-red-500/30 text-red-400 bg-red-950/20 shadow-red-500/5',
    green: 'border-emerald-500/30 text-emerald-400 bg-emerald-950/20 shadow-emerald-500/5',
  };

  const glowMap = {
    cyan: 'shadow-[0_0_15px_rgba(0,240,255,0.08)]',
    red: 'shadow-[0_0_15px_rgba(239,68,68,0.08)]',
    green: 'shadow-[0_0_15px_rgba(16,185,129,0.08)]',
  };

  return (
    <motion.div
      initial={{ opacity: 0, scale: 0.95 }}
      animate={{ 
        opacity: [0.8, 1, 0.8],
        scale: 1,
        y: [0, -8, 0]
      }}
      transition={{
        y: {
          duration: 5 + delay,
          repeat: Infinity,
          ease: "easeInOut",
        },
        opacity: {
          duration: 3 + delay,
          repeat: Infinity,
          ease: "easeInOut",
        }
      }}
      className={`flex items-center gap-3 border px-4 py-2.5 rounded-lg backdrop-blur-md w-fit select-none font-mono ${colorMap[color]} ${glowMap[color]} transition-all hover:scale-105 duration-300 hover:border-cyan-400/60`}
    >
      <div className="shrink-0">
        <Icon size={16} className={color === 'red' ? 'animate-pulse' : ''} />
      </div>
      <div className="flex flex-col text-left">
        <span className="text-[9px] uppercase tracking-wider text-slate-400/80 font-medium">
          {title}
        </span>
        <span className="text-[10px] font-black tracking-widest uppercase text-white">
          {subtitle}
        </span>
      </div>
    </motion.div>
  );
}

export default function EncryptionLabels() {
  return null;
}
