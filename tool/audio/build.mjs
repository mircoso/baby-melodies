// Renders the bundled lullabies as music-box recordings, from public-domain
// compositions written out below. Usage: npm install && npm run build
import { mkdirSync, writeFileSync } from 'node:fs';
import { Mp3Encoder } from '@breezystack/lamejs';

const RATE = 44100;
const SEMITONE = { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 };

// "F#5" -> MIDI number
function midi(name) {
  const m = /^([A-G])([#b]?)(\d)$/.exec(name);
  if (!m) throw new Error(`Bad note: ${name}`);
  return 12 * (Number(m[3]) + 1) + SEMITONE[m[1]] + (m[2] === '#' ? 1 : m[2] === 'b' ? -1 : 0);
}

// Notes are "name:beats" (default 1 beat), R is a rest, bars are split by "|".
// `pickup` is the length of the upbeat; the last bar is shorter by the same amount.
function parse(title, text, meter, pickup = 0) {
  const bars = text.split('|').map((bar) =>
    bar.trim().split(/\s+/).map((token) => {
      const [name, beats = '1'] = token.split(':');
      return { midi: name === 'R' ? null : midi(name), beats: Number(beats) };
    }));
  bars.forEach((bar, i) => {
    const length = bar.reduce((sum, n) => sum + n.beats, 0);
    const expected = pickup && i === 0 ? pickup : pickup && i === bars.length - 1 ? meter - pickup : meter;
    if (Math.abs(length - expected) > 1e-6) {
      throw new Error(`${title}: bar ${i} lasts ${length} beats instead of ${expected}`);
    }
  });
  return bars;
}

const CHORDS = {
  C: ['C3', 'G3', 'E4'], F: ['F3', 'C4', 'A4'], G: ['G2', 'D3', 'B3'], Am: ['A2', 'E3', 'C4'],
  Em: ['E3', 'B3', 'G4'], Dm: ['D3', 'A3', 'F4'], Bb: ['Bb2', 'F3', 'D4'], C7: ['C3', 'G3', 'Bb3'],
  D: ['D3', 'A3', 'F#4'], E: ['E2', 'E3', 'G#3'], R: [],
};

const twinkleA = 'C5 C5 G5 G5 | A5 A5 G5:2 | F5 F5 E5 E5 | D5 D5 C5:2';
const twinkleB = 'G5 G5 F5 F5 | E5 E5 D5:2';
const moonA = 'C5 C5 C5 D5 | E5:2 D5:2 | C5 E5 D5 D5 | C5:4';
const joyA = 'E5 E5 F5 G5 | G5 F5 E5 D5 | C5 C5 D5 E5';
const eliseA = 'E5 D#5 | E5 D#5 E5 B4 D5 C5 | A4:3 C4 E4 A4 | B4:3 E4 G#4 B4';

const TUNES = [
  {
    file: 'Brilla_Stellina.mp3', bpm: 76, meter: 4, repeats: 3,
    melody: `${twinkleA} | ${twinkleB} | ${twinkleB} | ${twinkleA}`,
    chords: 'C F/C F/C G/C  C/F C/G C/F C/G  C F/C F/C G/C',
  },
  {
    file: 'Ninna_Nanna_Brahms.mp3', bpm: 72, meter: 3, pickup: 1, repeats: 3,
    melody: `A4:.5 A4:.5 | C5:1.5 A4:.5 A4 | C5:2 A4:.5 C5:.5 | F5 E5 D5 | D5 C5 G4:.5 A4:.5
      | Bb4 G4 G4:.5 A4:.5 | Bb4:2 G4:.5 Bb4:.5 | E5:.5 D5:.5 C5 E5 | F5:2 F4:.5 F4:.5
      | F5:2 D5:.5 Bb4:.5 | C5:2 A4:.5 F4:.5 | Bb4 C5 D5 | C5:2 F4:.5 F4:.5
      | F5:2 D5:.5 Bb4:.5 | C5:2 A4:.5 F4:.5 | Bb4 A4 G4 | F4:2`,
    chords: 'R F F F C7 C7 C7 C7 F Bb F C7 F Bb F C7 F',
  },
  {
    file: 'Fra_Martino.mp3', bpm: 80, meter: 4, repeats: 4,
    melody: `C5 D5 E5 C5 | C5 D5 E5 C5 | E5 F5 G5:2 | E5 F5 G5:2
      | G5:.5 A5:.5 G5:.5 F5:.5 E5 C5 | G5:.5 A5:.5 G5:.5 F5:.5 E5 C5 | C5 G4 C5:2 | C5 G4 C5:2`,
    chords: 'C C C C C C G/C G/C',
  },
  {
    file: 'Al_Chiaro_di_Luna.mp3', bpm: 84, meter: 4, repeats: 3,
    melody: `${moonA} | ${moonA} | D5 D5 D5 D5 | A4:2 A4:2 | D5 C5 B4 A4 | G4:4 | ${moonA}`,
    chords: 'C C/G C/G C  C C/G C/G C  Dm Am D G  C C/G C/G C',
  },
  {
    file: 'Inno_alla_Gioia.mp3', bpm: 76, meter: 4, repeats: 3,
    melody: `${joyA} | E5:1.5 D5:.5 D5:2 | ${joyA} | D5:1.5 C5:.5 C5:2
      | D5 D5 E5 C5 | D5 E5:.5 F5:.5 E5 C5 | D5 E5:.5 F5:.5 E5 D5 | C5 D5 G4:2
      | ${joyA} | D5:1.5 C5:.5 C5:2`,
    chords: 'C G C C/G  C G C G/C  G G/C G/E Am/G  C G C G/C',
  },
  {
    file: 'Canone_Pachelbel.mp3', bpm: 66, meter: 4, repeats: 2,
    melody: `E5:2 D5:2 | C5:2 B4:2 | A4:2 G4:2 | A4:2 B4:2
      | C5:2 B4:2 | A4:2 G4:2 | F4:2 E4:2 | F4:2 D4:2
      | C5 E5 D5 B4 | C5 A4 B4 G4 | A4 C5 G4 E5 | A4 C5 B4 D5
      | E5 C5 D5 G5 | C5 E5 B4 E5 | A4 F5 G4 E5 | F5 A5 G5 B4
      | C5:4`,
    chords: 'C/G Am/Em F/C F/G  C/G Am/Em F/C F/G  C/G Am/Em F/C F/G  C/G Am/Em F/C F/G  C',
  },
  {
    // 3/8 written in sixteenths: one beat is a sixteenth note.
    file: 'Per_Elisa.mp3', bpm: 150, meter: 6, pickup: 2, repeats: 4,
    melody: `${eliseA} | C5:3 E4 E5 D#5 | E5 D#5 E5 B4 D5 C5 | A4:3 C4 E4 A4 | B4:3 E4 C5 B4 | A4:4`,
    chords: 'R R Am E Am R Am E Am',
  },
];

// One struck tine: a fundamental plus the bright, fast-fading partials of a music box.
function strike(out, start, note, gain) {
  const freq = 440 * 2 ** ((note - 69) / 12);
  const decay = Math.min(2.4, 1.5 * (523 / freq) ** 0.5);
  const partials = [[1, 1, decay], [2, 0.22, decay * 0.55], [3.01, 0.1, decay * 0.3], [5.4, 0.045, decay * 0.12]];

  for (const [ratio, level, tau] of partials) {
    if (freq * ratio > 9000) continue;
    const step = (2 * Math.PI * freq * ratio) / RATE;
    const fall = Math.exp(-1 / (tau * RATE));
    const length = Math.min(out.length - start, Math.floor(tau * 6 * RATE));
    let envelope = gain * level;
    for (let i = 0; i < length; i++) {
      out[start + i] += Math.sin(step * i) * envelope * Math.min(1, i / 260);
      envelope *= fall;
    }
  }
}

// A few damped feedback delays: a small, soft room.
function reverb(dry) {
  const wet = new Float32Array(dry.length);
  for (const [delay, feedback] of [[1557, 0.76], [1917, 0.74], [2251, 0.72], [2683, 0.7]]) {
    const line = new Float32Array(delay);
    let low = 0;
    for (let i = 0, p = 0; i < dry.length; i++, p = (p + 1) % delay) {
      const echo = line[p];
      low += 0.35 * (echo - low);
      line[p] = dry[i] + low * feedback;
      wet[i] += echo * 0.25;
    }
  }
  return dry.map((sample, i) => sample * 0.8 + wet[i] * 0.3);
}

function render({ file, bpm, meter, pickup = 0, repeats, melody, chords }) {
  const bars = parse(file, melody, meter, pickup);
  const harmony = chords.trim().split(/\s+/);
  if (harmony.length !== bars.length) {
    throw new Error(`${file}: ${harmony.length} chords for ${bars.length} bars`);
  }
  const beat = 60 / bpm;
  const pass = bars.flat().reduce((sum, n) => sum + n.beats, 0);
  const seconds = pass * repeats * beat + 6;
  const out = new Float32Array(Math.ceil(seconds * RATE));
  const at = (beats) => Math.floor((0.3 + beats * beat) * RATE);

  for (let r = 0, t = 0; r < repeats; r++) {
    bars.forEach((bar, i) => {
      const length = bar.reduce((sum, n) => sum + n.beats, 0);
      const names = harmony[i].split('/');
      names.forEach((name, part) => {
        const span = length / names.length;
        CHORDS[name].forEach((note, n, all) =>
          strike(out, at(t + part * span + (n * span) / all.length), midi(note), n ? 0.16 : 0.24));
      });
      for (const note of bar) {
        if (note.midi !== null) strike(out, at(t), note.midi, 0.42);
        t += note.beats;
      }
    });
  }

  const mixed = reverb(out);
  let peak = 0;
  for (const s of mixed) peak = Math.max(peak, Math.abs(s));
  const fade = 4 * RATE;
  const pcm = new Int16Array(mixed.length);
  for (let i = 0; i < mixed.length; i++) {
    pcm[i] = (mixed[i] / peak) * 0.6 * Math.min(1, (mixed.length - i) / fade) * 32767;
  }

  const encoder = new Mp3Encoder(1, RATE, 96);
  const chunks = [];
  for (let i = 0; i < pcm.length; i += 1152) chunks.push(Buffer.from(encoder.encodeBuffer(pcm.subarray(i, i + 1152))));
  chunks.push(Buffer.from(encoder.flush()));
  return { data: Buffer.concat(chunks), seconds };
}

const target = process.argv[2] ?? '.';
mkdirSync(target, { recursive: true });
for (const tune of TUNES) {
  const { data, seconds } = render(tune);
  writeFileSync(`${target}/${tune.file}`, data);
  console.log(`${tune.file}  ${seconds.toFixed(0)} s  ${(data.length / 1e6).toFixed(2)} MB`);
}
