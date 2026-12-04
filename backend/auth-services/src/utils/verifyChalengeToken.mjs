import jwt from 'jsonwebtoken';

const OTP_CHALLENGE_SECRET = process.env.OTP_CHALLENGE_SECRET;

export default function verifyChallengeToken(challengeToken, expectedAction, expectedEmail) {
    try {
        const decoded = jwt.verify(challengeToken, OTP_CHALLENGE_SECRET);

        if (decoded.action !== expectedAction) {
            return { valid: false, message: "Challenge token tidak sesuai dengan aksi yang diminta." };
        }

        if (String(decoded.sub) !== String(expectedEmail)) {
            return { valid: false, message: "Challenge token tidak sesuai dengan Email ini." };
        }

        return { valid: true, decoded };
    } catch (err) {
        if (err.name === 'TokenExpiredError') {
            return { valid: false, message: "Challenge token sudah kedaluwarsa. Silakan request OTP ulang." };
        }
        return { valid: false, message: "Challenge token tidak valid." };
    }
}