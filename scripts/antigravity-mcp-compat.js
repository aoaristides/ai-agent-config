#!/usr/bin/env node

// Antigravity probes server/discover before the legacy MCP initialize request.
// ai-memory 3.0's stdio bridge closes on that probe. Report an unsupported
// method so Antigravity can continue with the legacy handshake.
const { spawn } = require('node:child_process');
const readline = require('node:readline');

const [command, ...args] = process.argv.slice(2);
if (!command) {
  process.stderr.write('Missing MCP bridge command.\n');
  process.exit(2);
}

const bridge = spawn(command, args, { stdio: ['pipe', 'pipe', 'inherit'] });
bridge.stdout.pipe(process.stdout);
bridge.on('error', (error) => {
  process.stderr.write(`Could not start MCP bridge: ${error.message}\n`);
  process.exitCode = 1;
});
bridge.on('close', (code) => {
  process.exitCode = code ?? 1;
});

const input = readline.createInterface({ input: process.stdin, crlfDelay: Infinity });
input.on('line', (line) => {
  let request;
  try {
    request = JSON.parse(line);
  } catch {
    bridge.stdin.write(`${line}\n`);
    return;
  }

  if (request.method === 'server/discover') {
    if (Object.hasOwn(request, 'id')) {
      process.stdout.write(`${JSON.stringify({
        jsonrpc: '2.0',
        id: request.id,
        error: { code: -32601, message: 'Method not found' },
      })}\n`);
    }
    return;
  }

  bridge.stdin.write(`${line}\n`);
});
input.on('close', () => bridge.stdin.end());
