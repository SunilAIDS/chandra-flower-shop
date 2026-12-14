const bcrypt = require('bcryptjs');
const fs = require('fs');
const { pool } = require('../db');

// ---------------------------------------------------------------------------
// Image sources
// ---------------------------------------------------------------------------
// Pexels photo map: flower keyword -> array of { id, alt }
let flowerImages = {};
try {
  flowerImages = JSON.parse(fs.readFileSync('C:/Temp/flower_images.json', 'utf8').replace(/^\uFEFF/, ''));
} catch (e) {
  console.warn('Could not load C:/Temp/flower_images.json, using Unsplash only:', e.message);
}

// Verified working free Unsplash flower images (all return HTTP 200 image/jpeg)
// Kept as an additional fallback pool mixed into the catalog.
const flowerImagesFallback = [
  'https://images.unsplash.com/photo-1490750967868-88aa4486c946?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1526047932273-341f2a7631f9?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1487070183336-b863922373d4?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1519378058457-4c29a0a2efac?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1468327768560-75b778cbb551?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1457089328109-e5d9bd499191?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1508610048659-a06b669e3321?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1494972308805-463bc619d34e?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1525310072745-f49212b5ac6d?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1462275646964-a0e3386b89fa?w=600&q=80&fit=crop',
  'https://images.unsplash.com/photo-1502082553048-f009c37129b9?w=600&q=80&fit=crop',
];

const pexelsUrl = (id) =>
  `https://images.pexels.com/photos/${id}/pexels-photo-${id}.jpeg?auto=compress&cs=tinysrgb&w=800`;

// Category -> key in flower_images.json (null => resolve by flower name)
const categoryImageKey = {
  Jasmine: 'jasmine',
  Rose: 'bouquet', // no 'rose' key in the image set -> fall back to 'bouquet'
  Marigold: 'marigold',
  Chrysanthemum: 'chrysanthemum',
  Tuberose: 'tuberose',
  Kanakambaram: 'marigold', // crossandra reads best among the orange blooms
  Traditional: null,
  Bouquet: null,
  Seasonal: null,
  Pooja: 'garland',
};

// Flower-name keywords -> key in flower_images.json (first match wins)
const nameImageKey = [
  [/water\s*lily|lotus/i, 'waterlily'],
  [/hibiscus/i, 'hibiscus'],
  [/orchid/i, 'orchid'],
  [/sunflower/i, 'sunflower'],
  [/gerbera/i, 'gerbera'],
  [/carnation/i, 'carnation'],
  [/gladiolus/i, 'gladiolus'],
  [/lily/i, 'lily'],
  [/malli|jasmine|mullai/i, 'jasmine'],
  [/marigold|samanthi|sevanthi/i, 'marigold'],
  [/tuberose/i, 'tuberose'],
  [/chrysanthemum/i, 'chrysanthemum'],
];

function imageKeyFor(category, name) {
  const byCategory = categoryImageKey[category];
  if (byCategory && flowerImages[byCategory]) return byCategory;
  for (const [pattern, key] of nameImageKey) {
    if (pattern.test(name) && flowerImages[key]) return key;
  }
  return 'bouquet';
}

// Cycle images per category so products in the same category get varied images,
// and mix in the Unsplash fallback pool for ~1 in every 5 products.
const categoryImageCounter = {};
function pickImage(category, name) {
  const n = (categoryImageCounter[category] = (categoryImageCounter[category] || 0) + 1) - 1;
  if (n % 5 === 4) return flowerImagesFallback[n % flowerImagesFallback.length];

  const key = imageKeyFor(category, name);
  const pool = flowerImages[key] && flowerImages[key].length ? flowerImages[key] : flowerImages.bouquet;
  if (!pool || !pool.length) return flowerImagesFallback[n % flowerImagesFallback.length];
  return pexelsUrl(pool[n % pool.length].id);
}

// ---------------------------------------------------------------------------
// Catalog data
// ---------------------------------------------------------------------------
const catalog = {
  Jasmine: [
    'Madurai Malli', 'Salem Malli', 'Gundu Malli', 'Ramanathapuram Malli', 'Mysore Malli',
    'Kodi Malli', 'Jathimalli', 'Mullai', 'Kasthuri Malli', 'Oosi Malli',
    'Sooji Malli', 'Single Petal Jasmine', 'Double Petal Jasmine', 'Pichi', 'Kakada',
  ],
  Rose: [
    'Red Rose', 'Pink Rose', 'White Rose', 'Yellow Rose', 'Orange Rose',
    'Peach Rose', 'Lavender Rose', 'Black Baccara Rose', 'Dutch Rose', 'Taj Mahal Rose',
    'Button Rose', 'Country Rose', 'Spray Rose', 'Garden Rose', 'Multi-colour Rose',
  ],
  Marigold: [
    'Yellow Marigold', 'Orange Marigold', 'African Marigold', 'French Marigold',
    'Pusa Narangi', 'Pusa Basanti', 'Giant African Marigold',
  ],
  Chrysanthemum: [
    'White Samanthi', 'Yellow Samanthi', 'Orange Samanthi', 'Pink Samanthi', 'Purple Samanthi',
    'Red Samanthi', 'Button Samanthi', 'Spider Chrysanthemum', 'Football Chrysanthemum',
    'Chandini', 'Local Samanthi',
  ],
  Tuberose: [
    'Single Tuberose', 'Double Tuberose', 'Prajwal', 'Shringar',
    'Vaibhav', 'Hyderabad Double', 'Calcutta Single',
  ],
  Kanakambaram: [
    'Orange Kanakambaram', 'Yellow Kanakambaram', 'Red Kanakambaram',
    'Light Orange Kanakambaram', 'Double Kanakambaram',
  ],
  Traditional: [
    'Lotus', 'White Lotus', 'Pink Lotus', 'Water Lily', 'White Arali', 'Red Arali',
    'Yellow Arali', 'Nandiyavattam', 'Vadamalli', 'Sangu Pushpam', 'Thumbai',
    'Pavazhamalli', 'Magizham Poo', 'Manoranjitham', 'Marikozhundhu', 'Thazhampoo',
    'Roja Malli', 'December Poo', 'Aavarampoo', 'Panneer Poo',
  ],
  Bouquet: [
    'Gerbera', 'Lily', 'Asiatic Lily', 'Oriental Lily', 'Anthurium', 'Carnation',
    'Gladiolus', 'Orchid', 'Bird of Paradise', "Gypsophila (Baby's Breath)", 'Limonium',
    'Aster', 'Alstroemeria', 'Dahlia', 'Zinnia', 'Sunflower', 'Iris', 'Lisianthus',
    'Snapdragon', 'Statice',
  ],
  Seasonal: [
    'Hibiscus', 'Periwinkle', 'Crossandra', 'Cosmos', 'Portulaca', 'Balsam', 'Petunia',
    'Pansy', 'Calendula', 'Morning Glory', 'Gomphrena', 'Celosia', 'Phlox', 'Coreopsis',
    'Gaillardia', 'Dianthus', 'Verbena', 'Impatiens',
  ],
  Pooja: [
    'Malligai Pooja Bundle', 'Mullai Pooja Bundle', 'Kanakambaram Pooja Bundle',
    'Samanthi Pooja Bundle', 'Roja Pooja Bundle', 'Lotus Pooja Bundle', 'Arali Pooja Bundle',
    'Nandiyavattam Pooja Bundle', 'Vadamalli Pooja Bundle', 'Thulasi Flowers',
    'Vilvam Flowers', 'Pavazhamalli Pooja', 'Sangu Pushpam Pooja', 'Marikozhundhu Pooja',
    'Thazhampoo Pooja', 'Aavarampoo Pooja', 'Sampangi Pooja', 'Thumbai Pooja',
    'Magizham Pooja', 'Sevanthi Pooja',
  ],
};

// High-demand pooja flowers that also get a 5 kg bulk pack
const bulkNames = new Set([
  'Orange Marigold', 'Yellow Marigold', 'African Marigold',
  'Madurai Malli', 'Salem Malli', 'Jathimalli',
  'Red Rose', 'Pink Rose',
  'White Samanthi', 'Yellow Samanthi',
  'Single Tuberose', 'Double Tuberose',
  'Orange Kanakambaram',
]);

const categoryFlavour = {
  Jasmine: 'a true Tamil favourite for gajra and evening pooja',
  Rose: 'always a hit with our Salem neighbours',
  Marigold: 'the go-to for temple garlands and festival decorations',
  Chrysanthemum: 'long-lasting and bright, just how our customers like samanthi',
  Tuberose: 'its sweet fragrance fills the whole house',
  Kanakambaram: 'the classic orange flower Tamil girls pin in their hair',
  Traditional: 'deeply rooted in our Tamil culture and pooja traditions',
  Bouquet: 'a cheerful pick for birthdays and surprise gifts',
  Seasonal: 'fresh from our garden friends around Salem',
  Pooja: 'prepared with care for daily pooja and temple visits',
};

function describe(name, category, sizeType) {
  const flavour = categoryFlavour[category] || 'a favourite at our Salem shop';
  if (sizeType === 'big') {
    return `A generous big bouquet of ${name}, arranged by hand at our Salem shop — ${flavour}. Perfect for weddings, festivals and grand gifts.`;
  }
  if (sizeType === 'bulk') {
    return `Fresh ${name} in a 5 kg bulk pack from the Salem market — ${flavour}. Ideal for temples, weddings and large garland orders.`;
  }
  return `Fresh ${name}, hand-picked at our Salem shop — ${flavour}. Lovely for gifting, pooja and everyday cheer.`;
}

// Deterministic pseudo-random helpers so re-seeds keep the same numbers
function hashStr(s) {
  let h = 5381;
  for (let i = 0; i < s.length; i++) h = ((h << 5) + h + s.charCodeAt(i)) >>> 0;
  return h;
}
const priceIn = (name, min, max) => min + (hashStr(name) % (max - min + 1));
const stockIn = (name, min, max) => min + (hashStr('stock:' + name) % (max - min + 1));

function buildProducts() {
  const products = [];
  for (const [category, names] of Object.entries(catalog)) {
    names.forEach((name, idx) => {
      // base loose/bunch product
      products.push({
        name,
        description: describe(name, category, 'small'),
        price: priceIn(name, 20, 150),
        stock: stockIn(name, 20, 120),
        sizeType: 'small',
        category,
      });
      // every 3rd flower (index 0, 3, 6, 9 ...) also gets a big bouquet
      if (idx % 3 === 0) {
        const bigName = `${name} — Big Bouquet`;
        products.push({
          name: bigName,
          description: describe(name, category, 'big'),
          price: priceIn(bigName, 250, 900),
          stock: stockIn(bigName, 5, 30),
          sizeType: 'big',
          category,
        });
      }
      // bulk packs for high-demand pooja flowers
      if (bulkNames.has(name)) {
        const bulkName = `${name} (5 kg Bulk)`;
        products.push({
          name: bulkName,
          description: describe(name, category, 'bulk'),
          price: priceIn(bulkName, 600, 2400),
          stock: stockIn(bulkName, 10, 50),
          sizeType: 'bulk',
          category,
        });
      }
    });
  }
  return products;
}

async function seed() {
  console.log('Seeding database...');

  // Admin user (only known people can login as admin)
  const adminHash = await bcrypt.hash('admin123', 10);
  await pool.query(
    `INSERT INTO users (name, email, password_hash, role, location) VALUES ($1, $2, $3, 'admin', $4)
     ON CONFLICT (email) DO UPDATE SET password_hash = EXCLUDED.password_hash, role = 'admin'`,
    ['Admin', 'admin@flower.com', adminHash, 'salem']
  );

  // Demo customer
  const demoHash = await bcrypt.hash('demo123', 10);
  await pool.query(
    `INSERT INTO users (name, email, password_hash, role, location) VALUES ($1, $2, $3, 'customer', $4)
     ON CONFLICT (email) DO UPDATE SET password_hash = EXCLUDED.password_hash`,
    ['Demo Customer', 'demo@flower.com', demoHash, 'salem']
  );

  const products = buildProducts();

  const perCategory = {};
  for (const p of products) {
    const image = pickImage(p.category, p.name);
    // Idempotent: only insert when the name is new, never delete anything
    await pool.query(
      `INSERT INTO products (name, description, price, stock, size_type, location, image_url, category)
       SELECT $1::text, $2::text, $3, $4, $5, $6, $7::text, $8::text
       WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = $1)`,
      [p.name, p.description, p.price, p.stock, p.sizeType, 'salem', image, p.category]
    );
    // Refresh image URL / category on existing products without touching orders/order_items
    await pool.query('UPDATE products SET image_url = $2, category = $3 WHERE name = $1', [
      p.name,
      image,
      p.category,
    ]);
    perCategory[p.category] = (perCategory[p.category] || 0) + 1;
  }

  console.log('Products seeded per category:');
  for (const [category, count] of Object.entries(perCategory)) {
    console.log(`  ${category}: ${count}`);
  }
  console.log(`Total products in catalog: ${products.length}`);
  console.log('Seed completed!');
}

module.exports = { seed };

// Only auto-run when executed directly (`node src/db/seed.js`),
// so migrate.js can require it without triggering a double run.
if (require.main === module) {
  seed()
    .then(() => pool.end())
    .catch(async (e) => {
      console.error(e);
      try { await pool.end(); } catch (_) {}
      process.exit(1);
    });
}
