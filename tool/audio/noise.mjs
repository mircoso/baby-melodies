// Renders the sleep noises from scratch, without any recording.
// Usage: node noise.mjs <folder> [file name ...]
import { mkdirSync, writeFileSync } from 'node:fs';
import { Mp3Encoder } from '@breezystack/lamejs';

const RATE = 32000;
const SECONDS = 180;
const FADE = 4;
const TAU = 2 * Math.PI;

// Seeded, so that every build gives the same files.
function randomSource(seed) {
  let a = seed;
  return () => {
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// First-order filters, one sample at a time.
function lowpass(hz) {
  const k = 1 - Math.exp((-TAU * hz) / RATE);
  let y = 0;
  return (x) => (y += k * (x - y));
}
function highpass(hz) {
  const low = lowpass(hz);
  return (x) => x - low(x);
}
// Paul Kellet's approximation of -3 dB per octave.
function pinkFilter() {
  let a = 0, b = 0, c = 0;
  return (x) => {
    a = 0.99765 * a + x * 0.099046;
    b = 0.963 * b + x * 0.2965164;
    c = 0.57 * c + x * 1.0526913;
    return a + b + c + x * 0.1848;
  };
}

// Each noise returns a function that gives the sample at second t.
const NOISES = [
  { file: 'Rumore_Bianco.mp3', rms: 0.07, make(white) {
    const soft = lowpass(9000);
    return () => soft(white());
  } },
  { file: 'Rumore_Rosa.mp3', rms: 0.1, make(white) {
    const pink = pinkFilter(), cut = highpass(40);
    return () => cut(pink(white()));
  } },
  { file: 'Rumore_Marrone.mp3', rms: 0.14, make(white) {
    const brown = lowpass(60), soft = lowpass(900), cut = highpass(35);
    return () => cut(soft(brown(white())));
  } },
  { file: 'Pioggia.mp3', rms: 0.09, make(white, random) {
    const pink = pinkFilter(), body = highpass(500), soft = lowpass(6000), drop = lowpass(4500);
    let level = 0, fall = 0;
    return (t) => {
      if (random() < 45 / RATE) {
        level = 2 + 5 * random() ** 3;
        fall = Math.exp(-1 / ((0.002 + 0.006 * random()) * RATE));
      }
      level *= fall;
      const shower = 1 + 0.15 * Math.sin((TAU * t) / 23) + 0.1 * Math.sin((TAU * t) / 9.7);
      return soft(body(pink(white()))) * shower + drop(white() * level) * 0.5;
    };
  } },
  { file: 'Onde_del_Mare.mp3', rms: 0.11, make(white) {
    const deep = lowpass(220), wash = pinkFilter(), foam = highpass(900), cut = highpass(40);
    return (t) => {
      // Two swells of different length, so the waves never sound like a loop.
      const swell = (period, shift) => (0.5 + 0.5 * Math.sin((TAU * t) / period + shift)) ** 2.5;
      const wave = 0.7 * swell(9.1, 0) + 0.5 * swell(13.7, 2);
      const noise = wash(white());
      return cut(deep(noise) * (0.9 + 1.2 * wave) + noise * 0.45 * wave + foam(noise) * 0.35 * wave ** 2);
    };
  } },
  { file: 'Nel_Grembo.mp3', rms: 0.14, make(white) {
    // Muffled blood flow with a calm heartbeat at 66 beats per minute.
    const a = lowpass(320), b = lowpass(320), pink = pinkFilter(), cut = highpass(35);
    const beat = (s, at, hz, gain) => (s < at ? 0 : gain * Math.sin(TAU * hz * (s - at)) * Math.exp(-(s - at) / 0.055) * Math.min(1, (s - at) / 0.012));
    return (t) => {
      const s = t % (60 / 66);
      const flow = 0.75 + 0.45 * Math.exp(-(((s - 0.22) / 0.16) ** 2));
      return cut(a(b(pink(white())))) * flow + beat(s, 0.02, 62, 0.9) + beat(s, 0.3, 74, 0.55);
    };
  } },
];

const [target = '.', ...only] = process.argv.slice(2);
mkdirSync(target, { recursive: true });
NOISES.forEach(({ file, rms, make }, index) => {
  if (only.length && !only.includes(file)) return;
  const random = randomSource(index + 1);
  const next = make(() => random() + random() + random() - 1.5, random);
  const samples = new Float32Array(RATE * SECONDS);
  let sum = 0;
  for (let i = 0; i < samples.length; i++) {
    samples[i] = next(i / RATE);
    sum += samples[i] ** 2;
  }

  const gain = rms / Math.sqrt(sum / samples.length);
  let peak = 0;
  const pcm = new Int16Array(samples.length);
  for (let i = 0; i < samples.length; i++) {
    const edge = Math.min(1, i / RATE / FADE, (samples.length - i) / RATE / FADE);
    const value = samples[i] * gain * Math.sin((edge * Math.PI) / 2);
    peak = Math.max(peak, Math.abs(value));
    pcm[i] = Math.max(-1, Math.min(1, value)) * 32767;
  }

  const encoder = new Mp3Encoder(1, RATE, 64);
  const chunks = [];
  for (let i = 0; i < pcm.length; i += 1152) chunks.push(Buffer.from(encoder.encodeBuffer(pcm.subarray(i, i + 1152))));
  chunks.push(Buffer.from(encoder.flush()));
  const data = Buffer.concat(chunks);
  writeFileSync(`${target}/${file}`, data);
  console.log(`${file}  ${SECONDS} s  ${(data.length / 1e6).toFixed(2)} MB  peak ${peak.toFixed(2)}`);
});
