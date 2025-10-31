import pool from "./database.js";

// Coba query sederhana
async function test() {
  try {
    const [rows] = await pool.query("SHOW TABLES");
    console.log("Koneksi berhasil. Tabel:", rows);
  } catch (err) {
    console.error("Koneksi gagal:", err);
  }
}

test();
