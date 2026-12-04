import jwt from 'jsonwebtoken';

const OTP_CHALLENGE_SECRET = process.env.OTP_CHALLENGE_SECRET;

export default function signChallengeToken(email, action_type) {
    return jwt.sign(
        {
            sub: email,
            action: action_type
        },
        OTP_CHALLENGE_SECRET,
        {
            expiresIn: "5m"
        }
    )
}