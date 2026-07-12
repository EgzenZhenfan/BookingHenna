const db = require('../config/db');

exports.getProfile = async (req, res) => {
    try {
        const [users] = await db.query('SELECT id_user, nama, email, no_hp, role, created_at FROM users WHERE id_user = ?', [req.user.id]);
        if (users.length === 0) return res.status(404).json({ message: 'User not found' });
        res.json(users[0]);
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.updateProfile = async (req, res) => {
    const { nama, no_hp } = req.body;
    try {
        await db.query('UPDATE users SET nama = ?, no_hp = ? WHERE id_user = ?', [nama, no_hp, req.user.id]);
        res.json({ message: 'Profile updated successfully' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: 'Server error' });
    }
};
