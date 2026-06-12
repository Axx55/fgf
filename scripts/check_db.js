const { Client } = require('pg');

const client = new Client({
  connectionString: 'postgresql://postgres:Aboobker12%%@db.clmlrhgryeliuawgpbgk.supabase.co:5432/postgres',
  ssl: { rejectUnauthorized: false }
});

async function main() {
  try {
    await client.connect();
    console.log('Connected to Supabase PostgreSQL');

    // List all tables
    const tablesRes = await client.query(`
      SELECT table_name
      FROM information_schema.tables
      WHERE table_schema = 'public'
      ORDER BY table_name
    `);
    console.log('\nExisting tables in public schema:');
    if (tablesRes.rows.length === 0) {
      console.log('  (no tables found)');
    } else {
      tablesRes.rows.forEach(r => console.log(`  - ${r.table_name}`));
    }

    // Check if extensions exist
    const extRes = await client.query(`
      SELECT extname FROM pg_extension WHERE extname = 'pgcrypto'
    `);
    console.log(`\npgcrypto extension: ${extRes.rows.length > 0 ? '✅ INSTALLED' : '❌ NOT INSTALLED'}`);

    await client.end();
  } catch (err) {
    console.error('Error:', err.message);
  }
}

main();
