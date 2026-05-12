import puppeteer from 'puppeteer';
import { resolve, dirname } from 'path';
import { fileURLToPath } from 'url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const htmlFile = resolve(__dirname, 'og-image-generator.html');
const outputFile = resolve(__dirname, 'images', 'og-image.jpg');

console.log('🚀 Lancement du navigateur...');
const browser = await puppeteer.launch({ headless: true });
const page = await browser.newPage();

await page.setViewport({ width: 1200, height: 630, deviceScaleFactor: 2 });
await page.goto(`file:///${htmlFile.replace(/\\/g, '/')}`, { waitUntil: 'networkidle0' });

// Attendre que la police Google Fonts soit chargée
await new Promise(r => setTimeout(r, 1500));

await page.screenshot({
  path: outputFile,
  type: 'jpeg',
  quality: 95,
  clip: { x: 0, y: 0, width: 1200, height: 630 },
});

await browser.close();
console.log(`✅ og-image.jpg généré → ${outputFile}`);
