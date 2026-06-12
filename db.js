// db.js
const sql = require('mssql/msnodesqlv8');

const config = {
    connectionString: 'Driver={ODBC Driver 17 for SQL Server};Server=ABEER\\SQLEXPRESS;Database=Netflix;Trusted_Connection=yes;'
};

const poolPromise = new sql.ConnectionPool(config)
    .connect()
    .then(pool => {
        console.log('✅ Connected to SQL Server (Netflix DB)');
        return pool;
    })
    .catch(err => {
        console.error('❌ Database Connection Failed:', err);
        process.exit(1);
    });

module.exports = {
    sql,
    poolPromise
};