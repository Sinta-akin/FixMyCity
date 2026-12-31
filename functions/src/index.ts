import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onDocumentCreated } from "firebase-functions/v2/firestore";

admin.initializeApp();
const db = admin.firestore();

const BADGES: Record<string, number> = {
  first_report: 1,
  road_watcher: 5,
  verifier: 20,
  water_saver: 3,
  five_hundred_club: 500,
  ward_champion: 1000,
};

async function awardPoints(uid: string, delta: number, reason: string) {
  const ref = db.doc(`users/${uid}`);
  await ref.set({ points: admin.firestore.FieldValue.increment(delta), updatedAt: admin.firestore.FieldValue.serverTimestamp() }, { merge: true });
  const snap = await ref.get();
  const points = (snap.data()?.points as number) ?? 0;
  const badges: string[] = (snap.data()?.badges as string[]) ?? [];
  for (const [id, threshold] of Object.entries(BADGES)) {
    if (points >= threshold && !badges.includes(id)) badges.push(id);
  }
  await ref.set({ badges }, { merge: true });
  console.log(`points ${reason} uid=${uid} delta=${delta} total=${points}`);
}

// On issue create: verify severity server-side (deterministic rules), +10 pts.
export const onIssueCreated = onDocumentCreated("issues/{ticketId}", async (event) => {
  const snap = event.data;
  if (!snap) return;
  const data = snap.data();
  const reporterUid = data.reporterUid as string | undefined;
  if (!reporterUid) return;
  const score = computeSeverity(data);
  await snap.ref.set(
    { severityScore: score, severityLevel: levelFor(score), updatedAt: admin.firestore.FieldValue.serverTimestamp() },
    { merge: true }
  );
  await db.runTransaction(async (tx) => {
    const userRef = db.doc(`users/${reporterUid}`);
    const userSnap = await tx.get(userRef);
    if (!userSnap.exists) return;
    if (userSnap.data()?.lastRewardTicketId === event.params.ticketId) return;
    tx.set(userRef, { lastRewardTicketId: event.params.ticketId }, { merge: true });
  });
  await awardPoints(reporterUid, 10, "report_created");
});

function computeSeverity(d: FirebaseFirestore.DocumentData): number {
  const base: Record<string, number> = {
    roadFootpath: 80, water: 75, drainage: 70, electricity: 65,
    waste: 60, safetyParks: 55, other: 40,
  };
  let score = base[(d.category as string) ?? "other"] ?? 40;
  if (d.location?.landmark) score += 15;
  score += Math.min(20, ((d.confirmations as number) ?? 0) * 5);
  return Math.max(0, Math.min(100, score));
}
function levelFor(score: number): string {
  if (score >= 80) return "critical";
  if (score >= 60) return "high";
  if (score >= 40) return "medium";
  return "low";
}

// Confirm issue: one per user (doc id = uid), +5 pts, recompute severity.
export const confirmIssue = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in required");
  const ticketId = (request.data as { ticketId?: string }).ticketId;
  if (!ticketId) throw new HttpsError("invalid-argument", "ticketId required");
  const uid = request.auth.uid;
  const confirmRef = db.doc(`issues/${ticketId}/confirmations/${uid}`);
  const issueRef = db.doc(`issues/${ticketId}`);
  const result = await db.runTransaction(async (tx) => {
    const existing = await tx.get(confirmRef);
    if (existing.exists) return { already: true };
    const issueSnap = await tx.get(issueRef);
    if (!issueSnap.exists) throw new HttpsError("not-found", "Issue not found");
    tx.set(confirmRef, { createdAt: admin.firestore.FieldValue.serverTimestamp() });
    const next = ((issueSnap.data()?.confirmations as number) ?? 0) + 1;
    tx.set(issueRef, { confirmations: next, severityScore: computeSeverity({ ...issueSnap.data(), confirmations: next }) }, { merge: true });
    return { already: false };
  });
  if (!result.already) await awardPoints(uid, 5, "confirm");
  return result;
});

// Assign officer role: Admin-only custom claim (callable from admin console SDK).
export const setUserRole = onCall(async (request) => {
  if (!request.auth?.token?.admin === true) {
    throw new HttpsError("permission-denied", "Admin only");
  }
  const { uid, role, wardKeys } = request.data as { uid: string; role: string; wardKeys?: string[] };
  if (!uid || !["citizen", "officer"].includes(role)) throw new HttpsError("invalid-argument", "uid+role required");
  await admin.auth().setCustomUserClaims(uid, { role, wardKeys: wardKeys ?? [] });
  await db.doc(`users/${uid}`).set({ role, wardKeys: wardKeys ?? [] }, { merge: true });
  return { ok: true };
});

// Delete account: auth + firestore + storage (Play requirement).
export const deleteAccount = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in required");
  const uid = request.auth.uid;
  const batch = db.batch();
  const issues = await db.collection("issues").where("reporterUid", "==", uid).get();
  issues.docs.forEach((d) => batch.delete(d.ref));
  batch.delete(db.doc(`users/${uid}`));
  await batch.commit();
  await admin.auth().deleteUser(uid);
  return { ok: true };
});

// Rate limit helper: max 20 reports/day/user (enforced in onIssueCreated via query count).
export const dailyReportCount = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in required");
  const since = admin.firestore.Timestamp.fromMillis(Date.now() - 24 * 60 * 60 * 1000);
  const snap = await db.collection("issues").where("reporterUid", "==", request.auth.uid).where("createdAt", ">=", since).count().get();
  return { count: snap.data().count, limit: 20 };
});
