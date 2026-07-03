const express = require('express');
const cors = require('cors');
const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const app = express();
const PORT = 3000;
const dbPath = path.join(__dirname, 'servis.db');

app.use(cors());
app.use(express.json());

const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Gagal membuka database:', err.message);
    process.exit(1);
  }
  console.log('Connected to SQLite database.');
});

// Safe schema migration - NEVER drops data
db.serialize(() => {
  // Create table if it doesn't exist yet (first time setup)
  const initSql = `
  CREATE TABLE IF NOT EXISTS servis (
    id_servis INTEGER PRIMARY KEY AUTOINCREMENT,
    tanggal TEXT NOT NULL DEFAULT (date('now')),
    nama_pelanggan TEXT NOT NULL,
    no_hp TEXT NOT NULL DEFAULT '',
    tipe_perangkat TEXT NOT NULL,
    model_perangkat TEXT NOT NULL DEFAULT '',
    keluhan TEXT NOT NULL,
    catatan TEXT DEFAULT '',
    estimasi_biaya REAL NOT NULL DEFAULT 0,
    status_pengerjaan TEXT NOT NULL DEFAULT 'Menunggu',
    garansi INTEGER NOT NULL DEFAULT 0,
    spareparts TEXT DEFAULT '[]'
  );
  `;
  db.run(initSql, (err) => {
    if (err) {
      console.error('Gagal membuat tabel servis:', err.message);
    } else {
      console.log('Tabel servis siap (data lama aman).');
      // Add columns if missing (for older installs)
      const cols = ['tanggal', 'no_hp', 'model_perangkat', 'catatan', 'spareparts'];
      const defaults = ["date('now')", "''", "''", "''", "'[]'"];
      cols.forEach((col, i) => {
        db.run(`ALTER TABLE servis ADD COLUMN ${col} TEXT DEFAULT ${defaults[i]}`, () => {});
      });
    }
  });
});

app.get('/', (req, res) => {
  res.json({ message: 'Ikhwan Gadget Solution - Service Manager API v4.0' });
});

app.get('/servis', (req, res) => {
  const sql = 'SELECT * FROM servis ORDER BY id_servis DESC';
  db.all(sql, [], (err, rows) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    res.json(rows);
  });
});

app.get('/servis/:id', (req, res) => {
  const id = req.params.id;
  const sql = 'SELECT * FROM servis WHERE id_servis = ?';
  db.get(sql, [id], (err, row) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    if (!row) {
      res.status(404).json({ error: 'Data servis tidak ditemukan' });
      return;
    }
    res.json(row);
  });
});

app.post('/servis', (req, res) => {
  const { tanggal, nama_pelanggan, no_hp, tipe_perangkat, model_perangkat, keluhan, catatan, estimasi_biaya, status_pengerjaan, garansi, spareparts } = req.body;
  
  const garansiValue = garansi ? 1 : 0;
  const sql = `INSERT INTO servis (tanggal, nama_pelanggan, no_hp, tipe_perangkat, model_perangkat, keluhan, catatan, estimasi_biaya, status_pengerjaan, garansi, spareparts)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`;
               
  db.run(sql, [tanggal, nama_pelanggan, no_hp, tipe_perangkat, model_perangkat, keluhan, catatan, estimasi_biaya, status_pengerjaan, garansiValue, spareparts], function (err) {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    res.status(201).json({ id_servis: this.lastID, ...req.body, garansi: garansiValue });
  });
});

app.put('/servis/:id', (req, res) => {
  const id = req.params.id;
  const { tanggal, nama_pelanggan, no_hp, tipe_perangkat, model_perangkat, keluhan, catatan, estimasi_biaya, status_pengerjaan, garansi, spareparts } = req.body;
  
  const garansiValue = garansi ? 1 : 0;
  const sql = `UPDATE servis SET tanggal = ?, nama_pelanggan = ?, no_hp = ?, tipe_perangkat = ?, model_perangkat = ?, keluhan = ?, catatan = ?, estimasi_biaya = ?, status_pengerjaan = ?, garansi = ?, spareparts = ? WHERE id_servis = ?`;
  
  db.run(sql, [tanggal, nama_pelanggan, no_hp, tipe_perangkat, model_perangkat, keluhan, catatan, estimasi_biaya, status_pengerjaan, garansiValue, spareparts, id], function (err) {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    if (this.changes === 0) {
      res.status(404).json({ error: 'Data servis tidak ditemukan' });
      return;
    }
    res.json({ id_servis: Number(id), ...req.body, garansi: garansiValue });
  });
});

app.delete('/servis/:id', (req, res) => {
  const id = req.params.id;
  const sql = 'DELETE FROM servis WHERE id_servis = ?';
  db.run(sql, [id], function (err) {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    if (this.changes === 0) {
      res.status(404).json({ error: 'Data servis tidak ditemukan' });
      return;
    }
    res.json({ message: 'Data servis berhasil dihapus' });
  });
});

app.listen(PORT, () => {
  console.log(`Server berjalan pada http://0.0.0.0:${PORT}`);
});
