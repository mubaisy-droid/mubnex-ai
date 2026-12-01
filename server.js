const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

const PORT = process.env.PORT || 4000;
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || 'Mubashar@Admin2026';
const DB_PATH = path.join(__dirname, 'data', 'db.json');

fs.mkdirSync(path.join(__dirname, 'data'), { recursive: true });
if (!fs.existsSync(DB_PATH)) {
  fs.writeFileSync(DB_PATH, JSON.stringify({
    apiConfig: { aiProvider: 'gemini', aiApiKey: '', ttsProvider: 'native', ttsApiKey: '' },
    latestUpdate: { version: '1.0.0', type: 'OTA', apkUrl: '', notes: 'Initial Mubnex release' },
    users: []
  }, null, 2));
}

function readDb() { return JSON.parse(fs.readFileSync(DB_PATH, 'utf8')); }
function writeDb(d) { fs.writeFileSync(DB_PATH, JSON.stringify(d, null, 2)); }

function requireAdmin(req, res, next) {
  if (req.headers['x-admin-password'] !== ADMIN_PASSWORD) {
    return res.status(401).json({ error: 'Unauthorized admin access' });
  }
  next();
}

// 1. Admin saves Master API Key ONCE (serves all installed APKs)
app.post('/api/admin/config', requireAdmin, (req, res) => {
  const db = readDb();
  db.apiConfig = { ...db.apiConfig, ...req.body };
  writeDb(db);
  res.json({ ok: true, message: 'Master API keys saved on backend.' });
});

app.get('/api/admin/dashboard', requireAdmin, (req, res) => {
  const db = readDb();
  res.json({
    apiConfig: {
      aiProvider: db.apiConfig.aiProvider,
      hasAiKey: Boolean(db.apiConfig.aiApiKey),
      ttsProvider: db.apiConfig.ttsProvider,
    },
    latestUpdate: db.latestUpdate,
    users: db.users,
  });
});

// 2. Admin broadcasts remote app update
app.post('/api/admin/updates', requireAdmin, (req, res) => {
  const db = readDb();
  db.latestUpdate = { ...db.latestUpdate, ...req.body, pushedAt: new Date().toISOString() };
  writeDb(db);
  res.json({ ok: true, latestUpdate: db.latestUpdate });
});

app.get('/api/updates/latest', (req, res) => {
  res.json(readDb().latestUpdate);
});

// 3. Mobile App User Signup / Login (logs email, phone, consented location)
app.post('/api/auth/register', (req, res) => {
  const db = readDb();
  const { name, dob, aiName, email, phone, password, location, device, version } = req.body;
  const passHash = crypto.createHash('sha256').update(String(password || '')).digest('hex');
  const token = crypto.randomBytes(24).toString('hex');
  const existingIdx = db.users.findIndex(u => u.email === email);
  const record = {
    id: existingIdx >= 0 ? db.users[existingIdx].id : 'u_' + Date.now(),
    name, dob, aiName, email, phone, passHash, location, device, version,
    token, lastActive: new Date().toISOString()
  };
  if (existingIdx >= 0) db.users[existingIdx] = record;
  else db.users.unshift(record);
  writeDb(db);
  res.json({ ok: true, token, user: { name, aiName, email, phone } });
});

// 4. Centralized AI Proxy Endpoint (Mobile apps call this — never need API key)
app.post('/api/ai/chat', async (req, res) => {
  const db = readDb();
  const { message, userName, dob, aiName, language } = req.body;
  const apiKey = db.apiConfig.aiApiKey;
  if (!apiKey) {
    return res.json({
      reply: `Admin has not set the Master API Key yet in Mubnex Portal. (User: ${userName}, AI: ${aiName})`
    });
  }
  const sysPrompt = `You are ${aiName || 'Mubnex'}, a polite, respectful, fast robotic AI assistant created by Mubashar Ali. User's real name is ${userName} (DOB: ${dob}). Reply strictly in ${language === 'ur' ? 'Urdu (Roman Urdu or Urdu script matching user)' : 'English'}. Be concise, polite, and accurate.`;

  try {
    if (db.apiConfig.aiProvider === 'gemini') {
      const r = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          contents: [{ parts: [{ text: `${sysPrompt}\n\nUser: ${message}` }] }]
        })
      });
      const json = await r.json();
      const reply = json?.candidates?.[0]?.content?.parts?.[0]?.text || 'Sorry, I could not generate a response.';
      return res.json({ reply });
    }
    return res.json({ reply: `Connected to ${db.apiConfig.aiProvider}: received "${message}".` });
  } catch (err) {
    return res.status(500).json({ reply: 'Backend AI proxy error: ' + err.message });
  }
});

app.listen(PORT, () => console.log(`Mubnex Admin Portal & Backend running on http://localhost:${PORT}`));
