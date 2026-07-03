const sqlite3 = require('sqlite3').verbose();
const db = new sqlite3.Database('./backend/servis.db');
db.get("SELECT sql FROM sqlite_master WHERE type='table' AND name='servis'", (err, row) => {
  console.log(row.sql);
  db.all("SELECT * FROM servis", (err, rows) => {
    console.log(rows);
  });
});
