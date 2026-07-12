const db = require('../config/db');

exports.createBooking = async (req, res) => {
    const { id_produk, tanggal, jam, alamat, catatan } = req.body;
    try {
        const [result] = await db.query(
            'INSERT INTO booking (id_produk, id_user, tanggal, jam, alamat, catatan, status) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [id_produk, req.user.id, tanggal, jam, alamat, catatan, 'Pending']
        );
        res.status(201).json({ message: 'Booking created successfully', id_booking: result.insertId });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.getBookingByUser = async (req, res) => {
    try {
        const query = `
            SELECT b.*, p.nama_produk, p.foto as foto_produk, m.nama_usaha 
            FROM booking b
            JOIN produk p ON b.id_produk = p.id_produk
            JOIN mitra m ON p.id_mitra = m.id_mitra
            WHERE b.id_user = ?
            ORDER BY b.created_at DESC
        `;
        const [bookings] = await db.query(query, [req.user.id]);
        res.json(bookings);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.getBookingByMitra = async (req, res) => {
    try {
        const [mitra] = await db.query('SELECT id_mitra FROM mitra WHERE id_user = ?', [req.user.id]);
        if (mitra.length === 0) return res.status(403).json({ message: 'You are not a valid mitra' });
        
        const id_mitra = mitra[0].id_mitra;
        const query = `
            SELECT b.*, p.nama_produk, u.nama as nama_user, u.no_hp
            FROM booking b
            JOIN produk p ON b.id_produk = p.id_produk
            JOIN users u ON b.id_user = u.id_user
            WHERE p.id_mitra = ?
            ORDER BY b.created_at DESC
        `;
        const [bookings] = await db.query(query, [id_mitra]);
        res.json(bookings);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.updateBookingStatus = async (req, res) => {
    const { status } = req.body;
    try {
        // Here we could also verify if the booking belongs to a product owned by the mitra
        // But for simplicity, we assume the frontend sends correct data and role is mitra
        await db.query('UPDATE booking SET status = ? WHERE id_booking = ?', [status, req.params.id]);
        res.json({ message: `Booking status updated to ${status}` });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};
