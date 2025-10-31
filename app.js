import express from "express";
import bodyParser from "body-parser";
import {
  getAllCourses,
  getCourseById,
  addCourse,
  updateCourse,
  deleteCourse,
} from "./database.js";

const app = express();
const port = 3000;

// Middleware parsing json
app.use(bodyParser.json());

// GET semua course
app.get("/course", async (req, res) => {
  try {
    const courses = await getAllCourses();
    res.json(courses);
  } catch (err) {
    res.status(500).json({ error: "Gagal mengambil data course" });
  }
});

// GET 1 course by id
app.get("/course/:id", async (req, res) => {
  try {
    const course = await getCourseById(req.params.id);
    if (!course) {
      return res.status(404).json({ error: "Course tidak ditemukan" });
    }
    res.json(course);
  } catch (err) {
    res.status(500).json({ error: "Gagal mengambil data course" });
  }
});

// POST tambah course baru
app.post("/course", async (req, res) => {
  try {
    const insertId = await addCourse(req.body);
    res
      .status(201)
      .json({ message: "Course ditambahkan", produk_id: insertId });
  } catch (err) {
    res.status(500).json({ error: "Gagal menambahkan course" });
  }
});

// PATCH/PUT update course by id
app.patch("/course/:id", async (req, res) => {
  try {
    const affected = await updateCourse(req.params.id, req.body);
    if (affected === 0) {
      return res
        .status(404)
        .json({ error: "Course tidak ditemukan/tidak terjadi perubahan" });
    }
    res.json({ message: "Course berhasil diupdate" });
  } catch (err) {
    res.status(500).json({ error: "Gagal mengupdate course" });
  }
});

// DELETE course by id
app.delete("/course/:id", async (req, res) => {
  try {
    const affected = await deleteCourse(req.params.id);
    if (affected === 0) {
      return res.status(404).json({ error: "Course tidak ditemukan" });
    }
    res.json({ message: "Course berhasil dihapus" });
  } catch (err) {
    res.status(500).json({ error: "Gagal menghapus course" });
  }
});

// Mulai server
app.listen(port, () => {
  console.log(`EduCourse REST API listening on port ${port}`);
});
