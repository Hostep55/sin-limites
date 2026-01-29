#!/usr/bin/env node

/**
 * Seed script for Sin Límites
 * Creates venue, tables with secrets, and menu items
 */

const crypto = require('crypto');
const fs = require('fs');

function generateSecret() {
  return crypto.randomBytes(32).toString('hex');
}

function hashPin(pin) {
  return crypto.createHash('sha256').update(pin).digest('hex');
}

// Generate venue and tables data
const venueId = 'venue_' + crypto.randomBytes(8).toString('hex');

const venue = {
  id: venueId,
  name: 'Sin Límites'
};

const tables = [];
for (let i = 1; i <= 10; i++) {
  tables.push({
    venueId: venueId,
    number: i,
    isActive: true,
    tableSecret: generateSecret(),
    blockedBy: []
  });
}

// Menu items
const menuItems = [
  // Bottles
  {
    venueId: venueId,
    name: 'Botella de Aguardiente',
    description: 'Botella completa de aguardiente',
    price: 80000,
    tags: ['aguardiente', 'fuerte', 'tradicional'],
    category: 'Botellas',
    alcoholic: true,
    inStock: true
  },
  {
    venueId: venueId,
    name: 'Botella de Ron',
    description: 'Botella completa de ron',
    price: 90000,
    tags: ['ron', 'suave', 'dulce'],
    category: 'Botellas',
    alcoholic: true,
    inStock: true
  },
  {
    venueId: venueId,
    name: 'Botella de Whisky',
    description: 'Botella completa de whisky',
    price: 120000,
    tags: ['whisky', 'fuerte', 'seco'],
    category: 'Botellas',
    alcoholic: true,
    inStock: true
  },
  // Simple drinks
  {
    venueId: venueId,
    name: 'Shot de Aguardiente',
    description: 'Trago de aguardiente',
    price: 8000,
    tags: ['aguardiente', 'fuerte', 'rápido'],
    category: 'Tragos Simples',
    alcoholic: true,
    inStock: true
  },
  {
    venueId: venueId,
    name: 'Cuba Libre',
    description: 'Ron con coca cola y limón',
    price: 15000,
    tags: ['ron', 'refrescante', 'dulce', 'cítrico'],
    category: 'Tragos Simples',
    alcoholic: true,
    inStock: true
  },
  {
    venueId: venueId,
    name: 'Whisky en las Rocas',
    description: 'Whisky con hielo',
    price: 18000,
    tags: ['whisky', 'fuerte', 'seco', 'frío'],
    category: 'Tragos Simples',
    alcoholic: true,
    inStock: true
  },
  // Top 3 cocktails
  {
    venueId: venueId,
    name: 'Mojito',
    description: 'Ron blanco, menta, limón, azúcar y soda',
    price: 22000,
    tags: ['ron', 'refrescante', 'cítrico', 'suave', 'frío'],
    category: 'Cócteles',
    alcoholic: true,
    inStock: true
  },
  {
    venueId: venueId,
    name: 'Margarita',
    description: 'Tequila, triple sec y jugo de limón',
    price: 24000,
    tags: ['cítrico', 'fuerte', 'refrescante', 'frío'],
    category: 'Cócteles',
    alcoholic: true,
    inStock: true
  },
  {
    venueId: venueId,
    name: 'Cosmopolitan',
    description: 'Vodka, triple sec, jugo de arándano y limón',
    price: 26000,
    tags: ['dulce', 'suave', 'refrescante', 'frío'],
    category: 'Cócteles',
    alcoholic: true,
    inStock: true
  }
];

// Default staff PIN: 1234
const staffPins = [
  {
    pinHash: hashPin('1234'),
    enabled: true
  }
];

// Export data
const seedData = {
  venue,
  tables,
  menuItems,
  staffPins
};

console.log('Generated seed data:');
console.log(JSON.stringify(seedData, null, 2));

// Save to file
fs.writeFileSync('seed_data.json', JSON.stringify(seedData, null, 2));
console.log('\n✅ Seed data saved to seed_data.json');

// Generate QR data file
const qrData = tables.map(table => ({
  tableNumber: table.number,
  qrContent: `SL|${venueId}|${table.number}|${table.tableSecret}`,
  deepLink: `sinlimites://table/${table.number}?v=${venueId}&k=${table.tableSecret}`
}));

fs.writeFileSync('qr_data.json', JSON.stringify(qrData, null, 2));
console.log('✅ QR data saved to qr_data.json');

console.log('\n📋 Default Staff PIN: 1234');
console.log('\nTo import this data into PocketBase:');
console.log('1. Start PocketBase: ./pocketbase serve');
console.log('2. Use the admin UI or API to import the data from seed_data.json');
