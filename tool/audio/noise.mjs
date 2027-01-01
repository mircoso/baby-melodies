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

// Short ringing tones started at random: water drops, bubbles, taps on a roof.
// `make` returns { hz, tau (decay in seconds), gain, rise (pitch change per second) }.
function drops(random, perSecond, make) {
  const active = [];
  return () => {
    if (random() < perSecond / RATE) active.push({ phase: 0, ...make() });
    let sum = 0;
    for (let i = active.length - 1; i >= 0; i--) {
      const d = active[i];
      sum += Math.sin(d.phase) * d.gain;
      d.phase += (TAU * d.hz) / RATE;
      d.hz *= 1 + (d.rise ?? 0) / RATE;
      d.gain *= 1 - 1 / (d.tau * RATE);
      if (d.gain < 0.001) active.splice(i, 1);
    }
    return sum;
  };
}

// Each noise returns a function that gives the sample at second t.
const NOISES = [
  { file: 'Pioggia.mp3', seed: 4, rms: 0.09, make(white, random) {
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
  { file: 'Onde_del_Mare.mp3', seed: 5, rms: 0.11, make(white) {
    const deep = lowpass(220), wash = pinkFilter(), foam = highpass(900), cut = highpass(40);
    return (t) => {
      // Two swells of different length, so the waves never sound like a loop.
      const swell = (period, shift) => (0.5 + 0.5 * Math.sin((TAU * t) / period + shift)) ** 2.5;
      const wave = 0.7 * swell(9.1, 0) + 0.5 * swell(13.7, 2);
      const noise = wash(white());
      return cut(deep(noise) * (0.9 + 1.2 * wave) + noise * 0.45 * wave + foam(noise) * 0.35 * wave ** 2);
    };
  } },
  { file: 'Vento.mp3', seed: 7, rms: 0.1, make(white) {
    const pink = pinkFilter(), cut = highpass(60);
    let a = 0, b = 0;
    return (t) => {
      // Slow, shallow gusts: babies settle better with a sound that hardly changes.
      const gust = 0.5 + 0.1 * Math.sin((TAU * t) / 11.9) + 0.07 * Math.sin((TAU * t) / 7.3 + 1) + 0.05 * Math.sin((TAU * t) / 19.1 + 2);
      const k = (TAU * (180 + 620 * gust)) / RATE;
      a += k * (pink(white()) - a);
      b += k * (a - b);
      return cut(b) * (0.35 + 0.65 * gust);
    };
  } },
  { file: 'Ruscello.mp3', seed: 8, rms: 0.09, make(white, random) {
    const pink = pinkFilter(), low = lowpass(1100), cut = highpass(180), soft = lowpass(2600);
    const bubbles = drops(random, 85, () => ({ hz: 350 + 1100 * random() ** 1.6, tau: 0.012 + 0.03 * random(), gain: 0.15 + 0.85 * random() ** 3, rise: 4 + 8 * random() }));
    return () => cut(low(pink(white()))) * 0.45 + soft(bubbles()) * 0.5;
  } },
  { file: 'Pioggia_sul_Tetto.mp3', seed: 9, rms: 0.1, make(white, random) {
    const pink = pinkFilter(), muffled = lowpass(650), again = lowpass(1400), cut = highpass(70);
    const taps = drops(random, 38, () => ({ hz: 140 + 330 * random(), tau: 0.006 + 0.012 * random(), gain: 0.15 + 0.85 * random() ** 3 }));
    return () => cut(again(muffled(pink(white())))) * 0.9 + taps() * 0.5;
  } },
  { file: 'Foglie.mp3', seed: 10, rms: 0.06, make(white, random) {
    const body = highpass(700), soft = lowpass(3200), smooth = lowpass(25);
    let level = 0;
    return (t) => {
      // Many tiny rustles melt into one another over a slow breeze.
      if (random() < 14 / RATE) level += 0.3 + 0.7 * random();
      level *= 1 - 1 / (0.09 * RATE);
      const breeze = 1 + 0.15 * Math.sin((TAU * t) / 10.3) + 0.1 * Math.sin((TAU * t) / 16.9 + 1);
      return soft(body(white())) * (0.35 + 0.5 * smooth(level)) * breeze;
    };
  } },
  { file: 'Cascata.mp3', seed: 11, rms: 0.1, make(white) {
    const pink = pinkFilter(), soft = lowpass(2400), deep = lowpass(160), cut = highpass(45);
    return () => {
      const noise = pink(white());
      return cut(soft(noise) + deep(noise) * 1.6);
    };
  } },
  { file: 'Grilli.mp3', seed: 12, rms: 0.05, make(white) {
    const pink = pinkFilter(), night = lowpass(350), cut = highpass(60);
    // Each cricket: pitch, seconds between chirps, shift, loudness.
    const crickets = [[3350, 0.93, 0, 0.3], [3620, 1.17, 0.4, 0.2], [3900, 1.41, 0.9, 0.12]];
    return (t) => {
      let sum = cut(night(pink(white()))) * 0.5;
      for (const [hz, every, shift, gain] of crickets) {
        const s = (t + shift) % every;
        const pulse = s < 0.16 ? Math.sin((Math.PI * (s % 0.04)) / 0.04) ** 2 : 0;
        if (pulse) sum += Math.sin(TAU * hz * t) * pulse * gain;
      }
      return sum;
    };
  } },
  { file: 'Nel_Grembo.mp3', seed: 6, rms: 0.14, make(white) {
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
NOISES.forEach(({ file, seed, rms, make }) => {
  if (only.length && !only.includes(file)) return;
  const random = randomSource(seed);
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
