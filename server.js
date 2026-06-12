// server.js
const express = require('express');
const { poolPromise, sql } = require('./db');
const app = express();

app.use(express.json());
app.use(express.static('public'));

// 1. AUTHENTICATION: Sign In
app.post('/api/signin', async (req, res) => {
    try {
        const { email, password } = req.body; 
        const pool = await poolPromise;
        const result = await pool.request()
            .input('Email', sql.VarChar(100), email)
            .execute('sp_SignIn'); 
        
        if (result.recordset.length > 0) {
            res.json({ success: true, user: result.recordset[0] });
        } else {
            res.status(401).json({ success: false, message: 'Invalid credentials' });
        }
    } catch (err) {
        res.status(500).send(err.message);
    }
});

// 2. CONTENT: Get All Content 
app.get('/api/content', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query('SELECT * FROM vw_ContentDetails');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

// 3. WATCHLIST: Get User's Watchlist
app.get('/api/watchlist/:userId', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('UserID', sql.VarChar(10), req.params.userId)
            .execute('sp_GetWatchList');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send(err.message);
    }
});

// 4. WATCHLIST: Add to Watchlist
app.post('/api/watchlist', async (req, res) => {
    try {
        const { userId, contentId } = req.body;
        const pool = await poolPromise;
        await pool.request()
            .input('UserID', sql.VarChar(10), userId)
            .input('ContentID', sql.Int, contentId)
            .execute('sp_AddToWatchList');
        res.json({ success: true, message: 'Added to watchlist' });
    } catch (err) {
        res.status(500).send(err.message);
    }
});

// 5. STATS: For Admin Dashboard 
app.get('/api/stats/dashboard', async (req, res) => {
    try {
        const pool = await poolPromise;
        const userCount = await pool.request().query('SELECT COUNT(*) as count FROM Users');
        const avgRating = await pool.request().query('SELECT AVG(RatingValue) as avg FROM Ratings');
        
        res.json({
            activeUsers: userCount.recordset[0].count,
            averageRating: avgRating.recordset[0].avg || 0
        });
    } catch (err) {
        res.status(500).send(err.message);
    }
});

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
});
