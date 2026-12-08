const { setGlobalOptions } = require("firebase-functions");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { defineSecret } = require("firebase-functions/params");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const logger = require("firebase-functions/logger");

initializeApp();

const db = getFirestore();

setGlobalOptions({
  maxInstances: 10,
});

const ONESIGNAL_REST_API_KEY = defineSecret("ONESIGNAL_REST_API_KEY");

const ONESIGNAL_APP_ID = "bdbec07b-b11b-43a6-8f6e-13109da54d2d";

// Verify that the signed-in user is an active PKC admin.
async function verifyAdmin(request) {
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "Please sign in first."
    );
  }

  const email = request.auth.token.email?.toLowerCase();

  if (!email || request.auth.token.email_verified !== true) {
    throw new HttpsError(
      "permission-denied",
      "A verified email account is required."
    );
  }

  const adminDoc = await db.collection("admins").doc(email).get();

  if (!adminDoc.exists) {
    throw new HttpsError(
      "permission-denied",
      "You are not authorized to send notifications."
    );
  }

  const admin = adminDoc.data();

  if (
    admin.email?.toLowerCase() !== email ||
    admin.role !== "admin" ||
    admin.active !== true
  ) {
    throw new HttpsError(
      "permission-denied",
      "Your admin account is inactive or unauthorized."
    );
  }

  return email;
}

// Validate notification title and message.
function validateNotification(data) {
  const title =
    typeof data?.title === "string" ? data.title.trim() : "";

  const message =
    typeof data?.message === "string" ? data.message.trim() : "";

  if (title.length === 0 || title.length > 60) {
    throw new HttpsError(
      "invalid-argument",
      "Title must contain between 1 and 60 characters."
    );
  }

  if (message.length === 0 || message.length > 250) {
    throw new HttpsError(
      "invalid-argument",
      "Message must contain between 1 and 250 characters."
    );
  }

  return { title, message };
}

// Check whether the student has completed all required profile fields.
function isProfileComplete(profile) {
  const name =
    typeof profile.name === "string" ? profile.name.trim() : "";

  const className =
    typeof profile.className === "string"
      ? profile.className.trim()
      : "";

  const stream =
    typeof profile.stream === "string"
      ? profile.stream.trim()
      : "";

  if (!name || !className) {
    return false;
  }

  const normalizedClass = className
    .toLowerCase()
    .replace(/[\s._-]/g, "");

  const isClass11 = [
    "11",
    "11th",
    "class11",
    "class11th",
    "xi",
    "classxi",
  ].includes(normalizedClass);

  const isClass12 = [
    "12",
    "12th",
    "class12",
    "class12th",
    "xii",
    "classxii",
  ].includes(normalizedClass);

  if ((isClass11 || isClass12) && !stream) {
    return false;
  }

  if (profile.profileCompleted !== true) {
    return false;
  }

  return true;
}

// Normalize class names for academic notification matching.
function normalizeClassName(value) {
  if (typeof value !== "string") {
    return null;
  }

  const normalized = value
    .toLowerCase()
    .replace(/[^a-z0-9]/g, "");

  const classMap = {
    "8": "8th",
    "8th": "8th",
    "class8": "8th",
    "class8th": "8th",

    "9": "9th",
    "9th": "9th",
    "class9": "9th",
    "class9th": "9th",

    "10": "10th",
    "10th": "10th",
    "class10": "10th",
    "class10th": "10th",

    "11": "11th",
    "11th": "11th",
    "class11": "11th",
    "class11th": "11th",
    "xi": "11th",
    "classxi": "11th",

    "12": "12th",
    "12th": "12th",
    "class12": "12th",
    "class12th": "12th",
    "xii": "12th",
    "classxii": "12th",
  };

  return classMap[normalized] || null;
}

// Normalize stream names for matching.
function normalizeStream(value) {
  if (typeof value !== "string") {
    return "";
  }

  return value.trim().toLowerCase().replace(/[^a-z]/g, "");
}

// Send an academic notification only to matching students.
exports.sendAcademicNotification = onCall(
  {
    region: "asia-south1",
    secrets: [ONESIGNAL_REST_API_KEY],
  },
  async (request) => {
    await verifyAdmin(request);

    const { title, message } = validateNotification(request.data);

    const targetClass = normalizeClassName(request.data?.className);

    if (!targetClass) {
      throw new HttpsError(
        "invalid-argument",
        "A valid target class is required."
      );
    }

    const requiresStream =
      targetClass === "11th" || targetClass === "12th";

    const targetStream = normalizeStream(request.data?.stream);

    if (
      requiresStream &&
      !["science", "commerce"].includes(targetStream)
    ) {
      throw new HttpsError(
        "invalid-argument",
        "A valid Science or Commerce stream is required for Classes 11 and 12."
      );
    }

    // Validate academic destination and material metadata for student navigation.
    const destination =
      typeof request.data?.destination === "string"
        ? request.data.destination.trim().toLowerCase()
        : "";

    const materialType =
      typeof request.data?.materialType === "string"
        ? request.data.materialType.trim().toLowerCase()
        : "";

    const destinationByMaterialType = {
      videos: "videos",
      pyq: "pyq",
      test_series: "tests",
    };

    if (
      !destination ||
      !materialType ||
      destinationByMaterialType[materialType] !== destination
    ) {
      throw new HttpsError(
        "invalid-argument",
        "A valid academic destination and matching material type are required."
      );
    }

    const materialScope =
      typeof request.data?.materialScope === "string"
        ? request.data.materialScope.trim().toLowerCase()
        : "";

    if (
      materialScope &&
      !["subject", "chapter"].includes(materialScope)
    ) {
      throw new HttpsError(
        "invalid-argument",
        "Material scope must be subject or chapter."
      );
    }

    const subjectTitle =
      typeof request.data?.subjectTitle === "string"
        ? request.data.subjectTitle.trim()
        : "";

    const chapterTitle =
      typeof request.data?.chapterTitle === "string"
        ? request.data.chapterTitle.trim()
        : "";

    const topicTitle =
      typeof request.data?.topicTitle === "string"
        ? request.data.topicTitle.trim()
        : "";

    if (materialScope === "chapter" && !chapterTitle) {
      throw new HttpsError(
        "invalid-argument",
        "Chapter title is required for chapter-scoped material."
      );
    }

    try {
      // Read student profiles.
      const snapshot = await db.collection("users").get();

      if (snapshot.empty) {
        return {
          success: true,
          targetClass,
          targetStream: requiresStream ? targetStream : null,
          eligibleStudents: 0,
          recipients: 0,
          notificationIds: [],
        };
      }

      // Select only completed profiles matching the target class and stream.
      const matchingStudents = snapshot.docs.filter((doc) => {
        const profile = doc.data();

        if (!isProfileComplete(profile)) {
          return false;
        }

        const studentClass = normalizeClassName(profile.className);

        if (studentClass !== targetClass) {
          return false;
        }

        if (requiresStream) {
          const studentStream = normalizeStream(profile.stream);

          if (studentStream !== targetStream) {
            return false;
          }
        }

        return true;
      });

      // Use Firebase UID as OneSignal External ID.
      const externalIds = [
        ...new Set(
          matchingStudents
            .map((doc) => {
              const profile = doc.data();
              return profile.uid || doc.id;
            })
            .filter(
              (uid) =>
                typeof uid === "string" && uid.trim().length > 0
            )
        ),
      ];

      if (externalIds.length === 0) {
        return {
          success: true,
          targetClass,
          targetStream: requiresStream ? targetStream : null,
          eligibleStudents: 0,
          recipients: 0,
          notificationIds: [],
        };
      }

      const apiKey = ONESIGNAL_REST_API_KEY.value();

      const batchSize = 2000;
      const notificationIds = [];
      let totalRecipients = 0;

      // Send only to the matching students in batches.
      for (let i = 0; i < externalIds.length; i += batchSize) {
        const batch = externalIds.slice(i, i + batchSize);

        const response = await fetch(
          "https://api.onesignal.com/notifications?c=push",
          {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
              Authorization: `Key ${apiKey}`,
            },
            body: JSON.stringify({
              app_id: ONESIGNAL_APP_ID,
              include_aliases: {
                external_id: batch,
              },
              target_channel: "push",
              headings: {
                en: title,
              },
              contents: {
                en: message,
              },
              data: {
                destination,
                className: targetClass,
                stream: requiresStream ? targetStream : "",
                materialType,
                materialScope,
                subjectTitle,
                chapterTitle,
                topicTitle,
              },
            }),
          }
        );

        const result = await response.json();

        if (!response.ok) {
          logger.error(
            "Academic notification failed.",
            {
              status: response.status,
              error: result.errors || result,
              targetClass,
              targetStream: requiresStream ? targetStream : null,
            }
          );

          throw new HttpsError(
            "internal",
            "OneSignal could not send the academic notification."
          );
        }

        if (result.id) {
          notificationIds.push(result.id);
        }

        totalRecipients += Number(result.recipients || 0);
      }

      logger.info("Academic notification processed.", {
        targetClass,
        targetStream: requiresStream ? targetStream : null,
        eligibleStudents: externalIds.length,
        recipients: totalRecipients,
      });

      return {
        success: true,
        targetClass,
        targetStream: requiresStream ? targetStream : null,
        eligibleStudents: externalIds.length,
        recipients: totalRecipients,
        notificationIds,
      };
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }

      logger.error("Academic notification error.", {
        message: error.message,
      });

      throw new HttpsError(
        "internal",
        "An error occurred while sending the academic notification."
      );
    }
  }
);

// Send a universal notification to all subscribed OneSignal users.
exports.sendUniversalNotification = onCall(
  {
    region: "asia-south1",
    secrets: [ONESIGNAL_REST_API_KEY],
  },
  async (request) => {
    await verifyAdmin(request);

    const { title, message } = validateNotification(request.data);

    const apiKey = ONESIGNAL_REST_API_KEY.value();

    try {
      const response = await fetch(
        "https://api.onesignal.com/notifications?c=push",
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            Authorization: `Key ${apiKey}`,
          },
          body: JSON.stringify({
            app_id: ONESIGNAL_APP_ID,
            included_segments: ["Total Subscriptions"],
            headings: {
              en: title,
            },
            contents: {
              en: message,
            },
          }),
        }
      );

      const result = await response.json();

      if (!response.ok) {
        logger.error("OneSignal notification request failed.", {
          status: response.status,
          error: result.errors || result,
        });

        throw new HttpsError(
          "internal",
          "OneSignal could not send the notification."
        );
      }

      logger.info("OneSignal API response:", {
        response: result,
        status: response.status,
      });

      return {
        success: true,
        notificationId: result.id || null,
        recipients: result.recipients ?? 0,
      };
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }

      logger.error("Universal notification error.", {
        message: error.message,
      });

      throw new HttpsError(
        "internal",
        "An error occurred while sending the notification."
      );
    }
  }
);

// Send a notification only to students with incomplete profiles.
exports.sendProfileCompletionNotification = onCall(
  {
    region: "asia-south1",
    secrets: [ONESIGNAL_REST_API_KEY],
  },
  async (request) => {
    await verifyAdmin(request);

    const { title, message } = validateNotification(request.data);

    try {
      const snapshot = await db.collection("users").get();

      if (snapshot.empty) {
        return {
          success: true,
          eligibleStudents: 0,
          recipients: 0,
          notificationIds: [],
        };
      }

      const incompleteStudents = snapshot.docs.filter((doc) => {
        const profile = doc.data();
        return !isProfileComplete(profile);
      });

      const externalIds = [
        ...new Set(
          incompleteStudents
            .map((doc) => {
              const profile = doc.data();
              return profile.uid || doc.id;
            })
            .filter(
              (uid) =>
                typeof uid === "string" && uid.trim().length > 0
            )
        ),
      ];

      if (externalIds.length === 0) {
        return {
          success: true,
          eligibleStudents: 0,
          recipients: 0,
          notificationIds: [],
        };
      }

      const apiKey = ONESIGNAL_REST_API_KEY.value();

      const batchSize = 2000;
      const notificationIds = [];
      let totalRecipients = 0;

      for (let i = 0; i < externalIds.length; i += batchSize) {
        const batch = externalIds.slice(i, i + batchSize);

        const response = await fetch(
          "https://api.onesignal.com/notifications?c=push",
          {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
              Authorization: `Key ${apiKey}`,
            },
            body: JSON.stringify({
              app_id: ONESIGNAL_APP_ID,
              include_aliases: {
                external_id: batch,
              },
              target_channel: "push",
              headings: {
                en: title,
              },
              contents: {
                en: message,
              },
            }),
          }
        );

        const result = await response.json();

        if (!response.ok) {
          logger.error(
            "Profile completion notification failed.",
            {
              status: response.status,
              error: result.errors || result,
            }
          );

          throw new HttpsError(
            "internal",
            "OneSignal could not send the profile completion notification."
          );
        }

        if (result.id) {
          notificationIds.push(result.id);
        }

        totalRecipients += Number(result.recipients || 0);
      }

      logger.info("Profile completion notification processed.", {
        eligibleStudents: externalIds.length,
        recipients: totalRecipients,
      });

      return {
        success: true,
        eligibleStudents: externalIds.length,
        recipients: totalRecipients,
        notificationIds,
      };
    } catch (error) {
      if (error instanceof HttpsError) {
        throw error;
      }

      logger.error("Profile completion notification error.", {
        message: error.message,
      });

      throw new HttpsError(
        "internal",
        "An error occurred while sending the profile completion notification."
      );
    }
  }
);
