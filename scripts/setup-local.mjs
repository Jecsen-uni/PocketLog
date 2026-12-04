import { randomBytes } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';

const template = readFileSync(new URL('../.env.example', import.meta.url), 'utf8');
const env = template.replace(
    /^(MYSQL_ROOT_PASSWORD|JWT_SECRET|REFRESH_TOKEN_SECRET|OTP_CHALLENGE_SECRET|INTERNAL_API_KEY)=(?=\r?$)/gm,
    (_, key) => `${key}=${randomBytes(32).toString('hex')}`,
);

try {
    writeFileSync(new URL('../.env', import.meta.url), env, { flag: 'wx', mode: 0o600 });
    console.log('Created .env with local secrets.');
} catch (error) {
    if (error.code !== 'EEXIST') throw error;
    console.log('Using the existing .env.');
}
