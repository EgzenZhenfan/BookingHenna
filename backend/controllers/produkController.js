const db = require('../config/db');

exports.getProdukByMitra = async (req, res) => {
    try {
        const query = `
            SELECT p.*, k.nama_kategori 
            FROM produk p 
            JOIN kategori k ON p.id_kategori = k.id_kategori 
            WHERE p.id_mitra = ? AND p.status = 'Aktif'
        `;
        const [produk] = await db.query(query, [req.params.id_mitra]);
        res.json(produk);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.getProdukById = async (req, res) => {
    try {
        const query = `
            SELECT p.*, k.nama_kategori, m.nama_usaha 
            FROM produk p 
            JOIN kategori k ON p.id_kategori = k.id_kategori 
            JOIN mitra m ON p.id_mitra = m.id_mitra
            WHERE p.id_produk = ?
        `;
        const [produk] = await db.query(query, [req.params.id]);
        if (produk.length === 0) return res.status(404).json({ message: 'Produk not found' });
        res.json(produk[0]);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.addProduk = async (req, res) => {
    const { id_kategori, nama_produk, harga, deskripsi, foto } = req.body;
    try {
        const [mitra] = await db.query('SELECT id_mitra FROM mitra WHERE id_user = ?', [req.user.id]);
        if (mitra.length === 0) return res.status(403).json({ message: 'You are not a valid mitra' });
        
        const id_mitra = mitra[0].id_mitra;
        const [result] = await db.query(
            'INSERT INTO produk (id_mitra, id_kategori, nama_produk, harga, deskripsi, foto) VALUES (?, ?, ?, ?, ?, ?)',
            [id_mitra, id_kategori, nama_produk, harga, deskripsi, foto || null]
        );
        res.status(201).json({ message: 'Produk added successfully', id_produk: result.insertId });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.updateProduk = async (req, res) => {
    const { id_kategori, nama_produk, harga, deskripsi, foto, status } = req.body;
    try {
        await db.query(
            'UPDATE produk SET id_kategori=?, nama_produk=?, harga=?, deskripsi=?, foto=?, status=? WHERE id_produk=?',
            [id_kategori, nama_produk, harga, deskripsi, foto || null, status || 'Aktif', req.params.id]
        );
        res.json({ message: 'Produk updated successfully' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.deleteProduk = async (req, res) => {
    try {
        await db.query('UPDATE produk SET status = "Nonaktif" WHERE id_produk = ?', [req.params.id]);
        res.json({ message: 'Produk deactivated successfully' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};
