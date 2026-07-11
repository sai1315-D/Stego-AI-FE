import React, { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { FiLock, FiMail, FiUser, FiShield, FiEye, FiEyeOff, FiAlertTriangle, FiActivity, FiCpu, FiKey, FiDatabase, FiCheckCircle } from 'react-icons/fi';
import { motion } from 'framer-motion';

import NetworkMesh from '../components/background/NetworkMesh';
import { HUDLabel } from '../components/background/EncryptionLabels';
import { api } from '../services/api';

export default function Register() {
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState('');
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!name || !email || !password || !confirmPassword) {
      setError('All security parameters must be established.');
      return;
    }

    if (password !== confirmPassword) {
      setError('Passphrase confirmation mismatch.');
      return;
    }

    if (password.length < 6) {
      setError('Passphrase must contain at least 6 bytes.');
      return;
    }

    setIsLoading(true);
    setError('');

    try {
      await api.register(name.trim(), email.trim(), password, confirmPassword);
      navigate('/');
    } catch (err) {
      setError(err.message || 'Identity declaration failed.');
    } finally {
      setIsLoading(false);
    }
  };

  // FLOATING BADGES MAPPING (Matching login layout)
  const leftHUDLabels = [
    { icon: FiLock, title: "AES-256", subtitle: "ENCRYPTED", color: "cyan", delay: 0 },
    { icon: FiShield, title: "SECURE CHANNEL", subtitle: "ESTABLISHED", color: "cyan", delay: 1.2 },
    { icon: FiAlertTriangle, title: "THREAT DETECTED", subtitle: "ISOLATED", color: "red", delay: 0.6 },
    { icon: FiActivity, title: "REAL-TIME", subtitle: "ANALYSIS", color: "cyan", delay: 1.8 }
  ];

  const rightHUDLabels = [
    { icon: FiCpu, title: "DATA PACKET", subtitle: "XF9A 9C20 1DAE", color: "cyan", delay: 0.3 },
    { icon: FiKey, title: "RSA-4096", subtitle: "VERIFIED", color: "cyan", delay: 1.5 },
    { icon: FiActivity, title: "AI SCANNER", subtitle: "ACTIVE", color: "green", delay: 0.9 },
    { icon: FiShield, title: "SECURE NODE", subtitle: "ONLINE", color: "cyan", delay: 2.1 },
    { icon: FiDatabase, title: "ENCRYPTED", subtitle: "CONNECTION", color: "cyan", delay: 0.7 }
  ];

  return (
    <div className="relative h-screen bg-[#050a18] text-white flex flex-col justify-between overflow-x-hidden overflow-y-auto p-4 scrollbar-cyber">
      {/* Background Cinematic Canvas */}
      <NetworkMesh />

      {/* Main Container */}
      <div className="relative z-10 flex-1 flex items-center justify-center max-w-7xl w-full mx-auto py-8">
        
        {/* Left Side Floating HUD Badges */}
        <div className="hidden xl:flex flex-col gap-8 w-80 shrink-0 items-start pl-8">
          {leftHUDLabels.map((lbl, idx) => (
            <HUDLabel key={idx} icon={lbl.icon} title={lbl.title} subtitle={lbl.subtitle} color={lbl.color} delay={lbl.delay} />
          ))}
        </div>

        {/* Central Auth Container & Hologram */}
        <div className="relative flex-1 flex flex-col items-center max-w-md w-full mx-4">
          
          {/* Holographic Projection Pad beneath the Card */}
          <div className="absolute bottom-[-130px] left-1/2 -translate-x-1/2 w-[550px] h-[260px] pointer-events-none z-0 flex items-center justify-center">
            <div className="relative w-full h-full" style={{ perspective: '800px' }}>
              <div className="absolute inset-0 flex items-center justify-center" style={{ transform: 'rotateX(75deg)' }}>
                {/* Central Soft light glow */}
                <div className="absolute w-[200px] h-[200px] bg-cyan-500/15 rounded-full blur-[40px] animate-hologram-pulse" />
                
                {/* 3D concentric rotating circles */}
                <div className="absolute w-[440px] h-[440px] border border-dashed border-cyan-500/30 rounded-full animate-spin-clockwise" />
                <div className="absolute w-[340px] h-[340px] border border-double border-blue-500/40 rounded-full animate-spin-counter" />
                <div className="absolute w-[240px] h-[240px] border-2 border-cyan-400/50 rounded-full shadow-[0_0_25px_rgba(0,240,255,0.25)] animate-spin-clockwise" />
                
                {/* Radial grid mesh dots */}
                <div className="absolute w-[480px] h-[480px] rounded-full" 
                     style={{ backgroundImage: 'radial-gradient(circle, rgba(0, 240, 255, 0.1) 1.2px, transparent 1.2px)', backgroundSize: '20px 20px' }} />
              </div>
            </div>
          </div>

          {/* Light Projection Cone behind the card */}
          <div className="absolute bottom-[40px] left-1/2 -translate-x-1/2 w-[340px] h-[280px] bg-gradient-to-t from-cyan-500/10 via-blue-500/5 to-transparent blur-md pointer-events-none z-0" 
               style={{ clipPath: 'polygon(20% 0%, 80% 0%, 100% 100%, 0% 100%)' }} />

          {/* Cyber Auth Card */}
          <motion.div 
            initial={{ opacity: 0, y: 30 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.7 }}
            className="hud-corners w-full glass-card p-6 md:p-8 relative overflow-hidden z-10 border-cyan-500/20"
          >
            {/* Cyan glowing top border line */}
            <div className="absolute top-0 left-0 right-0 h-[2.5px] bg-gradient-to-r from-transparent via-cyan-400 to-transparent" />

            {/* Header: Logo and Title */}
            <div className="flex flex-col items-center mb-4 md:mb-6">
              <motion.div
                animate={{ 
                  filter: ['drop-shadow(0 0 4px rgba(59, 130, 246, 0.4))', 'drop-shadow(0 0 14px rgba(0, 240, 255, 0.85))', 'drop-shadow(0 0 4px rgba(59, 130, 246, 0.4))']
                }}
                transition={{ duration: 3.5, repeat: Infinity }}
                className="w-12 h-12 md:w-16 md:h-16 bg-blue-500/15 border border-cyan-500/40 rounded-full flex items-center justify-center mb-3 md:mb-4 text-cyan-400 shadow-[0_0_20px_rgba(0,240,255,0.255)]"
              >
                <FiShield className="w-6 h-6 md:w-8 md:h-8" />
              </motion.div>
              
              <h2 className="text-lg md:text-xl font-black text-white tracking-[0.2em] text-center uppercase leading-none">
                AI Cyber Shield
              </h2>
              <p className="text-[9px] md:text-[10px] text-cyan-400 font-bold tracking-[0.3em] uppercase mt-1">
                AI Stego Protector
              </p>
              <p className="hidden md:block text-[11px] text-slate-400 mt-2 text-center">
                Secure Access to Cyber Intelligence Terminal
              </p>
            </div>

            {/* Tabs (LOGIN / REGISTER toggle) */}
            <div className="flex justify-center border-b border-blue-950/40 mb-4 md:mb-6 gap-6 text-xs font-bold font-mono">
              <Link to="/login" className="pb-2 text-slate-500 hover:text-cyan-400 transition-colors uppercase tracking-widest">
                Login
              </Link>
              <span className="pb-2 text-cyan-400 border-b-2 border-cyan-400 cursor-default uppercase tracking-widest">
                Register
              </span>
            </div>

            {error && (
              <motion.div 
                initial={{ opacity: 0, x: -10 }}
                animate={{ opacity: 1, x: 0 }}
                className="mb-5 p-3 rounded bg-red-500/10 border border-red-500/30 text-red-400 text-xs"
              >
                [ALERT] :: {error}
              </motion.div>
            )}

            <form onSubmit={handleSubmit} className="space-y-3 md:space-y-4">
              {/* Operator Name */}
              <div className="space-y-1 md:space-y-1.5">
                <label className="text-[8px] md:text-[9px] uppercase font-bold tracking-widest text-slate-400">
                  Operator Signature
                </label>
                <div className="relative">
                  <span className="absolute inset-y-0 left-0 pl-3.5 flex items-center text-cyan-400/60">
                    <FiUser size={15} />
                  </span>
                  <input
                    type="text"
                    required
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder="Agent Johnson"
                    className="w-full pl-11 pr-4 py-2.5 bg-[#030713]/90 border border-blue-900/40 rounded-lg focus:border-cyan-400 focus:outline-none focus:ring-1 focus:ring-cyan-400/30 text-white text-xs placeholder-slate-700 transition-all font-mono"
                  />
                </div>
              </div>

              {/* Email Input */}
              <div className="space-y-1.5">
                <label className="text-[9px] uppercase font-bold tracking-widest text-slate-400">
                  Secure Email
                </label>
                <div className="relative">
                  <span className="absolute inset-y-0 left-0 pl-3.5 flex items-center text-cyan-400/60">
                    <FiMail size={15} />
                  </span>
                  <input
                    type="email"
                    required
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="operator@shield.lan"
                    className="w-full pl-11 pr-4 py-2.5 bg-[#030713]/90 border border-blue-900/40 rounded-lg focus:border-cyan-400 focus:outline-none focus:ring-1 focus:ring-cyan-400/30 text-white text-xs placeholder-slate-700 transition-all font-mono"
                  />
                </div>
              </div>

              {/* Password Input */}
              <div className="space-y-1.5">
                <label className="text-[9px] uppercase font-bold tracking-widest text-slate-400">
                  Secure Passphrase
                </label>
                <div className="relative">
                  <span className="absolute inset-y-0 left-0 pl-3.5 flex items-center text-cyan-400/60">
                    <FiLock size={15} />
                  </span>
                  <input
                    type={showPassword ? 'text' : 'password'}
                    required
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••••••"
                    className="w-full pl-11 pr-10 py-2.5 bg-[#030713]/90 border border-blue-900/40 rounded-lg focus:border-cyan-400 focus:outline-none focus:ring-1 focus:ring-cyan-400/30 text-white text-xs placeholder-slate-700 transition-all font-mono"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    className="absolute inset-y-0 right-0 pr-3.5 flex items-center text-slate-500 hover:text-cyan-400 transition-colors"
                  >
                    {showPassword ? <FiEyeOff size={15} /> : <FiEye size={15} />}
                  </button>
                </div>
              </div>

              {/* Confirm Password Input */}
              <div className="space-y-1.5">
                <label className="text-[9px] uppercase font-bold tracking-widest text-slate-400">
                  Verify Passphrase
                </label>
                <div className="relative">
                  <span className="absolute inset-y-0 left-0 pl-3.5 flex items-center text-cyan-400/60">
                    <FiLock size={15} />
                  </span>
                  <input
                    type={showPassword ? 'text' : 'password'}
                    required
                    value={confirmPassword}
                    onChange={(e) => setConfirmPassword(e.target.value)}
                    placeholder="••••••••••••"
                    className="w-full pl-11 pr-10 py-2.5 bg-[#030713]/90 border border-blue-900/40 rounded-lg focus:border-cyan-400 focus:outline-none focus:ring-1 focus:ring-cyan-400/30 text-white text-xs placeholder-slate-700 transition-all font-mono"
                  />
                </div>
              </div>

              {/* Action Button */}
              <button
                type="submit"
                disabled={isLoading}
                className="w-full relative py-3 bg-gradient-to-r from-blue-600 to-cyan-500 text-white font-bold tracking-[0.2em] rounded-lg hover:from-blue-500 hover:to-cyan-400 active:scale-[0.98] transition-all cursor-pointer shadow-lg shadow-blue-500/10 disabled:opacity-50 disabled:pointer-events-none uppercase text-xs mt-4"
              >
                {isLoading ? (
                  <span className="flex items-center justify-center gap-2">
                    <svg className="animate-spin h-3.5 w-3.5 text-white" viewBox="0 0 24 24">
                      <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4" fill="none" />
                      <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z" />
                    </svg>
                    Deploying Security Agent...
                  </span>
                ) : (
                  'Create Security Profile'
                )}
              </button>
            </form>

            {/* Encrypted connection tagline */}
            <div className="relative flex items-center justify-center my-4 md:my-6">
              <div className="absolute inset-0 flex items-center">
                <div className="w-full border-t border-blue-950/40"></div>
              </div>
              <span className="relative px-3 text-[8px] md:text-[9px] uppercase tracking-[0.2em] bg-[#080d19] text-slate-500 font-mono">
                Encrypted Connection
              </span>
            </div>

            {/* Bottom Status Toggles */}
            <div className="flex items-center justify-center gap-2 md:gap-4 text-[8px] md:text-[9px] text-cyan-400/70 font-mono border-t border-blue-950/20 pt-3 md:pt-4">
              <span className="flex items-center gap-1">
                <FiCheckCircle size={10} className="text-emerald-400" />
                System Protected
              </span>
              <span className="flex items-center gap-1">
                <FiCheckCircle size={10} className="text-emerald-400" />
                AI Engine Active
              </span>
              <span className="flex items-center gap-1">
                <FiCheckCircle size={10} className="text-emerald-400" />
                Threats Monitored
              </span>
            </div>

          </motion.div>
        </div>

        {/* Right Side Floating HUD Badges */}
        <div className="hidden xl:flex flex-col gap-6 w-80 shrink-0 items-end pr-8">
          {rightHUDLabels.map((lbl, idx) => (
            <HUDLabel key={idx} icon={lbl.icon} title={lbl.title} subtitle={lbl.subtitle} color={lbl.color} delay={lbl.delay} />
          ))}
        </div>

      </div>

      {/* Bottom Horizontal HUD Status Bar (Stretching across screen) */}
      <footer className="relative z-10 w-full max-w-7xl mx-auto border border-cyan-500/10 rounded-xl bg-cyan-950/5 backdrop-blur-md px-6 py-4 mt-auto">
        <div className="flex flex-col md:flex-row justify-between items-center gap-4 md:gap-2 text-[10px] tracking-wider uppercase font-mono text-cyan-400/80">
          
          <div className="flex items-center gap-2">
            <FiActivity className="text-cyan-400" />
            <span>Real-Time Monitoring</span>
          </div>

          <div className="hidden md:block w-px h-4 bg-blue-900/30"></div>

          <div className="flex items-center gap-2">
            <FiLock className="text-cyan-400" />
            <span>Encrypted Data Flow</span>
          </div>

          <div className="hidden md:block w-px h-4 bg-blue-900/30"></div>

          <div className="flex items-center gap-2">
            <FiCpu className="text-cyan-400 animate-pulse" />
            <span>AI Powered Detection</span>
          </div>

          <div className="hidden md:block w-px h-4 bg-blue-900/30"></div>

          <div className="flex items-center gap-2">
            <FiAlertTriangle className="text-cyan-400" />
            <span>Threat Intelligence</span>
          </div>

          <div className="hidden md:block w-px h-4 bg-blue-900/30"></div>

          <div className="flex items-center gap-2">
            <FiShield className="text-cyan-400" />
            <span>Secure Infrastructure</span>
          </div>

        </div>
      </footer>
    </div>
  );
}
