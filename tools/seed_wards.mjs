#!/usr/bin/env node
// FixMyStreet — Seed Firestore `wards` collection from assets/data/kathmandu_wards.json.
// Run with Application Default Credentials (gcloud ADC or GOOGLE_APPLICATION_CREDENTIALS):
//   gcloud auth application-default login
//   node tools/seed_wards.mjs [--project fixmycity-57717]
// Client writes to /wards are denied by firestore.rules; Admin SDK bypasses rules.
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const require = createRequire(import.meta.url);
const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..");

let admin;
try {
  admin = require(join(root, "functions/node_modules/firebase-admin"));
} catch {
  console.error("firebase-admin not found in functions/node_modules — run: npm --prefix functions install");
  process.exit(1);
}

const projectIdx = process.argv.indexOf("--project");
const projectId = projectIdx >= 0 ? process.argv[projectIdx + 1] : process.env.GOOGLE_CLOUD_PROJECT || "fixmycity-57717";

const wards = JSON.parse(readFileSync(join(root, "assets/data/kathmandu_wards.json"), "utf8"));

if (!admin.apps.length) {
  admin.initializeApp({ projectId });
}
const db = admin.firestore();

const CONTACT = { contactPhone: "", contactEmail: "" };
const BATCH = 450;
let written = 0;
for (let i = 0; i < wards.length; i += BATCH) {
  const batch = db.batch();
  for (const w of wards.slice(i, i + BATCH)) {
    const docId = `${w.municipality}|${w.district}|${w.wardNumber}`;
    batch.set(db.doc(`wards/${docId}`), {
      province: w.province ?? "Bagmati",
      district: w.district,
      municipality: w.municipality,
      wardNumber: w.wardNumber,
      latitude: w.latitude ?? null,
      longitude: w.longitude ?? null,
      contactPhone: w.contactPhone ?? CONTACT.contactPhone,
      contactEmail: w.contactEmail ?? CONTACT.contactEmail,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
  written += Math.min(BATCH, wards.length - i);
}
console.log(`Seeded ${written} wards into project ${projectId}`);
process.exit(0);
