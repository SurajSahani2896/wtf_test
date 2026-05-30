


const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

const db = new sqlite3.Database('./local.db');

db.serialize(() => {
  db.run("CREATE TABLE IF NOT EXISTS users (id TEXT PRIMARY KEY, role TEXT, name TEXT, email TEXT, assignedTrainerId TEXT)");
  db.run("CREATE TABLE IF NOT EXISTS messages (id TEXT PRIMARY KEY, chatId TEXT, senderId TEXT, receiverId TEXT, text TEXT, createdAt TEXT, status TEXT)");
  db.run("CREATE TABLE IF NOT EXISTS requests (id TEXT PRIMARY KEY, memberId TEXT, trainerId TEXT, requestedAt TEXT, scheduledFor TEXT, note TEXT, status TEXT)");
  db.run("CREATE TABLE IF NOT EXISTS sessions (id TEXT PRIMARY KEY, memberId TEXT, trainerId TEXT, startedAt TEXT, endedAt TEXT, durationSec INTEGER)");
  
  // Seed database with Trainer Aarav right away if absent
  db.run("INSERT OR IGNORE INTO users (id, role, name, email) VALUES ('trainer_aarav_01', 'trainer', 'Aarav (Lead Trainer)', 'aarav@fitness.com')");
});

// --- API ENDPOINTS ---

app.get('/api/trainers', (req, res) => {
  db.all("SELECT * FROM users WHERE role = 'trainer'", [], (err, rows) => res.json(rows));
});

app.post('/api/users', (req, res) => {
  const { id, role, name, email, assignedTrainerId } = req.body;
  db.run("INSERT OR REPLACE INTO users VALUES (?, ?, ?, ?, ?)", [id, role, name, email, assignedTrainerId], () => res.sendStatus(201));
});

app.get('/api/messages', (req, res) => {
  db.all("SELECT * FROM messages ORDER BY createdAt ASC", [], (err, rows) => res.json(rows));
});

app.post('/api/messages', (req, res) => {
  const { id, chatId, senderId, receiverId, text, createdAt, status } = req.body;
  db.run("INSERT INTO messages VALUES (?, ?, ?, ?, ?, ?, ?)", [id, chatId, senderId, receiverId, text, createdAt, status], () => res.sendStatus(201));
});

app.get('/api/requests', (req, res) => {
  db.all("SELECT * FROM requests", [], (err, rows) => res.json(rows));
});

app.post('/api/requests', (req, res) => {
  const { id, memberId, trainerId, requestedAt, scheduledFor, note, status } = req.body;
  db.run("INSERT INTO requests VALUES (?, ?, ?, ?, ?, ?, ?)", [id, memberId, trainerId, requestedAt, scheduledFor, note, status], () => res.sendStatus(201));
});

app.get('/api/sessions', (req, res) => {
  db.all("SELECT * FROM sessions", [], (err, rows) => res.json(rows));
});

app.listen(3000, () => console.log('FitPro Backend Hub active on port 3000'));