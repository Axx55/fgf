const https = require('https');

const TOKEN = 'sbp_oauth_e4ce3a4d1bf1f88e3e5624061b8ba296b29faf1c';
const HOST = 'mcp.supabase.com';
const PATH = '/mcp?project_ref=clmlrhgryeliuawgpbgk';

let sessionId = null;

function jsonRpc(method, params) {
  return new Promise((resolve, reject) => {
    const body = JSON.stringify({ jsonrpc: '2.0', method, params, id: Date.now() });
    const opts = {
      hostname: HOST, path: PATH, method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json, text/event-stream',
        'Authorization': `Bearer ${TOKEN}`,
        'Content-Length': Buffer.byteLength(body)
      }
    };
    if (sessionId) opts.headers['Mcp-Session-Id'] = sessionId;

    const req = https.request(opts, (res) => {
      if (!sessionId && res.headers['mcp-session-id']) {
        sessionId = res.headers['mcp-session-id'];
      }
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => {
        try { resolve(JSON.parse(data)); }
        catch (e) { resolve({ error: { message: data } }); }
      });
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

async function toolCall(name, args = {}) {
  const res = await jsonRpc('tools/call', { name, arguments: args });
  if (res.error) throw new Error(res.error.message);
  // The result may contain content array with text items
  if (res.result && res.result.content) {
    return res.result.content.map(c => c.text).join('\n');
  }
  return JSON.stringify(res.result, null, 2);
}

async function main() {
  // Initialize session
  const init = await jsonRpc('initialize', {
    protocolVersion: '2025-11-25',
    capabilities: {},
    clientInfo: { name: 'mcp-script', version: '1.0.0' }
  });

  const action = process.argv[2];

  try {
    if (action === 'tables') {
      const res = await toolCall('list_tables', { schemas: ['public'], verbose: true });
      console.log(res);
    } else if (action === 'extensions') {
      const res = await toolCall('list_extensions', {});
      console.log(res);
    } else if (action === 'migrations') {
      const res = await toolCall('list_migrations', {});
      console.log(res);
    } else if (action === 'url') {
      const res = await toolCall('get_project_url', {});
      console.log(res);
    } else if (action === 'sql') {
      const query = process.argv[3];
      if (!query) { console.log('Usage: node mcp.js sql "SELECT 1"'); return; }
      const res = await toolCall('execute_sql', { query });
      console.log(res);
    } else if (action === 'migrate') {
      const name = process.argv[3];
      const query = process.argv[4];
      if (!name || !query) { console.log('Usage: node mcp.js migrate name "SQL"'); return; }
      const res = await toolCall('apply_migration', { name, query });
      console.log(res);
    } else if (action === 'advisors') {
      const type = process.argv[3] || 'security';
      const res = await toolCall('get_advisors', { type });
      console.log(res);
    } else {
      console.log(`Usage: node scripts/mcp.js <action> [args]
Actions:
  tables              - List all tables with columns
  extensions           - List extensions
  migrations           - List migrations
  sql "query"         - Execute SQL
  migrate name "sql"  - Apply migration
  url                 - Get project URL
  advisors [type]     - Get advisors (security/performance)`);
    }
  } catch (e) {
    console.error('Error:', e.message);
  }
}

main().catch(console.error);
