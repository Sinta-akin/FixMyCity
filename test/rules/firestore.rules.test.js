// Firestore rules tests (emulator). Run: firebase emulators:exec "npm test" --only firestore,auth
// Requires: npm i -D @firebase/rules-unit-testing firebase
const { initializeTestEnvironment, assertFails, assertSucceeds } = require("@firebase/rules-unit-testing");
const fs = require("fs");

let testEnv;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: "fixmystreet-demo",
    firestore: { rules: fs.readFileSync(require("path").join(__dirname, "../../firestore.rules"), "utf8") },
  });
});

afterAll(async () => { await testEnv.cleanup(); });
beforeEach(async () => { await testEnv.clearFirestore(); });

describe("FixMyStreet rules", () => {
  it("citizen can create own submitted report", async () => {
    const alice = testEnv.authenticatedContext("alice", { role: "citizen" }).firestore();
    await assertSucceeds(alice.doc("issues/FMS-1").set({
      reporterUid: "alice", status: "submitted", confirmations: 0, pointsAwarded: false,
      severityScore: 0, severityLevel: "low", wardKey: "KMC|Kathmandu|12",
    }));
  });

  it("citizen cannot forge severity or another reporter's uid on create", async () => {
    const alice = testEnv.authenticatedContext("alice", { role: "citizen" }).firestore();
    await assertFails(alice.doc("issues/FMS-1b").set({
      reporterUid: "alice", status: "submitted", confirmations: 0, pointsAwarded: false,
      severityScore: 100, severityLevel: "critical", wardKey: "KMC|Kathmandu|12",
    }));
    await assertFails(alice.doc("issues/FMS-1c").set({
      reporterUid: "bob", status: "submitted", confirmations: 0, pointsAwarded: false,
      severityScore: 0, severityLevel: "low", wardKey: "KMC|Kathmandu|12",
    }));
  });

  it("citizen cannot set points or resolved status on create", async () => {
    const alice = testEnv.authenticatedContext("alice", { role: "citizen" }).firestore();
    await assertFails(alice.doc("issues/FMS-2").set({
      reporterUid: "alice", status: "resolved", confirmations: 99, pointsAwarded: true,
    }));
  });

  it("citizen cannot read profile of another user", async () => {
    const alice = testEnv.authenticatedContext("alice", { role: "citizen" }).firestore();
    await assertFails(alice.doc("users/bob").get());
  });

  it("officer can resolve with photo path", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc("issues/FMS-3").set({
        reporterUid: "alice", status: "inProgress", wardKey: "KMC|Kathmandu|12", resolutionPhotoUrl: null,
      });
    });
    const officer = testEnv.authenticatedContext("officer1", { role: "officer", wardKeys: ["KMC|Kathmandu|12"] }).firestore();
    await assertSucceeds(officer.doc("issues/FMS-3").update({ status: "resolved", resolutionPhotoUrl: "resolutions/x/after.jpg" }));
  });

  it("citizen cannot update issue status", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc("issues/FMS-4").set({ reporterUid: "alice", status: "submitted", wardKey: "KMC|Kathmandu|12" });
    });
    const alice = testEnv.authenticatedContext("alice", { role: "citizen" }).firestore();
    await assertFails(alice.doc("issues/FMS-4").update({ status: "resolved" }));
  });

  it("officer cannot resolve without a resolution photo", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc("issues/FMS-5").set({ reporterUid: "alice", status: "inProgress", wardKey: "KMC|Kathmandu|12", resolutionPhotoUrl: null });
    });
    const officer = testEnv.authenticatedContext("officer1", { role: "officer", wardKeys: ["KMC|Kathmandu|12"] }).firestore();
    await assertFails(officer.doc("issues/FMS-5").update({ status: "resolved" }));
    await assertFails(officer.doc("issues/FMS-5").update({ status: "resolved", resolutionPhotoUrl: null }));
  });

  it("officer cannot update issues outside assigned wards", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc("issues/FMS-6").set({ reporterUid: "alice", status: "submitted", wardKey: "KMC|Kathmandu|12" });
    });
    const otherWardOfficer = testEnv.authenticatedContext("officer2", { role: "officer", wardKeys: ["KMC|Kathmandu|13"] }).firestore();
    await assertFails(otherWardOfficer.doc("issues/FMS-6").update({ status: "inProgress" }));
  });

  it("second confirmation by same user is denied", async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc("issues/FMS-7/confirmations/alice").set({ createdAt: "2026-01-01T00:00:00Z" });
    });
    const alice = testEnv.authenticatedContext("alice", { role: "citizen" }).firestore();
    await assertFails(alice.doc("issues/FMS-7/confirmations/alice").set({ createdAt: "2026-01-02T00:00:00Z" }));
    await assertFails(alice.doc("issues/FMS-7/confirmations/bob").set({ createdAt: "2026-01-02T00:00:00Z" }));
  });

  it("signed-out cannot read issues or profiles; leaderboard is write-denied", async () => {
    const anon = testEnv.unauthenticatedContext().firestore();
    await assertFails(anon.doc("issues/FMS-1").get());
    await assertFails(anon.doc("users/alice").get());
    const alice = testEnv.authenticatedContext("alice", { role: "citizen" }).firestore();
    await assertFails(alice.doc("leaderboard/alice").set({ points: 999 }));
  });
});
