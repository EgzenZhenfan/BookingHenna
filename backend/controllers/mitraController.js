const db = require('../config/db');

exports.getAllMitra = async (req, res) => {
    try {
        const query = `
            SELECT m.*, (SELECT COUNT(*) FROM produk p WHERE p.id_mitra = m.id_mitra AND p.status = 'Aktif') as jumlah_produk
            FROM mitra m
        `;
        const [mitras] = await db.query(query);
        res.json(mitras);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.getMitraById = async (req, res) => {
    try {
        const [mitras] = await db.query('SELECT * FROM mitra WHERE id_mitra = ?', [req.params.id]);
        if (mitras.length === 0) return res.status(404).json({ message: 'Mitra not found' });
        res.json(mitras[0]);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.updateMitraProfile = async (req, res) => {
    const { nama_usaha, alamat, kota, deskripsi, jam_operasional } = req.body;
    try {
        // We find the mitra by id_user from the token
        const [mitra] = await db.query('SELECT id_mitra FROM mitra WHERE id_user = ?', [req.user.id]);
        if (mitra.length === 0) return res.status(404).json({ message: 'Mitra profile not found for this user' });
        
        await db.query(
            'UPDATE mitra SET nama_usaha=?, alamat=?, kota=?, deskripsi=?, jam_operasional=? WHERE id_user=?',
            [nama_usaha, alamat, kota, deskripsi, jam_operasional, req.user.id]
        );
        res.json({ message: 'Mitra profile updated successfully' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};
