const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
require('dotenv').config();

async function init() {
    try {
        const connection = await mysql.createConnection({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            multipleStatements: true
        });

        const sql = fs.readFileSync(path.join(__dirname, 'database.sql'), 'utf8');
        
        console.log('Executing database setup...');
        await connection.query(sql);
        console.log('Database and tables created successfully!');
        
        // Also insert a test mitra so we can login and see the dashboard
        await connection.query(`USE henna_booking;`);
        
        // Create user for mitra
        const bcrypt = require('bcryptjs');
        const salt = await bcrypt.genSalt(10);
        const hash = await bcrypt.hash('password123', salt);
        
        await connection.query(`
            INSERT IGNORE INTO users (id_user, nama, email, password, no_hp, role)
            VALUES (1, 'Mitra Test', 'mitra@test.com', ?, '08123456789', 'mitra');
        `, [hash]);
        
        await connection.query(`
            INSERT IGNORE INTO mitra (id_mitra, id_user, nama_usaha, alamat, kota, deskripsi, jam_operasional)
            VALUES (1, 1, 'Henna Cantik', 'Jl. Sudirman No 1', 'Jakarta', 'Melayani jasa henna terbaik', '09:00 - 17:00');
        `);

        // Create user for pelanggan
        const hash2 = await bcrypt.hash('password123', salt);
        await connection.query(`
            INSERT IGNORE INTO users (id_user, nama, email, password, no_hp, role)
            VALUES (2, 'User Test', 'user@test.com', ?, '08987654321', 'user');
        `, [hash2]);

        await connection.end();
        process.exit(0);
    } catch (e) {
        console.error(e);
        process.exit(1);
    }
}
init();
