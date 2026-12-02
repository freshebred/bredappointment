// One request over process pipes. Neither the verifier nor tokens enter command arguments or logs.
import { createInterface } from 'node:readline';
import { BredkeyClient } from '@bredkey/oidc-node';

const redirectUri = 'https://booking.services.hgphnm.com/auth/bredkey/callback';
const client = new BredkeyClient({ clientId: process.env.BREDKEY_CLIENT_ID, redirectUri });
const lines = createInterface({ input: process.stdin });
try {
  const [line] = await Array.fromAsync((async function* () {
    for await (const line of lines) { yield line; break; }
  })());
  const request = JSON.parse(line);
  let result;
  if (request.action === 'start') {
    result = await client.createAuthorizationRequest();
  } else if (request.action === 'callback') {
    const { claims, tokens } = await client.handleCallback(redirectUri + '?' + request.query, request.transaction);
    let profile = claims;
    if (!profile.email || profile.email_verified !== true) {
      profile = await client.getUserInfo(tokens.access_token);
    }
    if (claims.sub !== profile.sub || profile.email_verified !== true || typeof profile.email !== 'string') {
      throw new Error('Verified email required');
    }
    result = { sub: claims.sub, email: profile.email, name: profile.name || profile.preferred_username };
  } else {
    throw new Error('Unknown action');
  }
  process.stdout.write(JSON.stringify(result));
} catch {
  process.exitCode = 1;
} finally {
  lines.close();
  process.stdin.destroy();
}
