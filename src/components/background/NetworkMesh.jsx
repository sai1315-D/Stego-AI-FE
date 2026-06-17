import { useEffect, useRef } from "react";

export default function NetworkMesh() {
  const canvasRef = useRef(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    let animationFrameId;

    let width = (canvas.width = window.innerWidth);
    let height = (canvas.height = window.innerHeight);

    // Node count and properties
    const nodeCount = 75;
    const nodes = [];
    const maxDistance = 140; // Max distance for lines
    const activePackets = [];

    // Mouse coordinates tracker
    const mouse = { x: null, y: null, targetX: null, targetY: null, radius: 180 };

    // Ripple array for clicks
    const ripples = [];

    // Initialize nodes
    for (let i = 0; i < nodeCount; i++) {
      nodes.push({
        x: Math.random() * width,
        y: Math.random() * height,
        vx: (Math.random() - 0.5) * 0.4,
        vy: (Math.random() - 0.5) * 0.4,
        radius: Math.random() * 2.5 + 1.5,
        color: Math.random() > 0.4 ? "#00f0ff" : "#3b82f6",
        baseRadius: Math.random() * 2 + 1,
        pulsePhase: Math.random() * Math.PI,
        pulseSpeed: 0.02 + Math.random() * 0.03,
      });
    }

    // Set resize listener
    const handleResize = () => {
      if (!canvas) return;
      width = canvas.width = window.innerWidth;
      height = canvas.height = window.innerHeight;
    };
    window.addEventListener("resize", handleResize);

    // Track mouse coordinates on window so it works through any absolute element
    const handleMouseMove = (e) => {
      mouse.targetX = e.clientX;
      mouse.targetY = e.clientY;
    };

    const handleMouseLeave = () => {
      mouse.targetX = null;
      mouse.targetY = null;
    };

    const handleMouseClick = (e) => {
      ripples.push({
        x: e.clientX,
        y: e.clientY,
        radius: 0,
        maxRadius: 280,
        speed: 4,
        alpha: 0.6,
      });
    };

    window.addEventListener("mousemove", handleMouseMove);
    window.addEventListener("mouseleave", handleMouseLeave);
    window.addEventListener("click", handleMouseClick);

    // Check if node is connected to another node
    const getNeighbors = (nodeIndex) => {
      const neighbors = [];
      const node = nodes[nodeIndex];
      for (let i = 0; i < nodes.length; i++) {
        if (i === nodeIndex) continue;
        const target = nodes[i];
        const dx = node.x - target.x;
        const dy = node.y - target.y;
        const dist = Math.sqrt(dx * dx + dy * dy);
        if (dist < maxDistance) {
          neighbors.push({ index: i, dist });
        }
      }
      return neighbors;
    };

    // Animation Loop
    function animate() {
      // Dark cyber background blend
      ctx.fillStyle = "rgba(5, 10, 24, 0.15)";
      ctx.fillRect(0, 0, width, height);

      // Smooth mouse interpolation
      if (mouse.targetX !== null && mouse.targetY !== null) {
        if (mouse.x === null) {
          mouse.x = mouse.targetX;
          mouse.y = mouse.targetY;
        } else {
          mouse.x += (mouse.targetX - mouse.x) * 0.15;
          mouse.y += (mouse.targetY - mouse.y) * 0.15;
        }
      } else {
        mouse.x = null;
        mouse.y = null;
      }

      // 1. Process and draw ripples
      for (let r = ripples.length - 1; r >= 0; r--) {
        const ripple = ripples[r];
        ripple.radius += ripple.speed;
        ripple.alpha = 1 - ripple.radius / ripple.maxRadius;

        if (ripple.alpha <= 0) {
          ripples.splice(r, 1);
          continue;
        }

        ctx.beginPath();
        ctx.arc(ripple.x, ripple.y, ripple.radius, 0, Math.PI * 2);
        ctx.strokeStyle = `rgba(0, 240, 255, ${ripple.alpha * 0.25})`;
        ctx.lineWidth = 2;
        ctx.stroke();
      }

      // 2. Physics & Draw Nodes
      nodes.forEach((node, idx) => {
        // Smooth random motion
        node.x += node.vx;
        node.y += node.vy;

        // Pulse size
        node.pulsePhase += node.pulseSpeed;
        node.radius = node.baseRadius + Math.sin(node.pulsePhase) * 0.8;

        // Bounce on borders
        if (node.x < 0 || node.x > width) node.vx *= -1;
        if (node.y < 0 || node.y > height) node.vy *= -1;

        // Interactive mouse gravity attraction
        if (mouse.x !== null && mouse.y !== null) {
          const dx = node.x - mouse.x;
          const dy = node.y - mouse.y;
          const dist = Math.sqrt(dx * dx + dy * dy);

          if (dist < mouse.radius) {
            const force = (mouse.radius - dist) / mouse.radius;
            // Pull nodes slightly closer to mouse
            node.x -= dx * force * 0.02;
            node.y -= dy * force * 0.02;
          }
        }

        // Ripple interaction
        ripples.forEach((ripple) => {
          const dx = node.x - ripple.x;
          const dy = node.y - ripple.y;
          const dist = Math.sqrt(dx * dx + dy * dy);
          const diff = Math.abs(dist - ripple.radius);

          if (diff < 15) {
            const pushForce = (15 - diff) / 15 * ripple.alpha;
            // Push node away along angle
            const angle = Math.atan2(dy, dx);
            node.x += Math.cos(angle) * pushForce * 3;
            node.y += Math.sin(angle) * pushForce * 3;
            // Node glows brighter
            node.radius += pushForce * 2;
          }
        });

        // Draw node center glowing point
        ctx.beginPath();
        ctx.arc(node.x, node.y, node.radius, 0, Math.PI * 2);
        ctx.fillStyle = node.color;

        // Draw soft cyan glow for larger nodes
        if (node.radius > 2.2) {
          ctx.save();
          ctx.shadowBlur = 8;
          ctx.shadowColor = node.color;
          ctx.fill();
          ctx.restore();
        } else {
          ctx.fill();
        }
      });

      // 3. Connect nodes (Lines)
      for (let i = 0; i < nodes.length; i++) {
        for (let j = i + 1; j < nodes.length; j++) {
          const dx = nodes[i].x - nodes[j].x;
          const dy = nodes[i].y - nodes[j].y;
          const dist = Math.sqrt(dx * dx + dy * dy);

          if (dist < maxDistance) {
            const alpha = (1 - dist / maxDistance) * 0.16;
            ctx.beginPath();
            ctx.moveTo(nodes[i].x, nodes[i].y);
            ctx.lineTo(nodes[j].x, nodes[j].y);

            // Gradient line
            const grad = ctx.createLinearGradient(nodes[i].x, nodes[i].y, nodes[j].x, nodes[j].y);
            grad.addColorStop(0, `rgba(0, 240, 255, ${alpha})`);
            grad.addColorStop(1, `rgba(59, 130, 246, ${alpha})`);

            ctx.strokeStyle = grad;
            ctx.lineWidth = 0.8;
            ctx.stroke();

            // Spawn data packets along this line with small chance if active connections are low
            if (activePackets.length < 25 && Math.random() < 0.0004) {
              activePackets.push({
                from: i,
                to: j,
                progress: 0,
                speed: 0.008 + Math.random() * 0.012,
                color: Math.random() > 0.4 ? "#00f0ff" : "#ffffff",
                size: Math.random() * 2 + 1,
              });
            }
          }
        }

        // Draw lines from mouse to nearest nodes
        if (mouse.x !== null && mouse.y !== null) {
          const dx = nodes[i].x - mouse.x;
          const dy = nodes[i].y - mouse.y;
          const dist = Math.sqrt(dx * dx + dy * dy);

          if (dist < 130) {
            const alpha = (1 - dist / 130) * 0.22;
            ctx.beginPath();
            ctx.moveTo(nodes[i].x, nodes[i].y);
            ctx.lineTo(mouse.x, mouse.y);
            ctx.strokeStyle = `rgba(0, 240, 255, ${alpha})`;
            ctx.lineWidth = 0.6;
            ctx.stroke();
          }
        }
      }

      // 4. Update & Draw Data Packets
      for (let p = activePackets.length - 1; p >= 0; p--) {
        const packet = activePackets[p];
        packet.progress += packet.speed;

        // Remove if destination reached
        if (packet.progress >= 1) {
          // Sometimes chain packet to a new neighbor
          const neighbors = getNeighbors(packet.to);
          if (neighbors.length > 0 && Math.random() < 0.6) {
            const next = neighbors[Math.floor(Math.random() * neighbors.length)];
            packet.from = packet.to;
            packet.to = next.index;
            packet.progress = 0;
            packet.speed = 0.008 + Math.random() * 0.012;
          } else {
            activePackets.splice(p, 1);
            continue;
          }
        }

        const fromNode = nodes[packet.from];
        const toNode = nodes[packet.to];

        if (fromNode && toNode) {
          // Calculate current coordinate along line
          const currX = fromNode.x + (toNode.x - fromNode.x) * packet.progress;
          const currY = fromNode.y + (toNode.y - fromNode.y) * packet.progress;

          // Draw floating packet
          ctx.beginPath();
          ctx.arc(currX, currY, packet.size, 0, Math.PI * 2);
          ctx.fillStyle = packet.color;
          ctx.save();
          ctx.shadowBlur = 6;
          ctx.shadowColor = packet.color;
          ctx.fill();
          ctx.restore();
        }
      }

      animationFrameId = requestAnimationFrame(animate);
    }

    animate();

    return () => {
      cancelAnimationFrame(animationFrameId);
      window.removeEventListener("resize", handleResize);
      window.removeEventListener("mousemove", handleMouseMove);
      window.removeEventListener("mouseleave", handleMouseLeave);
      window.removeEventListener("click", handleMouseClick);
    };
  }, []);

  return (
    <canvas
      ref={canvasRef}
      className="absolute inset-0 w-full h-full pointer-events-none block z-0 opacity-70"
      style={{ mixBlendMode: "screen" }}
    />
  );
}
