import mysql from "mysql2/promise";
import dotenv from "dotenv";

dotenv.config();

const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  port: process.env.DB_PORT,
});

// Ambil semua course detail dari view
export async function getAllCourses() {
  try {
    const [rows] = await pool.query("SELECT * FROM course_details");
    return rows;
  } catch (err) {
    console.error("Error getAllCourses:", err);
    throw err;
  }
}

// Ambil satu course detail by produk_id
export async function getCourseById(produk_id) {
  try {
    const [rows] = await pool.query(
      "SELECT * FROM course_details WHERE produk_id = ?",
      [produk_id]
    );
    return rows[0];
  } catch (err) {
    console.error("Error getCourseById:", err);
    throw err;
  }
}

// Tambah course baru ke tabel produk_kelas
export async function addCourse(data) {
  const {
    nama_kelas,
    deskripsi,
    kategori_id,
    tutor_id,
    harga,
    jadwal_mulai,
    jadwal_selesai,
    status = "active",
  } = data;
  try {
    const [result] = await pool.query(
      `INSERT INTO produk_kelas (
        nama_kelas, deskripsi, kategori_id, tutor_id, harga, jadwal_mulai, jadwal_selesai, status
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        nama_kelas,
        deskripsi,
        kategori_id,
        tutor_id,
        harga,
        jadwal_mulai,
        jadwal_selesai,
        status,
      ]
    );
    return result.insertId;
  } catch (err) {
    console.error("Error addCourse:", err);
    throw err;
  }
}

// Update course di tabel produk_kelas by produk_id
export async function updateCourse(produk_id, data) {
  try {
    const allowedFields = [
      "nama_kelas",
      "deskripsi",
      "kategori_id",
      "tutor_id",
      "harga",
      "jadwal_mulai",
      "jadwal_selesai",
      "status",
    ];
    const fields = [];
    const values = [];
    for (const key in data) {
      if (allowedFields.includes(key)) {
        fields.push(`${key} = ?`);
        values.push(data[key]);
      }
    }
    values.push(produk_id);

    if (fields.length === 0) {
      throw new Error("No valid fields to update");
    }

    const [result] = await pool.query(
      `UPDATE produk_kelas SET ${fields.join(", ")} WHERE produk_id = ?`,
      values
    );
    return result.affectedRows;
  } catch (err) {
    console.error("Error updateCourse:", err);
    throw err;
  }
}

// Hapus course by produk_id
export async function deleteCourse(produk_id) {
  try {
    const [result] = await pool.query(
      "DELETE FROM produk_kelas WHERE produk_id = ?",
      [produk_id]
    );
    return result.affectedRows;
  } catch (err) {
    console.error("Error deleteCourse:", err);
    throw err;
  }
}

export default pool;
