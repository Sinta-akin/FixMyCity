import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onDocumentCreated } from "firebase-functions/v2/firestore";

admin.initializeApp();
const db = admin.firestore();
const storage = admin.storage();
const DAILY_REPORT_LIMIT = 20;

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

// On issue create: rate-limit enforcement, verify severity server-side
// (deterministic rules), +10 pts (once per ticket; duplicate event delivery
// must not double-award).
export const onIssueCreated = onDocumentCreated("issues/{ticketId}", async (event) => {
  const snap = event.data;
  if (!snap) return;
  const data = snap.data();
  const reporterUid = data.reporterUid as string | undefined;
  if (!reporterUid) return;
  // Rate limit: max DAILY_REPORT_LIMIT reports/user/day. This trigger runs
  // after the create commits (Firestore rules cannot count), so enforcement
  // is: over-limit docs are deleted and earn no points. The just-created
  // doc is included in the count, so the (LIMIT+1)-th report is rejected.
  const since = admin.firestore.Timestamp.fromMillis(Date.now() - 24 * 60 * 60 * 1000);
  const countSnap = await db
    .collection("issues")
    .where("reporterUid", "==", reporterUid)
    .where("createdAt", ">=", since)
    .count()
    .get();
  if (countSnap.data().count > DAILY_REPORT_LIMIT) {
    console.log(`rate_limit uid=${reporterUid} ticket=${event.params.ticketId} count=${countSnap.data().count}`);
    await snap.ref.delete();
    return;
  }
  const score = computeSeverity(data);
  await snap.ref.set(
    { severityScore: score, severityLevel: levelFor(score), updatedAt: admin.firestore.FieldValue.serverTimestamp() },
    { merge: true }
  );
  // Claim the reward atomically; only the winner awards points.
  const claimed = await db.runTransaction(async (tx) => {
    const userRef = db.doc(`users/${reporterUid}`);
    const userSnap = await tx.get(userRef);
    if (!userSnap.exists) return false;
    if (userSnap.data()?.lastRewardTicketId === event.params.ticketId) return false;
    tx.set(userRef, { lastRewardTicketId: event.params.ticketId }, { merge: true });
    return true;
  });
  if (claimed) await awardPoints(reporterUid, 10, "report_created");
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
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in required");
  if (request.auth.token.admin !== true) {
    throw new HttpsError("permission-denied", "Admin only");
  }
  const { uid, role, wardKeys } = request.data as { uid: string; role: string; wardKeys?: string[] };
  if (!uid || !["citizen", "officer"].includes(role)) throw new HttpsError("invalid-argument", "uid+role required");
  await admin.auth().setCustomUserClaims(uid, { role, wardKeys: wardKeys ?? [] });
  await db.doc(`users/${uid}`).set({ role, wardKeys: wardKeys ?? [] }, { merge: true });
  return { ok: true };
});

// Delete account: auth + firestore + storage (Play requirement).
// Firestore batches cap at 500 writes and doc delete does not remove
// subcollections, so: chunk commits, delete confirmations under each own
// issue, delete own confirmations on others' issues (decrementing their
// counters), best-effort delete storage objects, then the auth user last.
export const deleteAccount = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in required");
  const uid = request.auth.uid;
  const issues = await db.collection("issues").where("reporterUid", "==", uid).get();
  const ownTicketIds = issues.docs.map((d) => d.id);
  const toDelete: FirebaseFirestore.DocumentReference[] = issues.docs.map((d) => d.ref);
  for (const issue of issues.docs) {
    const confs = await issue.ref.collection("confirmations").get();
    confs.docs.forEach((c) => toDelete.push(c.ref));
  }
  const myConfirmations = await db.collectionGroup("confirmations").where(admin.firestore.FieldPath.documentId(), "==", uid).get();
  const confirmDecrement = new Map<string, number>();
  for (const c of myConfirmations.docs) {
    const parent = c.ref.parent.parent;
    if (parent && !ownTicketIds.includes(parent.id)) {
      toDelete.push(c.ref);
      confirmDecrement.set(parent.id, (confirmDecrement.get(parent.id) ?? 0) + 1);
    }
  }
  toDelete.push(db.doc(`users/${uid}`));
  for (let i = 0; i < toDelete.length; i += 450) {
    const batch = db.batch();
    toDelete.slice(i, i + 450).forEach((ref) => batch.delete(ref));
    await batch.commit();
  }
  for (const [ticketId, n] of confirmDecrement) {
    const ref = db.doc(`issues/${ticketId}`);
    await db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      if (!snap.exists) return;
      const next = Math.max(0, ((snap.data()?.confirmations as number) ?? 0) - n);
      tx.set(ref, { confirmations: next }, { merge: true });
    });
  }
  // Storage objects follow storage.rules layout: reports/{uid}/{ticketId}/photo.jpg
  // (best-effort: a missing bucket/object must not block account deletion).
  try {
    await storage.bucket().deleteFiles({ prefix: `reports/${uid}/` });
  } catch (e) {
    console.log(`deleteAccount storage cleanup skipped uid=${uid}: ${e}`);
  }
  await admin.auth().deleteUser(uid);
  return { ok: true };
});

// Rate limit helper: reports/day/user so far (enforcement in onIssueCreated).
export const dailyReportCount = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in required");
  const since = admin.firestore.Timestamp.fromMillis(Date.now() - 24 * 60 * 60 * 1000);
  const snap = await db.collection("issues").where("reporterUid", "==", request.auth.uid).where("createdAt", ">=", since).count().get();
  return { count: snap.data().count, limit: DAILY_REPORT_LIMIT };
});
