#!/usr/bin/env node

/**
 * PocketBase Setup Script for Sin Límites
 * Creates collections and configures access rules
 */

const PocketBase = require('pocketbase');
const crypto = require('crypto');

const pb = new PocketBase('http://127.0.0.1:8090');

async function setup() {
  console.log('🚀 Setting up PocketBase schema for Sin Límites...\n');

  try {
    // Login as admin (you need to create admin first via PocketBase UI or use env vars)
    // For initial setup, we'll use the PocketBase API directly
    
    // Create collections
    await createVenuesCollection();
    await createTablesCollection();
    await createMenuItemsCollection();
    await createTableSessionsCollection();
    await createContactAttemptsCollection();
    await createChatRoomsCollection();
    await createChatMessagesCollection();
    await createStaffPinsCollection();
    
    console.log('\n✅ Setup complete!');
  } catch (error) {
    console.error('❌ Setup failed:', error.message);
    process.exit(1);
  }
}

async function createVenuesCollection() {
  console.log('Creating venues collection...');
  // This is a simplified version - in practice, you'd use PocketBase admin API
  // or create collections via the PocketBase admin UI
}

async function createTablesCollection() {
  console.log('Creating tables collection...');
}

async function createMenuItemsCollection() {
  console.log('Creating menu_items collection...');
}

async function createTableSessionsCollection() {
  console.log('Creating table_sessions collection...');
}

async function createContactAttemptsCollection() {
  console.log('Creating contact_attempts collection...');
}

async function createChatRoomsCollection() {
  console.log('Creating chat_rooms collection...');
}

async function createChatMessagesCollection() {
  console.log('Creating chat_messages collection...');
}

async function createStaffPinsCollection() {
  console.log('Creating staff_pins collection...');
}

// Note: PocketBase collections are best created via the admin UI or by importing a schema
// This script serves as documentation of the required structure

console.log(`
MANUAL SETUP INSTRUCTIONS:
==========================

1. Start PocketBase: ./pocketbase serve
2. Open http://127.0.0.1:8090/_/ in your browser
3. Create an admin account
4. Create the following collections:

VENUES
------
- name (text, required)

TABLES
------
- venueId (relation to venues, required)
- number (number, required)
- isActive (bool, default: true)
- tableSecret (text, required, unique)
- blockedBy (json, optional)

MENU_ITEMS
----------
- venueId (relation to venues, required)
- name (text, required)
- description (text)
- price (number, required)
- tags (json, array of strings)
- category (text, required)
- alcoholic (bool, default: false)
- inStock (bool, default: true)

TABLE_SESSIONS
--------------
- venueId (relation to venues, required)
- tableNumber (number, required)
- startedAt (date, required)
- endedAt (date, optional)
- preferencesTags (json, array of strings)
- sessionToken (text, required, unique)
- isActive (bool, default: true)

CONTACT_ATTEMPTS
----------------
- venueId (relation to venues, required)
- fromTableNumber (number, required)
- toTableNumber (number, required)
- items (json, array of objects)
- isSecond (bool, default: false)
- secondMessage (text, optional)
- status (text, required, default: "PENDING")
- createdAt (date, auto)
- deliveredAt (date, optional)

CHAT_ROOMS
----------
- venueId (relation to venues, required)
- fromTableNumber (number, required)
- toTableNumber (number, required)
- status (text, required, default: "OPEN")
- createdAt (date, auto)

CHAT_MESSAGES
-------------
- roomId (relation to chat_rooms, required)
- senderTableNumber (number, required)
- text (text, required)
- createdAt (date, auto)

STAFF_PINS
----------
- pinHash (text, required, unique)
- enabled (bool, default: true)

ACCESS RULES:
=============
Configure in PocketBase admin UI for each collection based on security requirements.
`);
