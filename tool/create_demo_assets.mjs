import { mkdir, writeFile } from "node:fs/promises";
import { deflateSync } from "node:zlib";

const width = 480;
const height = 350;
const scenes = [
  { name: "aster", top: [235, 205, 156], mid: [215, 148, 104], low: [79, 105, 79], object: "lamp" },
  { name: "kiyi", top: [227, 206, 166], mid: [153, 177, 154], low: [54, 111, 108], object: "vase" },
  { name: "sade", top: [202, 198, 175], mid: [127, 139, 123], low: [48, 77, 70], object: "headphones" },
  { name: "toprak", top: [231, 198, 158], mid: [191, 129, 91], low: [112, 78, 58], object: "mug" },
  { name: "gunluk", top: [222, 211, 184], mid: [167, 148, 117], low: [92, 105, 89], object: "notebook" },
  { name: "mola", top: [225, 190, 151], mid: [163, 118, 88], low: [62, 88, 72], object: "chair" },
];

function insidePolygon(x, y, points) {
  let inside = false;
  for (let i = 0, j = points.length - 1; i < points.length; j = i++) {
    const [xi, yi] = points[i];
    const [xj, yj] = points[j];
    const crosses = (yi > y) !== (yj > y) && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi;
    if (crosses) inside = !inside;
  }
  return inside;
}

function objectColor(x, y, type) {
  const cream = [249, 237, 208];
  const dark = [39, 63, 53];
  const orange = [226, 104, 68];
  const polygons = {
    lamp: [
      { color: orange, points: [[166, 145], [314, 145], [278, 205], [202, 205]] },
      { color: cream, points: [[232, 204], [248, 204], [248, 276], [232, 276]] },
      { color: dark, points: [[194, 276], [286, 276], [306, 290], [174, 290]] },
    ],
    vase: [
      { color: cream, points: [[209, 153], [271, 153], [261, 190], [291, 260], [276, 283], [204, 283], [189, 260], [219, 190]] },
      { color: dark, points: [[226, 136], [254, 136], [258, 157], [222, 157]] },
    ],
    headphones: [
      { color: cream, points: [[165, 221], [170, 161], [194, 117], [240, 101], [286, 117], [310, 161], [315, 221], [292, 221], [290, 164], [274, 136], [240, 124], [206, 136], [190, 164], [188, 221]] },
      { color: orange, points: [[161, 191], [192, 191], [192, 270], [161, 270]] },
      { color: orange, points: [[288, 191], [319, 191], [319, 270], [288, 270]] },
    ],
    mug: [
      { color: cream, points: [[171, 158], [287, 158], [278, 269], [264, 286], [194, 286], [180, 269]] },
      { color: dark, points: [[280, 177], [314, 177], [335, 196], [335, 233], [318, 254], [282, 254], [282, 235], [310, 235], [317, 225], [317, 204], [307, 196], [281, 196]] },
    ],
    notebook: [
      { color: cream, points: [[166, 115], [291, 126], [276, 286], [151, 275]] },
      { color: orange, points: [[166, 115], [183, 117], [168, 277], [151, 275]] },
      { color: dark, points: [[203, 166], [267, 172], [265, 179], [202, 173]] },
      { color: dark, points: [[199, 195], [263, 201], [262, 208], [198, 202]] },
    ],
    chair: [
      { color: cream, points: [[184, 112], [280, 112], [280, 212], [184, 212]] },
      { color: orange, points: [[178, 218], [294, 218], [310, 239], [164, 239]] },
      { color: dark, points: [[180, 239], [196, 239], [186, 294], [170, 294]] },
      { color: dark, points: [[278, 239], [294, 239], [310, 294], [294, 294]] },
    ],
  };
  for (const shape of polygons[type]) {
    if (insidePolygon(x, y, shape.points)) return shape.color;
  }
  return null;
}

function crc32(buffer) {
  let crc = 0xffffffff;
  for (const byte of buffer) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit++) crc = (crc >>> 1) ^ (crc & 1 ? 0xedb88320 : 0);
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function chunk(type, data) {
  const name = Buffer.from(type);
  const length = Buffer.alloc(4);
  length.writeUInt32BE(data.length);
  const checksum = Buffer.alloc(4);
  checksum.writeUInt32BE(crc32(Buffer.concat([name, data])));
  return Buffer.concat([length, name, data, checksum]);
}

function createPng(scene) {
  const pixels = Buffer.alloc((width * 4 + 1) * height);
  for (let y = 0; y < height; y++) {
    const t = y / height;
    const topPart = Math.min(1, t / 0.58);
    const lowPart = Math.max(0, (t - 0.58) / 0.42);
    for (let x = 0; x < width; x++) {
      const offset = y * (width * 4 + 1) + 1 + x * 4;
      const upper = scene.top.map((value, i) => value + (scene.mid[i] - value) * topPart);
      const lower = scene.mid.map((value, i) => value + (scene.low[i] - value) * lowPart);
      let color = t < 0.58 ? upper : lower;
      const sun = (x - 365) ** 2 + (y - 76) ** 2 < 43 ** 2;
      if (sun) color = [229, 109, 72];
      const object = objectColor(x, y, scene.object);
      if (object) color = object;
      pixels[offset] = color[0];
      pixels[offset + 1] = color[1];
      pixels[offset + 2] = color[2];
      pixels[offset + 3] = 255;
    }
  }
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width, 0);
  header.writeUInt32BE(height, 4);
  header[8] = 8;
  header[9] = 6;
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk("IHDR", header),
    chunk("IDAT", deflateSync(pixels)),
    chunk("IEND", Buffer.alloc(0)),
  ]);
}

await mkdir(new URL("../assets/images/", import.meta.url), { recursive: true });
for (const scene of scenes) {
  await writeFile(new URL(`../assets/images/${scene.name}.png`, import.meta.url), createPng(scene));
}
