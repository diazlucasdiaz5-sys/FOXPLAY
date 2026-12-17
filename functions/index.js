const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { onCall, HttpsError } = require("firebase-functions/v2/https");

initializeApp();

async function requireAdmin(request) {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  if (request.auth.token?.admin === true) {
    return request.auth.uid;
  }

  const roleSnapshot = await getFirestore()
    .collection("users")
    .doc(request.auth.uid)
    .get();
  if (roleSnapshot.data()?.role !== "admin") {
    throw new HttpsError("permission-denied", "Administrator role required.");
  }
  return request.auth.uid;
}

exports.listSubmissions = onCall(async (request) => {
  await requireAdmin(request);
  const snapshot = await getFirestore()
    .collection("submissions")
    .orderBy("createdAt", "desc")
    .limit(100)
    .get();

  return snapshot.docs.map((doc) => ({
    id: doc.id,
    ...doc.data(),
    createdAt: doc.data().createdAt?.toDate()?.toISOString() ?? null,
  }));
});

exports.reviewSubmission = onCall(async (request) => {
  const adminUid = await requireAdmin(request);
  const submissionId =
    typeof request.data.submissionId === "string"
      ? request.data.submissionId.trim()
      : "";
  const decision =
    typeof request.data.decision === "string"
      ? request.data.decision
      : "";

  if (!submissionId) {
    throw new HttpsError("invalid-argument", "submissionId is required.");
  }
  if (!["approved", "rejected"].includes(decision)) {
    throw new HttpsError("invalid-argument", "Decision must be approved or rejected.");
  }

  const db = getFirestore();
  const submissionRef = db.collection("submissions").doc(submissionId);

  await db.runTransaction(async (transaction) => {
    const submission = await transaction.get(submissionRef);
    if (!submission.exists) {
      throw new HttpsError("not-found", "Submission does not exist.");
    }

    const data = submission.data();
    if (decision === "approved"
      && (data.integrityStatus !== "approved" || data.malwareStatus !== "approved")) {
      throw new HttpsError(
        "failed-precondition",
        "Integrity and malware checks must both be approved.",
      );
    }

    transaction.update(submissionRef, {
      status: decision,
      reviewedBy: adminUid,
      reviewedAt: FieldValue.serverTimestamp(),
    });
    transaction.set(db.collection("adminAudit").doc(), {
      action: "review_submission",
      submissionId,
      ownerUid: data.ownerUid,
      decision,
      adminUid,
      createdAt: FieldValue.serverTimestamp(),
    });
  });

  return { submissionId, decision };
});
