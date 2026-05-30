


const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

const db = new sqlite3.Database('./local.db');

db.serialize(() => {
  db.run("CREATE TABLE IF NOT EXISTS users (id TEXT PRIMARY KEY, role TEXT, name TEXT, email TEXT, assignedTrainerId TEXT, password TEXT)");
  db.run("CREATE TABLE IF NOT EXISTS messages (id TEXT PRIMARY KEY, chatId TEXT, senderId TEXT, receiverId TEXT, text TEXT, createdAt TEXT, status TEXT)");
  db.run("CREATE TABLE IF NOT EXISTS requests (id TEXT PRIMARY KEY, memberId TEXT, trainerId TEXT, requestedAt TEXT, scheduledFor TEXT, note TEXT, status TEXT)");
  db.run("CREATE TABLE IF NOT EXISTS sessions (id TEXT PRIMARY KEY, memberId TEXT, trainerId TEXT, startedAt TEXT, endedAt TEXT, durationSec INTEGER)");
  
  // Seed database with Trainer Aarav right away if absent
  db.run("INSERT OR IGNORE INTO users (id, role, name, email, password) VALUES ('trainer_aarav_01', 'trainer', 'Aarav (Lead Trainer)', 'aarav@gmail.com', 'aarav@123')");
});

// --- API ENDPOINTS ---

app.get('/api/trainers', (req, res) => {
  db.all("SELECT * FROM users WHERE role = 'trainer'", [], (err, rows) => res.json(rows));
});

app.post('/api/users', (req, res) => {
  const { id, role, name, email, assignedTrainerId } = req.body;
  db.run("INSERT OR REPLACE INTO users VALUES (?, ?, ?, ?, ?)", [id, role, name, email, assignedTrainerId], () => res.sendStatus(201));
});

// Retrieve messages filtered by chatId channel configuration metrics
// app.get('/api/messages', (req, res) => {
//   const { chatId } = req.query;
//   db.all("SELECT * FROM messages WHERE chatId = ? ORDER BY createdAt ASC", [chatId], (err, rows) => {
//     if (err) return res.status(500).json({ error: err.message });
//     res.json(rows);
//   });
// });

// // Update single/double read state checks
app.post('/api/messages/update-status', (req, res) => {
  const { id, status } = req.body;
  db.run("UPDATE messages SET status = ? WHERE id = ?", [status, id], function(err) {
    if (err) return res.status(500).json({ error: err.message });
    res.sendStatus(200);
  });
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

// login 
// --- AUTHENTICATION LOGIN ROUTE ---
app.post('/api/login', (req, res) => {
  const { email, password } = req.body;

  // 1. Structural Sanity Check
  if (!email || !password) {
    return res.status(400).json({ error: "Missing email or password parameters" });
  }

  // 2. Query the SQLite database record
  db.get("SELECT * FROM users WHERE email = ?", [email.toLowerCase().trim()], (err, user) => {
    if (err) {
      return res.status(500).json({ error: "Internal server database error" });
    }

    // 3. Verify user existence and passport string verification match
    if (!user || user.password !== password) {
      return res.status(401).json({ error: "Invalid email or password credentials" });
    }

    // 4. Generate a unique session token signature (using time matrix stamp strings)
    const newSessionToken = `session_${user.id}_${Date.now()}`;

    // 5. Persist token state array matrix to server database matching profile
    db.run("UPDATE users SET token = ? WHERE id = ?", [newSessionToken, user.id], (updateErr) => {
      // if (updateErr) {
      //   console.log(updateErr)
      //   return res.status(500).json({ error: "Failed to allocate secure profile session" });
      // }

      // 6. Return profile map to Flutter client without exposing password string hash blocks
      return res.status(200).json({
        message: "Login authenticated successfully",
        token: newSessionToken,
        user: {
          id: user.id,
          role: user.role,
          name: user.name,
          email: user.email,
          assignedTrainerId: user.assignedTrainerId
        }
      });
    });
  });
});

app.listen(3000, () => console.log('WTF Backend Hub active on port 3000'));