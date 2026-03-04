import { createSVGElement, clearChildren } from "../lib/svg_utils";

const AudioReactive = {
  mounted() {
    this.svg = this.el.querySelector("svg");
    this.audioCtx = null;
    this.analyser = null;
    this.source = null;
    this.oscillator = null;
    this.raf = null;
    this.mode = "bars";
    this.vizGroup = createSVGElement("g");
    this.svg.appendChild(this.vizGroup);

    this.handleEvent("start-audio", () => this.startAudio());
    this.handleEvent("stop-audio", () => this.stopAudio());
    this.handleEvent("change-mode", ({ mode }) => { this.mode = mode; });
  },

  async startAudio() {
    if (this.audioCtx) return;

    this.audioCtx = new (window.AudioContext || window.webkitAudioContext)();
    this.analyser = this.audioCtx.createAnalyser();
    this.analyser.fftSize = 256;

    // Try microphone first, fall back to oscillator
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      this.source = this.audioCtx.createMediaStreamSource(stream);
      this.source.connect(this.analyser);
    } catch {
      // Generate a rich tone instead
      this.oscillator = this.audioCtx.createOscillator();
      const gain = this.audioCtx.createGain();
      gain.gain.value = 0.3;

      this.oscillator.type = "sawtooth";
      this.oscillator.frequency.value = 110;
      // Add LFO for movement
      const lfo = this.audioCtx.createOscillator();
      lfo.frequency.value = 0.5;
      const lfoGain = this.audioCtx.createGain();
      lfoGain.gain.value = 50;
      lfo.connect(lfoGain);
      lfoGain.connect(this.oscillator.frequency);
      lfo.start();

      this.oscillator.connect(gain);
      gain.connect(this.analyser);
      gain.connect(this.audioCtx.destination);
      this.oscillator.start();
    }

    this.dataArray = new Uint8Array(this.analyser.frequencyBinCount);
    this.animate();
  },

  stopAudio() {
    if (this.raf) cancelAnimationFrame(this.raf);
    if (this.oscillator) this.oscillator.stop();
    if (this.audioCtx) this.audioCtx.close();
    this.audioCtx = null;
    this.analyser = null;
    this.source = null;
    this.oscillator = null;
    clearChildren(this.vizGroup);
  },

  animate() {
    if (!this.analyser) return;
    this.analyser.getByteFrequencyData(this.dataArray);
    clearChildren(this.vizGroup);

    switch (this.mode) {
      case "bars": this.drawBars(); break;
      case "wave": this.drawWave(); break;
      case "circular": this.drawCircular(); break;
      case "terrain": this.drawTerrain(); break;
    }

    this.raf = requestAnimationFrame(() => this.animate());
  },

  drawBars() {
    const len = this.dataArray.length;
    const barWidth = 800 / len;

    for (let i = 0; i < len; i++) {
      const v = this.dataArray[i] / 255;
      const h = v * 400;
      const hue = (i / len) * 120;

      const rect = createSVGElement("rect", {
        x: i * barWidth,
        y: 500 - h,
        width: barWidth - 1,
        height: h,
        fill: `oklch(0.7 0.2 ${hue})`,
        rx: "2",
      });
      this.vizGroup.appendChild(rect);

      // Mirror
      const mirror = createSVGElement("rect", {
        x: i * barWidth,
        y: 500,
        width: barWidth - 1,
        height: h * 0.3,
        fill: `oklch(0.7 0.2 ${hue})`,
        opacity: "0.3",
        rx: "2",
      });
      this.vizGroup.appendChild(mirror);
    }
  },

  drawWave() {
    const len = this.dataArray.length;
    let d = `M 0 300`;

    for (let i = 0; i < len; i++) {
      const x = (i / len) * 800;
      const v = this.dataArray[i] / 255;
      const y = 300 - v * 200;
      d += ` L ${x.toFixed(1)} ${y.toFixed(1)}`;
    }

    const path = createSVGElement("path", {
      d: d,
      fill: "none",
      stroke: "url(#audio-gradient)",
      "stroke-width": "3",
      "stroke-linecap": "round",
    });
    this.vizGroup.appendChild(path);

    // Shadow wave
    let d2 = `M 0 300`;
    for (let i = 0; i < len; i++) {
      const x = (i / len) * 800;
      const v = this.dataArray[i] / 255;
      const y = 300 + v * 200;
      d2 += ` L ${x.toFixed(1)} ${y.toFixed(1)}`;
    }

    const path2 = createSVGElement("path", {
      d: d2, fill: "none",
      stroke: "url(#audio-gradient)",
      "stroke-width": "2", opacity: "0.4",
    });
    this.vizGroup.appendChild(path2);
  },

  drawCircular() {
    const len = this.dataArray.length;
    const cx = 400, cy = 300, baseR = 100;

    let d = "";
    for (let i = 0; i < len; i++) {
      const angle = (i / len) * Math.PI * 2 - Math.PI / 2;
      const v = this.dataArray[i] / 255;
      const r = baseR + v * 150;
      const x = cx + Math.cos(angle) * r;
      const y = cy + Math.sin(angle) * r;
      d += (i === 0 ? "M " : " L ") + `${x.toFixed(1)} ${y.toFixed(1)}`;
    }
    d += " Z";

    const path = createSVGElement("path", {
      d: d, fill: "oklch(0.7 0.2 280 / 0.15)",
      stroke: "url(#audio-gradient)", "stroke-width": "2",
    });
    this.vizGroup.appendChild(path);

    // Inner circle
    let d2 = "";
    for (let i = 0; i < len; i++) {
      const angle = (i / len) * Math.PI * 2 - Math.PI / 2;
      const v = this.dataArray[i] / 255;
      const r = baseR - v * 40;
      const x = cx + Math.cos(angle) * r;
      const y = cy + Math.sin(angle) * r;
      d2 += (i === 0 ? "M " : " L ") + `${x.toFixed(1)} ${y.toFixed(1)}`;
    }
    d2 += " Z";

    const path2 = createSVGElement("path", {
      d: d2, fill: "oklch(0.6 0.25 300 / 0.2)",
      stroke: "oklch(0.8 0.15 300)", "stroke-width": "1",
    });
    this.vizGroup.appendChild(path2);
  },

  drawTerrain() {
    const len = this.dataArray.length;
    const layers = 5;

    for (let l = 0; l < layers; l++) {
      const offset = l * 60;
      let d = `M 0 ${600 - offset}`;

      for (let i = 0; i < len; i++) {
        const x = (i / len) * 800;
        const v = this.dataArray[i] / 255;
        const y = 400 - offset - v * (100 - l * 15);
        d += ` L ${x.toFixed(1)} ${y.toFixed(1)}`;
      }
      d += ` L 800 ${600 - offset} Z`;

      const hue = 280 + l * 30;
      const path = createSVGElement("path", {
        d: d,
        fill: `oklch(${0.3 + l * 0.08} 0.15 ${hue} / ${0.6 - l * 0.08})`,
        stroke: `oklch(0.6 0.15 ${hue})`,
        "stroke-width": "1",
      });
      this.vizGroup.appendChild(path);
    }
  },

  destroyed() {
    this.stopAudio();
  }
};

export default AudioReactive;
