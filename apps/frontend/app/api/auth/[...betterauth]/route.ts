// frontend/app/api/auth/[...betterauth]/route.ts
import { auth } from "../../../../lib/better-auth-server";

const { GET, POST } = auth;

export { GET, POST };